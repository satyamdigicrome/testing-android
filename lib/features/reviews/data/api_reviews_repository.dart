import 'dart:io';

import 'package:dio/dio.dart';
import 'package:hywork/core/network/api_client/api_client.dart';
import 'package:hywork/core/security/secure_token/secure_token.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/reviews/domain/review.dart';

class ApiReviewsRepository {
  ApiReviewsRepository({
    required this.client,
    required this.tokens,
    required this.isCurrentAccount,
    required this.onUnauthorized,
    required this.uploadPhoto,
  });

  factory ApiReviewsRepository.from(ApiOrdersRepository orders) =>
      ApiReviewsRepository(
        client: orders.client,
        tokens: orders.tokens,
        isCurrentAccount: orders.isCurrentAccount,
        onUnauthorized: orders.onUnauthorized,
        uploadPhoto: (file) => orders.uploadPhoto(file, purpose: 'review'),
      );

  final ApiClient client;
  final SecureTokenStore tokens;
  final bool Function() isCurrentAccount;
  final Future<void> Function() onUnauthorized;
  final Future<String> Function(File file) uploadPhoto;

  static const textMax = 1000;
  static const photosMax = 5;
  static const pageSize = 20;

  Future<Review> create({
    required String orderId,
    required String postId,
    required int rating,
    String? text,
    List<String> photos = const [],
  }) async {
    final body = text?.trim();
    final response = await _send(
      (token) => client.post(
        'reviews',
        token: token,
        data: {
          'orderId': orderId,
          'postId': postId,
          'rating': rating.clamp(1, 5),
          if (body != null && body.isNotEmpty) 'text': body,
          if (photos.isNotEmpty) 'photos': photos,
        },
      ),
    );
    return _review(response);
  }

  Future<Review> update(
    String id, {
    required int rating,
    required List<String> photos,
    String? text,
  }) async {
    final body = text?.trim();
    final response = await _send(
      (token) => client.patch(
        'reviews/${Uri.encodeComponent(id)}',
        token: token,
        data: {
          'rating': rating.clamp(1, 5),
          'text': body == null || body.isEmpty ? null : body,
          'photos': photos,
        },
      ),
    );
    return _review(response);
  }

  Future<Review> reply(String id, String text) async {
    final response = await _send(
      (token) => client.post(
        'reviews/${Uri.encodeComponent(id)}/reply',
        token: token,
        data: {'text': text.trim()},
      ),
    );
    return _review(response);
  }

  Future<ReviewsPage> mine({
    ReviewSort sort = ReviewSort.newest,
    int page = 1,
  }) async {
    final query = _query(sort: sort, page: page);
    final response = await _send(
      (token) => client.get('reviews/mine?$query', token: token),
    );
    return _page(response);
  }

  Future<ReviewsPage> forPost(
    String postId, {
    ReviewSort sort = ReviewSort.newest,
    int? rating,
    bool withPhotos = false,
    int page = 1,
  }) => _public(
    'posts/${Uri.encodeComponent(postId)}/reviews',
    sort: sort,
    rating: rating,
    withPhotos: withPhotos,
    page: page,
  );

  Future<ReviewsPage> forUser(
    String userId, {
    ReviewSort sort = ReviewSort.newest,
    int? rating,
    bool withPhotos = false,
    int page = 1,
  }) => _public(
    'users/${Uri.encodeComponent(userId)}/reviews',
    sort: sort,
    rating: rating,
    withPhotos: withPhotos,
    page: page,
  );

  Future<ReviewsPage> _public(
    String path, {
    required ReviewSort sort,
    required int? rating,
    required bool withPhotos,
    required int page,
  }) async {
    final query = _query(
      sort: sort,
      page: page,
      rating: rating,
      withPhotos: withPhotos,
    );
    final token = await _optionalToken();
    try {
      final response = await client.getPublic('$path?$query', token: token);
      return _page(response);
    } on DioException catch (error) {
      throw OrdersApiException.fromDio(error);
    }
  }

  String _query({
    required ReviewSort sort,
    required int page,
    int? rating,
    bool withPhotos = false,
  }) => Uri(
    queryParameters: {
      'sort': sort.wire,
      'page': '$page',
      'limit': '$pageSize',
      if (rating != null) 'rating': '$rating',
      if (withPhotos) 'withPhotos': 'true',
    },
  ).query;

  Future<String?> _optionalToken() async {
    if (!isCurrentAccount()) return null;
    final token = (await tokens.getToken())?.trim();
    if (token == null || token.isEmpty || token.contains(RegExp(r'[\r\n]'))) {
      return null;
    }
    return token;
  }

  Future<Map<String, dynamic>> _send(
    Future<Map<String, dynamic>> Function(String token) action,
  ) async {
    final token = await _optionalToken();
    if (token == null) {
      if (isCurrentAccount()) await onUnauthorized();
      throw const OrdersApiException('Your session has expired.');
    }
    try {
      return await action(token);
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 && isCurrentAccount()) {
        await onUnauthorized();
      }
      throw OrdersApiException.fromDio(error);
    }
  }

  Review _review(Map<String, dynamic> response) {
    final data = response['data'];
    if (response['success'] != true || data is! Map) {
      throw const FormatException('Invalid review response.');
    }
    return Review.fromJson(Map<String, dynamic>.from(data));
  }

  ReviewsPage _page(Map<String, dynamic> response) {
    final data = response['data'];
    if (response['success'] != true || data is! Map) {
      throw const FormatException('Invalid reviews response.');
    }
    return ReviewsPage.fromJson(Map<String, dynamic>.from(data));
  }
}
