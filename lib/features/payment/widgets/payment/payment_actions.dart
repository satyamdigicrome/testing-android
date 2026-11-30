import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

class PaymentActions extends StatelessWidget {
  const PaymentActions({
    super.key,
    this.onConfirm,
    this.isProcessing = false,
    this.confirmLabel = PaymentStrings.payment,
  });
  final VoidCallback? onConfirm;
  final bool isProcessing;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        Expanded(
          child: AppButton(
            label: 'Cancel',
            variant: AppButtonVariant.outlined,
            onPressed: isProcessing ? null : () => Navigator.of(context).pop(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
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
  );
}
