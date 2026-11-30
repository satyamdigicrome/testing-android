import 'package:dio/dio.dart';
import 'package:hywork/core/network/api_client/api_client.dart';
import 'package:hywork/features/settings/domain/backend_settings.dart';

/// Public `GET /settings`. Does not request a session and does not fetch on
/// construction.
class ApiSettingsRepository {
  ApiSettingsRepository(this.client);

  final ApiClient client;

  Future<BackendSettings> getSettings() async {
    try {
      final response = await client.getPublic('settings');
      final data = response['data'];
      if (response['success'] != true || data is! Map) {
        throw const FormatException('Invalid settings response.');
      }
      return BackendSettings.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      throw SettingsApiException.fromDio(error);
    }
  }
}

class SettingsApiException implements Exception {
  const SettingsApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory SettingsApiException.fromDio(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map &&
        data['message'] is String &&
        (data['message'] as String).isNotEmpty) {
      return SettingsApiException(
        data['message'] as String,
        statusCode: status,
      );
    }
    if (status == null) {
      return const SettingsApiException('Could not reach the server.');
    }
    return SettingsApiException('Could not load settings.', statusCode: status);
  }
}
