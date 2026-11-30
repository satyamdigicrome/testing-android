import 'package:dio/dio.dart';
import 'package:hywork/core/network/api_client/api_client.dart';
import 'package:hywork/core/security/secure_token/secure_token.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/posts/domain/models/profile_category.dart';

/// Authenticated cart API. Mutations return the full updated [BackendCart].
///
/// Callers must not retry a mutation whose outcome is unknown.
class ApiCartRepository {
  ApiCartRepository(
    this.client,
    this.tokens, {
    required this.isCurrentAccount,
    required this.onUnauthorized,
  });

  final ApiClient client;
  final SecureTokenStore tokens;
  final bool Function() isCurrentAccount;
  final Future<void> Function() onUnauthorized;

  /// Server limit for one line. The cart also allows at most 50 lines.
  static const maxQuantity = 99;

  Future<BackendCart> getCart() async {
    final token = await _token();
    return _parseCart(await _request(() => client.get('cart', token: token)));
  }

  /// Adds [postId] (product or service). The same post again increases quantity.
  /// [quantity] is the number of units to add, from 1 to 99. Default is 1.
  Future<BackendCart> addItem(String postId, {int quantity = 1}) async {
    _uuid(postId, 'post');
    _quantity(quantity);
    final token = await _token();
    return _parseCart(
      await _request(
        () => client.post(
          'cart/items',
          data: {'postId': postId, 'quantity': quantity},
          token: token,
        ),
      ),
    );
  }

  /// Sets the line quantity. [cartItemId] is the cart row id, not the post id.
  /// The value is absolute (1–99), not a delta.
  Future<BackendCart> updateItemQuantity(
    String cartItemId,
    int quantity,
  ) async {
    _uuid(cartItemId, 'cart item');
    _quantity(quantity);
    final token = await _token();
    return _parseCart(
      await _request(
        () => client.patch(
          'cart/items/${Uri.encodeComponent(cartItemId)}',
          data: {'quantity': quantity},
          token: token,
        ),
      ),
    );
  }

  Future<BackendCart> removeItem(String cartItemId) async {
    _uuid(cartItemId, 'cart item');
    final token = await _token();
    return _parseCart(
      await _request(
        () => client.delete(
          'cart/items/${Uri.encodeComponent(cartItemId)}',
          token: token,
        ),
      ),
    );
  }

  Future<BackendCart> clearCart() async {
    final token = await _token();
    return _parseCart(
      await _request(() => client.delete('cart', token: token)),
    );
  }

  void _uuid(String id, String label) {
    if (!ProfileCategory.isBackendId(id)) {
      throw CartApiException('Invalid $label ID.');
    }
  }

  void _quantity(int quantity) {
    if (quantity < 1 || quantity > maxQuantity) {
      throw CartApiException('Quantity must be from 1 to $maxQuantity.');
    }
  }

  BackendCart _parseCart(Map<String, dynamic> response) {
    final data = response['data'];
    if (response['success'] != true || data is! Map) {
      throw const FormatException('Invalid cart response.');
    }
    return BackendCart.fromJson(Map<String, dynamic>.from(data));
  }

  void _checkAccount() {
    if (!isCurrentAccount()) {
      throw const CartApiException('Your account changed. Sign in again.');
    }
  }

  Future<String> _token() async {
    _checkAccount();
    final value = (await tokens.getToken())?.trim();
    _checkAccount();
    if (value == null || value.isEmpty || value.contains(RegExp(r'[\r\n]'))) {
      await onUnauthorized();
      throw const CartApiException('Your session has expired.');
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
      throw CartApiException.fromDio(error);
    }
  }
}

class CartApiException implements Exception {
  const CartApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const [],
  });

  final String message;
  final int? statusCode;
  final List<CartFieldError> fieldErrors;

  bool get isValidation => statusCode == 400;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isNetwork => statusCode == null;

  factory CartApiException.fromDio(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map) {
      final message = data['message'];
      final errors = <CartFieldError>[];
      final raw = data['errors'];
      if (raw is List) {
        for (final entry in raw) {
          if (entry is! Map) continue;
          final text = entry['message'];
          if (text is! String || text.isEmpty) continue;
          final path = entry['path'];
          errors.add(
            CartFieldError(path: path is String ? path : null, message: text),
          );
        }
      }
      if (message is String && message.isNotEmpty) {
        return CartApiException(
          message,
          statusCode: status,
          fieldErrors: List.unmodifiable(errors),
        );
      }
    }
    if (status == null) {
      return const CartApiException('Could not reach the server.');
    }
    return CartApiException('The cart request failed.', statusCode: status);
  }
}

class CartFieldError {
  const CartFieldError({required this.path, required this.message});
  final String? path;
  final String message;
}
