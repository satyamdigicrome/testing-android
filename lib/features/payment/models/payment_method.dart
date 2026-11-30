// dart format width=100

enum PaymentMethod {
  melli('Bank Melli'),
  mellat('Bank Mellat'),
  saman('Saman Bank'),

  /// Backend COD. Not a bank gateway option.
  cashOnDelivery('Cash on delivery'),

  /// Backend `online`. No provider is integrated yet — display only.
  online('Online'),

  /// Missing or unrecognized backend payment method.
  unknown('Payment method unavailable');

  const PaymentMethod(this.label);
  final String label;
  String get asset => 'assets/banks/$name.svg';

  bool get isBank => this != cashOnDelivery && this != online && this != unknown;
}
