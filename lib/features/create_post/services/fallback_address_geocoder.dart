import 'package:hywork/features/create_post/services/address_geocoder.dart';
import 'package:hywork/features/create_post/services/device_address_geocoder.dart';
import 'package:hywork/features/create_post/services/online_address_geocoder.dart';

/// Asks each lookup in turn until one of them knows the address.
class FallbackAddressGeocoder implements AddressGeocoder {
  FallbackAddressGeocoder([List<AddressGeocoder>? lookups])
    : _lookups =
          lookups ?? [OnlineAddressGeocoder(), const DeviceAddressGeocoder()];

  static const _lookupTimeout = Duration(seconds: 8);

  final List<AddressGeocoder> _lookups;

  @override
  Future<String?> addressFromCoordinates(
    double latitude,
    double longitude, {
    required String languageCode,
  }) async {
    for (final lookup in _lookups) {
      try {
        final address = await lookup
            .addressFromCoordinates(
              latitude,
              longitude,
              languageCode: languageCode,
            )
            .timeout(_lookupTimeout);
        if (address != null) return address;
      } catch (_) {
        // The next lookup may still know it.
      }
    }
    return null;
  }
}
