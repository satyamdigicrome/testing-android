class PostFeature {
  const PostFeature({
    required this.name,
    required this.value,
    this.apiValue,
    this.unit,
  });
  final String name;
  final String value;

  final Object? apiValue;
  final String? unit;
  Map<String, dynamic> toJson() => {
    'name': name,
    'value': value,
    if (apiValue != null) 'apiValue': apiValue,
    if (unit != null) 'unit': unit,
  };
  factory PostFeature.fromJson(Map<String, dynamic> json) => PostFeature(
    name: json['name'] as String,
    value: json['value'] as String,
    apiValue: json['apiValue'],
    unit: json['unit'] as String?,
  );
}

class PostSchedule {
  const PostSchedule({required this.startsAt, required this.endsAt});
  final DateTime startsAt;
  final DateTime endsAt;
  factory PostSchedule.fromJson(Map<String, dynamic> json) => PostSchedule(
    startsAt: DateTime.parse(json['startsAt'] as String).toLocal(),
    endsAt: DateTime.parse((json['endsAt'] ?? json['startsAt']) as String)
        .toLocal(),
  );
  Map<String, dynamic> toJson() => {
    'startsAt': startsAt.toUtc().toIso8601String(),
    'endsAt': endsAt.toUtc().toIso8601String(),
  };
}

class PostAddress {
  const PostAddress({
    required this.address,
    this.latitude,
    this.longitude,
    this.city = '',
    this.province = '',
    this.postalCode = '',
    this.buildingNumber = '',
    this.unitNumber = '',
  });
  final String address, city, province, postalCode, buildingNumber, unitNumber;
  final double? latitude;
  final double? longitude;
  bool get hasCoordinates => latitude != null && longitude != null;

  /// The city or area alone, for showing beside a seller. The full address is
  /// shown only on the search map.
  String get place =>
      city.trim().isNotEmpty ? city.trim() : shortPlaceName(address);

  factory PostAddress.fromJson(Map<String, dynamic> json) => PostAddress(
    address: json['address'] as String,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    city: json['city'] as String? ?? '',
    province: json['province'] as String? ?? '',
    postalCode: json['postalCode'] as String? ?? '',
    buildingNumber: json['buildingNumber'] as String? ?? '',
    unitNumber: json['unitNumber'] as String? ?? '',
  );
  Map<String, dynamic> toJson() => {
    'address': address,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    if (city.isNotEmpty) 'city': city,
    if (province.isNotEmpty) 'province': province,
    if (postalCode.isNotEmpty) 'postalCode': postalCode,
    if (buildingNumber.isNotEmpty) 'buildingNumber': buildingNumber,
    if (unitNumber.isNotEmpty) 'unitNumber': unitNumber,
  };
}

final _placeSeparator = RegExp(r'[،,]');
final _cityPart = RegExp(r'(?:^|\s)شهر\s+(.+)$');
final _numberPart = RegExp(r'^[\d۰-۹٠-٩\-–\s]+$');

/// The city of a full address, such as "تهران" from
/// "…، منطقه ۱۱ شهر تهران، شهرستان تهران، استان تهران، ۱۱۱۳۷-۸۰۰۰۶، ایران".
/// A short place such as "Karaj" is returned as it is.
String shortPlaceName(String address) {
  final parts = [
    for (final part in address.split(_placeSeparator))
      if (part.trim().isNotEmpty) part.trim(),
  ];
  if (parts.length <= 1) return address.trim();
  String? named(String before, String after) {
    for (final part in parts) {
      if (before.isNotEmpty && part.startsWith('$before ')) {
        final rest = part.substring(before.length + 1).trim();
        if (rest.isNotEmpty) return rest;
      }
      if (after.isNotEmpty && part.endsWith(' $after')) {
        final rest = part.substring(0, part.length - after.length - 1).trim();
        if (rest.isNotEmpty) return rest;
      }
    }
    return null;
  }

  final county = named('شهرستان', 'County');
  if (county != null) return county;
  for (final part in parts) {
    final city = _cityPart.firstMatch(part)?.group(1)?.trim();
    if (city != null && city.isNotEmpty) return city;
  }
  final province = named('استان', 'Province');
  if (province != null) return province;
  final kept = [
    for (final part in parts)
      if (!_numberPart.hasMatch(part) &&
          part != 'ایران' &&
          part.toLowerCase() != 'iran')
        part,
  ];
  return kept.isEmpty ? parts.first : kept.last;
}
