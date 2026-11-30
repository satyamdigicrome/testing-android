/// Public app settings from `GET /settings`.
///
/// Money fields are whole rial. Shipping methods are checkout options; this
/// model does not decide whether a service-only order should use one.
class BackendSettings {
  const BackendSettings({
    required this.shippingMethods,
    required this.paymentMethods,
    required this.currency,
    required this.productCommissionRate,
    required this.serviceCommissionRate,
    required this.maxPhotosPerPost,
    required this.maintenanceMode,
  });

  final List<BackendShippingMethod> shippingMethods;
  final List<String> paymentMethods;

  /// Documented currency code. Live value is `IRR` (rial).
  final String currency;

  /// Percent rates as returned. Not applied by this client.
  final num productCommissionRate;
  final num serviceCommissionRate;
  final int maxPhotosPerPost;
  final bool maintenanceMode;

  factory BackendSettings.fromJson(Map<String, dynamic> json) {
    final shipping = json['shippingMethods'];
    final payments = json['paymentMethods'];
    final currency = json['currency'];
    if (shipping is! List ||
        payments is! List ||
        currency is! String ||
        currency.isEmpty ||
        json['maintenanceMode'] is! bool) {
      throw const FormatException('Invalid settings response.');
    }
    return BackendSettings(
      shippingMethods: List.unmodifiable([
        for (final method in shipping)
          if (method is Map)
            BackendShippingMethod.fromJson(Map<String, dynamic>.from(method))
          else
            throw const FormatException('Invalid shipping method.'),
      ]),
      paymentMethods: List.unmodifiable([
        for (final method in payments)
          if (method is String && method.isNotEmpty)
            method
          else
            throw const FormatException('Invalid payment method.'),
      ]),
      currency: currency,
      productCommissionRate: _rate(json['productCommissionRate']),
      serviceCommissionRate: _rate(json['serviceCommissionRate']),
      maxPhotosPerPost: _photos(json['maxPhotosPerPost']),
      maintenanceMode: json['maintenanceMode'] as bool,
    );
  }
}

class BackendShippingMethod {
  const BackendShippingMethod({
    required this.key,
    required this.name,
    required this.cost,
  });

  final String key;

  /// Server label. May be Persian.
  final String name;

  /// Cost in rial.
  final int cost;

  factory BackendShippingMethod.fromJson(Map<String, dynamic> json) {
    final key = json['key'];
    final name = json['name'];
    final cost = json['cost'];
    if (key is! String ||
        key.isEmpty ||
        name is! String ||
        name.isEmpty ||
        cost is! int ||
        cost < 0) {
      throw const FormatException('Invalid shipping method.');
    }
    return BackendShippingMethod(key: key, name: name, cost: cost);
  }
}

num _rate(Object? value) {
  if (value is! num || !value.isFinite || value < 0) {
    throw const FormatException('Invalid commission rate.');
  }
  return value;
}

int _photos(Object? value) {
  if (value is! int || value < 0) {
    throw const FormatException('Invalid photo limit.');
  }
  return value;
}
