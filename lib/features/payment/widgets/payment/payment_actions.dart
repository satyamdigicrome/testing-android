import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/utils/payment_money.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_card.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

/// The bar under the checkout: the amount to pay, then cancel and confirm.
class PaymentActions extends StatelessWidget {
  const PaymentActions({
    super.key,
    this.onConfirm,
    this.isProcessing = false,
    this.confirmLabel = PaymentStrings.payment,
    this.total,
  });
  final VoidCallback? onConfirm;
  final bool isProcessing;
  final String confirmLabel;
  final int? total;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border(
        top: BorderSide(color: Theme.of(context).dividerColor, width: .5),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (total != null) ...[
            Row(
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
                            color: invoiceMutedColor(context),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          paymentMoney(total!),
                          textDirection: TextDirection.ltr,
                          style: AppTextStyles.specificationsHeading.copyWith(
                            fontWeight: AppTextStyles.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Text(
                    PaymentStrings.totalAmountDue,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.label.copyWith(
                      color: invoiceMutedColor(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                flex: 2,
                child: AppButton(
                  label: 'انصراف',
                  variant: AppButtonVariant.outlined,
                  onPressed: isProcessing
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: AppButton(
                  label: confirmLabel,
                  isLoading: isProcessing,
                  onPressed: onConfirm == null
                      ? null
                      : isProcessing
                      ? null
                      : onConfirm,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
