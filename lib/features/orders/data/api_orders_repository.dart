import 'dart:io';

import 'package:dio/dio.dart';
import 'package:hywork/core/network/api_client/api_client.dart';
import 'package:hywork/core/security/secure_token/secure_token.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/orders/domain/backend_dispute.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/posts/domain/models/profile_category.dart';
import 'package:path/path.dart' as p;

/// Authenticated Orders API.
///
/// Callers must not retry [placeOrders] when the outcome is unknown. Dio has
/// no automatic POST retry here. There is no documented idempotency key.
class ApiOrdersRepository {
  ApiOrdersRepository(
    this.client,
    this.tokens, {
    required this.isCurrentAccount,
    required this.onUnauthorized,
  });

  final ApiClient client;
  final SecureTokenStore tokens;
  final bool Function() isCurrentAccount;
  final Future<void> Function() onUnauthorized;

  static const defaultPage = 1;
  static const defaultLimit = 20;
  static const maxLimit = 50;
  static const cancelReasonMin = 3;
  static const cancelReasonMax = 500;
  static const disputeReasonMin = 10;
  static const disputeReasonMax = 2000;
  static const disputePhotosMax = 5;
  static const trackingCodeMin = 3;
  static const trackingCodeMax = 100;
  static const noteMax = 500;
  static const buyerNoteMax = 500;

  /// Places orders from the cart. Returns created order summaries and the
  /// remaining cart. Never auto-retries.
  Future<PlaceOrdersResult> placeOrders(PlaceOrdersRequest request) async {
    final sellers = request.sellerIds;
    if (sellers != null) {
      if (sellers.isEmpty) {
        throw const OrdersApiException(
          'sellerIds must be omitted for the whole cart, or list at least one seller.',
        );
      }
      for (final id in sellers) {
        _uuid(id, 'seller');
      }
    }
    if (request.paymentMethod != BackendOrderPaymentMethod.cashOnDelivery) {
      throw const OrdersApiException(
        'Only cash_on_delivery is accepted for checkout.',
      );
    }
    final note = request.buyerNote?.trim();
    if (note != null && note.length > buyerNoteMax) {
      throw OrdersApiException(
        'Buyer note must be at most $buyerNoteMax characters.',
      );
    }
    final address = request.address;
    if (address != null) _validateAddress(address);

    final token = await _token();
    final response = await _request(
      () => client.post('orders', data: request.toJson(), token: token),
    );
    return _parsePlaceOrders(response);
  }

  Future<BackendOrderListPage> getOrders({
    BackendOrderListTab tab = BackendOrderListTab.all,
    BackendOrderStatus? status,
    BackendCartListingType? postType,
    int page = defaultPage,
    int limit = defaultLimit,
  }) {
    return _list(
      'orders',
      tab: tab,
      status: status,
      postType: postType,
      page: page,
      limit: limit,
    );
  }

  Future<BackendOrderListPage> getSales({
    BackendOrderListTab tab = BackendOrderListTab.all,
    BackendOrderStatus? status,
    BackendCartListingType? postType,
    int page = defaultPage,
    int limit = defaultLimit,
  }) {
    return _list(
      'orders/sales',
      tab: tab,
      status: status,
      postType: postType,
      page: page,
      limit: limit,
    );
  }

  Future<BackendOrderDetail> getOrder(String orderId) async {
    _uuid(orderId, 'order');
    final token = await _token();
    final response = await _request(
      () => client.get('orders/${Uri.encodeComponent(orderId)}', token: token),
    );
    return _parseOrder(response);
  }

  /// Seller: `placed` → `shipped` for products. Optional tracking update.
  Future<BackendOrderDetail> shipOrder(
    String orderId, {
    String? trackingCode,
    String? note,
  }) async {
    _uuid(orderId, 'order');
    final body = <String, dynamic>{};
    final tracking = trackingCode?.trim();
    if (tracking != null && tracking.isNotEmpty) {
      if (tracking.length < trackingCodeMin ||
          tracking.length > trackingCodeMax) {
        throw OrdersApiException(
          'Tracking code must be from $trackingCodeMin to $trackingCodeMax characters.',
        );
      }
      body['trackingCode'] = tracking;
    }
    final text = note?.trim();
    if (text != null && text.isNotEmpty) {
      if (text.length > noteMax) {
        throw OrdersApiException('Note must be at most $noteMax characters.');
      }
      body['note'] = text;
    }
    final token = await _token();
    final response = await _request(
      () => client.post(
        'orders/${Uri.encodeComponent(orderId)}/ship',
        data: body.isEmpty ? null : body,
        token: token,
      ),
    );
    return _parseOrder(response);
  }

