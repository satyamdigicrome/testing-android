import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/payment/models/payment_details.dart';
import 'package:hywork/features/work_timer/domain/work_billing.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_bill_rows.dart';

/// What the order comes to, with the cost of the work in [bill] once it is
/// finished.
PaymentDetails receiptDetails(CartOrder order, {WorkBill? bill}) =>
    PaymentDetails(
      total: bill == null ? order.total : tomanHundredthsFromRial(bill.total),
      summary: [
        (CartStrings.subtotal, cartMoney(order.subtotal)),
        (CartStrings.discount, cartMoney(order.discount)),
        (CartStrings.charges, cartMoney(order.charges)),
        if (bill != null) ?workDifference(bill),
      ],
      customer: order.customer,
      address: order.address,
      phone: order.phone,
      items: order.items,
      checkoutId: order.checkoutId,
    );
