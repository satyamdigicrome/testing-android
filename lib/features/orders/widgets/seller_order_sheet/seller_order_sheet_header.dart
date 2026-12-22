import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class SellerOrderSheetHeader extends StatelessWidget {
  const SellerOrderSheetHeader({
    super.key,
    required this.order,
    required this.onClose,
    this.partyName,
  });

  final CartOrder order;
  final VoidCallback onClose;

  final String? partyName;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(order.createdAt);
    final named = partyName?.trim();
    final buyer = named != null && named.isNotEmpty
        ? named
        : order.buyer?.name.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: AppStrings.back,
              onPressed: onClose,
              icon: const AppIcon(AppIcons.close, size: AppIcons.backSize),
            ),
            const Spacer(),
            Flexible(
              child: Text(
                order.invoiceId ?? order.id,
                textAlign: TextAlign.right,
                textDirection: TextDirection.ltr,
                style: AppTextStyles.sectionTitle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            text: '${ReceiptStrings.invoiceDate}: ',
            children: [TextSpan(text: date, style: AppTextStyles.latinDigits)],
          ),
          textAlign: TextAlign.right,
          textDirection: TextDirection.ltr,
          style: AppTextStyles.helper,
        ),
        if (buyer != null && buyer.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            buyer,
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
            style: AppTextStyles.body,
          ),
        ],
        if (order.status != null) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              order.status!.label,
              textAlign: TextAlign.right,
              textDirection: TextDirection.ltr,
              style: AppTextStyles.bodyBold,
            ),
          ),
        ],
      ],
    );
  }
}
