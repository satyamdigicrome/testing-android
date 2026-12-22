import 'package:dio/dio.dart';
import 'package:hywork/features/create_post/services/address_geocoder.dart';

/// The lookup the website uses (OpenStreetMap), so a spot gets the same address
/// in both. Unlike the phone's own lookup, it works without Google services.
class OnlineAddressGeocoder implements AddressGeocoder {
  OnlineAddressGeocoder({Dio? dio}) : _dio = dio ?? _client;

  static final _client = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 6),
      // OpenStreetMap turns away requests that do not name their app.
      headers: {'User-Agent': 'HyWork/1.0 (com.hywork.hywork)'},
    ),
  );

  final Dio _dio;

  @override
  Future<String?> addressFromCoordinates(
    double latitude,
    double longitude, {
    required String languageCode,
  }) async {
    final response = await _dio.get<dynamic>(
      'https://nominatim.openstreetmap.org/reverse',
      queryParameters: {
        'format': 'jsonv2',
        'lat': '$latitude',
        'lon': '$longitude',
        'accept-language': languageCode,
      },
    );
    final body = response.data;
    final address = body is Map ? body['display_name'] : null;
    if (address is! String || address.trim().isEmpty) return null;
    return address.trim();
  }
}
