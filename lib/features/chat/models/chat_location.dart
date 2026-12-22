class ChatLocation {
  const ChatLocation({
    required this.address,
    required this.latitude,
    required this.longitude,
  });
  final String address;
  final double latitude, longitude;

  static const mark = '📍';
  static final _format = RegExp(
    '^$mark (.+)\nhttps://www\\.openstreetmap\\.org/'
    r'\?mlat=(-?[\d.]+)&mlon=(-?[\d.]+)\S*$',
  );

  /// The server carries text and photos only, so a location travels as its
  /// address and a map link, which also reads well on the website.
  static ChatLocation? fromText(String text) {
    final match = _format.firstMatch(text.trim());
    final latitude = double.tryParse(match?[2] ?? '');
    final longitude = double.tryParse(match?[3] ?? '');
    if (latitude == null || longitude == null) return null;
    final location = ChatLocation(
      address: match![1]!,
      latitude: latitude,
      longitude: longitude,
    );
    return location.isValid ? location : null;
  }

  String toText() =>
      '$mark ${address.replaceAll(RegExp(r'\s+'), ' ').trim()}\n$mapUri';

  bool get isValid =>
      address.trim().isNotEmpty &&
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;
  Uri get mapUri => Uri.parse(
    'https://www.openstreetmap.org/'
    '?mlat=$latitude&mlon=$longitude#map=16/$latitude/$longitude',
  );
}
