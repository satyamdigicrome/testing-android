// dart format width=100

enum PaymentMethod {
  melli('Bank Melli'),
  mellat('Bank Mellat'),
  saman('Saman Bank'),

  cashOnDelivery('Cash on delivery'),

  online('Online'),

  unknown('Payment method unavailable');

  const PaymentMethod(this.label);
  final String label;
  String get asset => 'assets/banks/$name.svg';

  bool get isBank => this != cashOnDelivery && this != online && this != unknown;
}
