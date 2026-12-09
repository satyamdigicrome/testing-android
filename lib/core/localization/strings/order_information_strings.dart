abstract final class OrderInformationStrings {
  static const title = 'Order information';
  static const amountPayable = 'Amount payable';
  static const personalInformation = 'Personal Information';
  static const name = 'Name';
  static const surname = 'Surname';
  static const mobile = 'Mobile Number';
  static const city = 'City';
  static const province = 'Province';
  static const address = 'Address';
  static const postalCode = 'Postal Code';
  static const chooseAddress = 'Choose address on the map';

  // Placeholders shown inside fields, under each field's title.
  static const nameHint = 'Enter your first name';
  static const surnameHint = 'Enter your last name';
  static const mobileHint = 'e.g. 09121234567';
  static const cityHint = 'e.g. Tehran';
  static const provinceHint = 'e.g. Tehran';
  static const addressHint = 'Street, alley, building, unit';
  static const postalCodeHint = '10-digit postal code';
  static const invalidMobile = 'Enter a valid mobile number.';
  static const invalidPostalCode = 'Enter a valid postal code.';
  static const cartChanged =
      'Your Cart changed. Return to order information and review the total.';
  static const emptyCheckout = 'No items are selected for checkout.';
  static const shippingMethod = 'Shipping method';
  static const selectShipping = 'Select shipping';
  static const checkoutBlockedPartial =
      'Individual cart lines cannot be checked out until the backend supports line selection. Select a full seller group or the whole cart.';
  static const checkoutBlockedShipping =
      'Choose a shipping method from settings before placing a product order.';
  static const checkoutBlockedCod =
      'Select Cash on delivery to place this order.';
  static const checkoutBlockedPayment =
      'Cash on delivery is not available in app settings.';
  static const checkoutBlockedSettings =
      'Could not load checkout settings. Try again.';
  static const checkoutBlockedUnresolved =
      'A previous order submission is still unresolved. Review Order history before trying again.';
  static const checkoutBlockedProblems =
      'Remove unavailable cart items before checkout.';
  static const checkoutPriceChanged =
      'Cart prices changed. Review the new totals before confirming.';
  static const orderPlaced = 'Order placed.';
  static String requiredField(String label) => 'Enter ${label.toLowerCase()}.';
}
