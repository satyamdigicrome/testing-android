import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/order_information_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';

class SellerOrderSheetSummary extends StatelessWidget {
  const SellerOrderSheetSummary({super.key, required this.order, this.detail});

  final CartOrder order;
  final BackendOrderDetail? detail;

  @override
  Widget build(BuildContext context) {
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
      (CartStrings.total, '${cartMoney(order.total)} ${CartStrings.toman}'),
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
                Text(
                  row.$1,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.helper,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
