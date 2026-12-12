// dart format width=100

enum PaymentMethod {
  melli('بانک ملی'),
  mellat('بانک ملت'),
  saman('بانک سامان'),

  cashOnDelivery('پرداخت در محل'),

  online('آنلاین'),

  unknown('روش پرداخت در دسترس نیست');

  const PaymentMethod(this.label);
  final String label;
  String get asset => 'assets/banks/$name.svg';

  bool get isBank => this != cashOnDelivery && this != online && this != unknown;
}
