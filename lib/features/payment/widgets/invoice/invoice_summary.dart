import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/payment/models/payment_details.dart';
import 'package:hywork/features/payment/utils/payment_money.dart';

import 'invoice_card.dart';

class InvoiceSummary extends StatelessWidget {
  const InvoiceSummary({super.key, required this.details});
  final PaymentDetails details;

  String _label(String label) =>
      (label == CartStrings.charges ? PaymentStrings.additionalCharges : label)
          .replaceFirst(RegExp(r':$'), '');

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InvoiceSection(
      title: PaymentStrings.paymentDetails,
      child: InvoiceCard(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
              child: Column(
                children: [
                  for (final row in details.summary)
                    InvoiceRow(label: _label(row.$1), value: row.$2),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    flex: 3,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            AppStrings.toman,
                            textDirection: TextDirection.ltr,
                            style: AppTextStyles.badgeLabel.copyWith(
                              color: colors.onPrimary,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            paymentMoney(details.total),
                            textDirection: TextDirection.ltr,
                            style: AppTextStyles.specificationsHeading.copyWith(
                              color: colors.onPrimary,
                              fontWeight: AppTextStyles.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    flex: 2,
                    child: Text(
                      PaymentStrings.totalAmountDue,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.ltr,
                      style: AppTextStyles.labelBold.copyWith(
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InvoicePaymentInfo extends StatelessWidget {
  const InvoicePaymentInfo({
    super.key,
    required this.order,
    required this.paidAt,
  });
  final CartOrder order;
  final DateTime paidAt;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final rows = [
      (ReceiptStrings.paymentMethod, order.method.label, false),
      (
        ReceiptStrings.paymentDate,
        localizations.formatMediumDate(paidAt),
        true,
      ),
      (
        ReceiptStrings.paymentTime,
        localizations.formatTimeOfDay(TimeOfDay.fromDateTime(paidAt)),
        true,
      ),
      (ReceiptStrings.currency, AppStrings.toman, false),
    ];
    return InvoiceCard(
      child: Column(
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  ReceiptStrings.paymentSuccessful,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.bodyBold,
                ),
              ),
              SizedBox(width: 12),
              InvoiceIconTile(AppIcons.check, color: AppColors.walletCredit),
            ],
          ),
          const SizedBox(height: 14),
          const InvoiceDashedDivider(),
          const SizedBox(height: 7),
          for (final (label, value, latinDigits) in rows)
            InvoiceRow(label: label, value: value, latinDigits: latinDigits),
        ],
      ),
    );
  }
}
