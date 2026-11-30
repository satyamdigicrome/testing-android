import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/features/orders/cubit/order_detail_state.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

/// Buyer actions for an order notification. Seller mutations are not shown.
class BuyerOrderSheetActions extends StatelessWidget {
  const BuyerOrderSheetActions({
    super.key,
    required this.state,
    required this.onConfirm,
    required this.onViewFull,
  });

  final OrderDetailState state;
  final VoidCallback onConfirm;
  final VoidCallback onViewFull;

  @override
  Widget build(BuildContext context) {
    final pending = state.actionPending;
    final canConfirm = state.canConfirm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton(
          onPressed: pending ? null : onViewFull,
          child: const Text(
            ProviderOrderStrings.viewFullOrderDetails,
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
          ),
        ),
        if (canConfirm) ...[
          const SizedBox(height: 8),
          AppButton(
            label: ReceiptStrings.confirmReceipt,
            isLoading: pending,
            onPressed: pending ? null : onConfirm,
          ),
        ],
      ],
    );
  }
}
