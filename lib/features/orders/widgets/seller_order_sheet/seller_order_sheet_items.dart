import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/payment/widgets/order_information/order_information_item.dart';

class SellerOrderSheetItems extends StatelessWidget {
  const SellerOrderSheetItems({super.key, required this.order});

  final CartOrder order;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          PaymentStrings.orderDetails,
          textAlign: TextAlign.right,
          textDirection: TextDirection.ltr,
          style: AppTextStyles.sectionTitle,
        ),
        const SizedBox(height: 10),
        for (final item in order.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: OrderInformationItem(item: item, readOnly: true),
            ),
          ),
      ],
    );
  }
}