  /// Seller: mark product delivered or service work done.
  Future<BackendOrderDetail> markDelivered(
    String orderId, {
    String? note,
  }) async {
    _uuid(orderId, 'order');
    final body = <String, dynamic>{};
    final text = note?.trim();
    if (text != null && text.isNotEmpty) {
      if (text.length > noteMax) {
        throw OrdersApiException('Note must be at most $noteMax characters.');
      }
      body['note'] = text;
    }
    final token = await _token();
    final response = await _request(
      () => client.post(
        'orders/${Uri.encodeComponent(orderId)}/delivered',
        data: body.isEmpty ? null : body,
        token: token,
      ),
    );
    return _parseOrder(response);
  }

  /// Buyer: confirm receipt / completion.
  Future<BackendOrderDetail> confirmOrder(String orderId) async {
    _uuid(orderId, 'order');
    final token = await _token();
    final response = await _request(
      () => client.post(
        'orders/${Uri.encodeComponent(orderId)}/confirm',
        token: token,
      ),
    );
    return _parseOrder(response);
  }

  /// Buyer or seller while the order is still `placed`. Stock restoration is
  /// server-side.
  Future<BackendOrderDetail> cancelOrder(
    String orderId, {
    required String reason,
  }) async {
    _uuid(orderId, 'order');
    final text = reason.trim();
    if (text.length < cancelReasonMin || text.length > cancelReasonMax) {
      throw OrdersApiException(
        'Cancellation reason must be from $cancelReasonMin to $cancelReasonMax characters.',
      );
    }
    final token = await _token();
    final response = await _request(
      () => client.post(
        'orders/${Uri.encodeComponent(orderId)}/cancel',
        data: {'reason': text},
        token: token,
      ),
    );
    return _parseOrder(response);
  }

  /// Opens a dispute. Photo URLs must already come from
  /// `POST /uploads?purpose=dispute` (see [uploadDisputePhoto]).
  Future<BackendDisputeDetail> openDispute(
    String orderId, {
    required String reason,
    List<String> photos = const [],
  }) async {
    _uuid(orderId, 'order');
    final text = reason.trim();
    if (text.length < disputeReasonMin || text.length > disputeReasonMax) {
      throw OrdersApiException(
        'Dispute reason must be from $disputeReasonMin to $disputeReasonMax characters.',
      );
    }
    if (photos.length > disputePhotosMax) {
      throw OrdersApiException(
        'At most $disputePhotosMax dispute photos are allowed.',
      );
    }
    final urls = <String>[];
    for (final photo in photos) {
      final url = photo.trim();
      if (url.isEmpty) {
        throw const OrdersApiException('Dispute photo URLs cannot be empty.');
      }
      urls.add(url);
    }
    final token = await _token();
    final response = await _request(
      () => client.post(
        'orders/${Uri.encodeComponent(orderId)}/dispute',
        data: {'reason': text, if (urls.isNotEmpty) 'photos': urls},
        token: token,
      ),
    );
    return _parseDispute(response);
  }

  /// `GET /disputes/{id}` — dispute detail with its message thread.
  Future<BackendDisputeDetail> getDispute(String disputeId) async {
    _uuid(disputeId, 'dispute');
    final token = await _token();
    final response = await _request(
      () => client.get(
        'disputes/${Uri.encodeComponent(disputeId)}',
        token: token,
      ),
    );
    return _parseDispute(response);
  }

  static const disputeMessageMax = 2000;

