import 'package:dio/dio.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/user_dashboard/domain/user_dashboard.dart';

class ApiDashboardRepository {
  const ApiDashboardRepository(this._orders);

  final ApiOrdersRepository _orders;

  Future<UserDashboard> load(DashboardPeriod period) async {
    if (!_orders.isCurrentAccount()) {
      throw const OrdersApiException('Your account changed. Sign in again.');
    }
    final token = (await _orders.tokens.getToken())?.trim();
    if (token == null || token.isEmpty) {
      await _orders.onUnauthorized();
      throw const OrdersApiException('Your session has expired.');
    }
    try {
      final response = await _orders.client.get(
        'users/me/dashboard?period=${period.wire}',
        token: token,
      );
      final data = response['data'];
      if (response['success'] != true || data is! Map) {
        throw const FormatException('Invalid dashboard response.');
      }
      return UserDashboard.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) await _orders.onUnauthorized();
      throw OrdersApiException.fromDio(error);
    }
  }
}
