abstract interface class AddressGeocoder {
  Future<String?> addressFromCoordinates(
    double latitude,
    double longitude, {
    required String languageCode,
  });
}