  /// `POST /disputes/{id}/messages` — reply in the dispute thread.
  Future<BackendDisputeDetail> sendDisputeMessage(
    String disputeId, {
    required String message,
    List<String> photos = const [],
  }) async {
    _uuid(disputeId, 'dispute');
    final text = message.trim();
    if ((text.isEmpty && photos.isEmpty) || text.length > disputeMessageMax) {
      throw const OrdersApiException(
        'Write a message of up to 2000 characters.',
      );
    }
    if (photos.length > disputePhotosMax) {
      throw OrdersApiException(
        'At most $disputePhotosMax dispute photos are allowed.',
      );
    }
    final token = await _token();
    final response = await _request(
      () => client.post(
        'disputes/${Uri.encodeComponent(disputeId)}/messages',
        data: {
          if (text.isNotEmpty) 'message': text,
          if (photos.isNotEmpty) 'photos': photos,
        },
        token: token,
      ),
    );
    return _parseDispute(response);
  }

  /// `POST /uploads?purpose=dispute` — returns the uploaded photo URL.
  Future<String> uploadDisputePhoto(File file) async {
    if (!await file.exists()) {
      throw const OrdersApiException('The photo file is missing.');
    }
    final length = await file.length();
    if (length <= 0 || length > 5 * 1024 * 1024) {
      throw const OrdersApiException('Each photo must be 5 MB or smaller.');
    }
    final name = p.basename(file.path);
    final ext = p.extension(name).toLowerCase().replaceFirst('.', '');
    if (!const {'jpg', 'jpeg', 'png', 'webp'}.contains(ext)) {
      throw const OrdersApiException(
        'Only JPG, PNG or WebP photos are allowed.',
      );
    }
    final format = ext == 'jpg' ? 'jpeg' : ext;
    final token = await _token();
    final response = await _request(() async {
      final multipart = await MultipartFile.fromFile(
        file.path,
        filename: name,
        contentType: DioMediaType('image', format),
      );
      return client.postMultipart(
        'uploads?purpose=dispute',
        token: token,
        data: FormData.fromMap({'file': multipart}),
      );
    });
    final data = response['data'];
    final url = data is Map ? data['url'] : null;
    if (response['success'] != true || url is! String || url.trim().isEmpty) {
      throw const FormatException('Photo upload was not confirmed.');
    }
    return url.trim();
  }

  Future<BackendOrderListPage> _list(
    String path, {
    required BackendOrderListTab tab,
    required BackendOrderStatus? status,
    required BackendCartListingType? postType,
    required int page,
    required int limit,
  }) async {
    if (page < 1) throw const OrdersApiException('Page must be at least 1.');
    if (limit < 1 || limit > maxLimit) {
      throw OrdersApiException('Limit must be from 1 to $maxLimit.');
    }
    final query = <String, String>{
      'tab': tab.wire,
      'page': '$page',
      'limit': '$limit',
    };
    if (status != null) query['status'] = status.wire;
    if (postType != null) query['postType'] = postType.name;
    final token = await _token();
    final response = await _request(
      () => client.get(_withQuery(path, query), token: token),
    );
    return _parseList(response);
  }

  void _validateAddress(BackendDeliveryAddress address) {
    if (address.fullName.trim().isEmpty ||
        address.fullName.trim().length > 100 ||
        address.phone.trim().isEmpty ||
        address.province.trim().isEmpty ||
        address.province.trim().length > 100 ||
        address.city.trim().isEmpty ||
        address.city.trim().length > 100 ||
        address.address.trim().isEmpty ||
        address.address.trim().length > 500) {
      throw const OrdersApiException('Delivery address is incomplete.');
    }
    final postal = address.postalCode?.trim();
    if (postal != null && postal.length > 20) {
      throw const OrdersApiException('Postal code is too long.');
    }
  }

  void _uuid(String id, String label) {
    if (!ProfileCategory.isBackendId(id)) {
      throw OrdersApiException('Invalid $label ID.');
    }
  }

  PlaceOrdersResult _parsePlaceOrders(Map<String, dynamic> response) {
    final data = response['data'];
    if (response['success'] != true || data is! Map) {
      throw const FormatException('Invalid place-orders response.');
    }
    return PlaceOrdersResult.fromJson(Map<String, dynamic>.from(data));
  }

  BackendOrderListPage _parseList(Map<String, dynamic> response) {
    final data = response['data'];
    if (response['success'] != true || data is! Map) {
      throw const FormatException('Invalid order list response.');
    }
    return BackendOrderListPage.fromJson(Map<String, dynamic>.from(data));
  }

