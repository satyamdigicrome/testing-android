import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/order_information_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/work_timer/domain/work_billing.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_bill_rows.dart';

class SellerOrderSheetSummary extends StatelessWidget {
  const SellerOrderSheetSummary({
    super.key,
    required this.order,
    this.detail,
    this.bill,
  });

  final CartOrder order;
  final BackendOrderDetail? detail;

  /// The finished work, which changes what the order comes to.
  final WorkBill? bill;

  @override
  Widget build(BuildContext context) {
    final bill = this.bill;
    final difference = bill == null ? null : workDifference(bill);
    final total = bill == null
        ? order.total
        : tomanHundredthsFromRial(bill.total);
    final shippingName = detail?.shippingMethod?.trim();
    final shippingValue = shippingName == null || shippingName.isEmpty
        ? '${cartMoney(order.charges)} ${CartStrings.toman}'
        : '$shippingName · ${cartMoney(order.charges)} ${CartStrings.toman}';
    final rows = <(String, String)>[
      (
        CartStrings.subtotal,
        '${cartMoney(order.subtotal)} ${CartStrings.toman}',
      ),
      (OrderInformationStrings.shippingMethod, shippingValue),
      (ReceiptStrings.paymentMethod, order.method.label),
      if (bill != null)
        (WorkTimerStrings.workTime, WorkTimerStrings.clock(bill.worked)),
      if (difference != null)
        (difference.$1, '${difference.$2} ${CartStrings.toman}'),
      (CartStrings.total, '${cartMoney(total)} ${CartStrings.toman}'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    row.$2,
                    textAlign: TextAlign.left,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.body,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    row.$1,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.helper,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