  BackendOrderDetail _parseOrder(Map<String, dynamic> response) {
    final data = response['data'];
    if (response['success'] != true || data is! Map) {
      throw const FormatException('Invalid order response.');
    }
    return BackendOrderDetail.fromJson(Map<String, dynamic>.from(data));
  }

  BackendDisputeDetail _parseDispute(Map<String, dynamic> response) {
    final data = response['data'];
    if (response['success'] != true || data is! Map) {
      throw const FormatException('Invalid dispute response.');
    }
    return BackendDisputeDetail.fromJson(Map<String, dynamic>.from(data));
  }

  void _checkAccount() {
    if (!isCurrentAccount()) {
      throw const OrdersApiException('Your account changed. Sign in again.');
    }
  }

  Future<String> _token() async {
    _checkAccount();
    final value = (await tokens.getToken())?.trim();
    _checkAccount();
    if (value == null || value.isEmpty || value.contains(RegExp(r'[\r\n]'))) {
      await onUnauthorized();
      throw const OrdersApiException('Your session has expired.');
    }
    return value;
  }

  Future<T> _request<T>(Future<T> Function() action) async {
    _checkAccount();
    try {
      final result = await action();
      _checkAccount();
      return result;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 && isCurrentAccount()) {
        await onUnauthorized();
      }
      throw OrdersApiException.fromDio(error);
    }
  }

  String _withQuery(String path, Map<String, String> query) {
    final params = <String>[
      for (final entry in query.entries)
        '${Uri.encodeQueryComponent(entry.key)}=${Uri.encodeQueryComponent(entry.value)}',
    ];
    return '$path?${params.join('&')}';
  }
}

class OrdersApiException implements Exception {
  const OrdersApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const [],
  });

  final String message;
  final int? statusCode;
  final List<OrdersFieldError> fieldErrors;

  bool get isValidation => statusCode == 400;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isRateLimited => statusCode == 429;
  bool get isNetwork => statusCode == null;

  /// Checkout must show new cart prices and only then resubmit with
  /// `acceptPriceChanges: true`. The ErrorResponse does not include old/new
  /// amounts — refresh the cart first.
  bool get isPriceChanged {
    if (!isConflict) return false;
    if (_isPriceChangedToken(message)) return true;
    for (final error in fieldErrors) {
      if (_isPriceChangedToken(error.message)) return true;
    }
    return false;
  }

  /// Cart-line problems from 409 `errors[]` paths `items.<cartItemId>`.
  List<OrdersCartItemConflict> get cartItemConflicts {
    final conflicts = <OrdersCartItemConflict>[];
    for (final error in fieldErrors) {
      final path = error.path;
      if (path == null || !path.startsWith('items.')) continue;
      final id = path.substring('items.'.length).trim();
      if (id.isEmpty) continue;
      conflicts.add(
        OrdersCartItemConflict(cartItemId: id, problem: error.message),
      );
    }
    return List.unmodifiable(conflicts);
  }

  factory OrdersApiException.fromDio(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map) {
      final message = data['message'];
      final errors = <OrdersFieldError>[];
      final raw = data['errors'];
      if (raw is List) {
        for (final entry in raw) {
          if (entry is! Map) continue;
          final text = entry['message'];
          if (text is! String || text.isEmpty) continue;
          final path = entry['path'];
          errors.add(
            OrdersFieldError(path: path is String ? path : null, message: text),
          );
        }
      }
      if (message is String && message.isNotEmpty) {
        return OrdersApiException(
          message,
          statusCode: status,
          fieldErrors: List.unmodifiable(errors),
        );
      }
    }
    if (status == null) {
      return const OrdersApiException('Could not reach the server.');
    }
    return OrdersApiException('The order request failed.', statusCode: status);
  }

  static bool _isPriceChangedToken(String value) {
    final normalized = value.trim().toLowerCase();
    return normalized == 'price_changed' ||
        normalized.contains('price_changed');
  }
}

class OrdersFieldError {
  const OrdersFieldError({required this.path, required this.message});
  final String? path;
  final String message;
}

class OrdersCartItemConflict {
  const OrdersCartItemConflict({
    required this.cartItemId,
    required this.problem,
  });
  final String cartItemId;
  final String problem;
}
