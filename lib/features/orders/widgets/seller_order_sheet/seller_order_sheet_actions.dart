import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/orders/cubit/order_detail_state.dart';
import 'package:hywork/features/orders/domain/seller_order_acceptance.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

class SellerOrderSheetActions extends StatelessWidget {
  const SellerOrderSheetActions({
    super.key,
    required this.state,
    required this.order,
    required this.isService,
    required this.onShipOrDeliver,
    required this.onCancel,
    required this.onAccept,
    required this.onViewFull,
    this.workLabel,
    this.workBar,
  });

  final OrderDetailState state;
  final CartOrder order;
  final bool isService;

  /// Takes the place of "work done" once the work timer is finished.
  final String? workLabel;

  /// The timer's options, which take the place of the buttons.
  final Widget? workBar;
  final VoidCallback onShipOrDeliver;
  final VoidCallback onCancel;
  final VoidCallback onAccept;
  final VoidCallback onViewFull;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: SellerOrderAcceptance.changes,
      builder: (context, _, _) => _actions(context),
    );
  }

  Widget _actions(BuildContext context) {
    final pending = state.actionPending;
    final canShip = state.canShip;
    final canDeliver = state.canMarkDelivered;
    final canCancel = state.canCancel;
    final needsDecision =
        workLabel == null &&
        order.status == CartOrderStatus.placed &&
        !SellerOrderAcceptance.contains(order.id);
    final primaryLabel = needsDecision
        ? ProviderOrderStrings.accept
        : canShip
        ? ProviderOrderStrings.markShipped
        : canDeliver
        ? workLabel ??
              (isService
                  ? ProviderOrderStrings.markWorkDone
                  : ProviderOrderStrings.markDelivered)
        : null;
    final awaitingBuyer =
        !needsDecision &&
        order.status == CartOrderStatus.awaitingConfirmation &&
        !canShip &&
        !canDeliver &&
        !canCancel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (awaitingBuyer) ...[
          const Text(
            ProviderOrderStrings.awaitingBuyerConfirm,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.bodyText,
          ),
          const SizedBox(height: 12),
        ],
        TextButton(
          onPressed: pending ? null : onViewFull,
          child: const Text(
            ProviderOrderStrings.viewFullOrderDetails,
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
          ),
        ),
        const SizedBox(height: 8),
        workBar ??
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: needsDecision
                        ? ProviderOrderStrings.reject
                        : AppStrings.cancel,
                    variant: AppButtonVariant.outlined,
                    onPressed: !pending && canCancel ? onCancel : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: primaryLabel ?? (order.status?.label ?? ''),
                    isLoading: pending,
                    onPressed: pending || primaryLabel == null
                        ? null
                        : needsDecision
                        ? onAccept
                        : onShipOrDeliver,
                  ),
                ),
              ],
            ),
      ],
    );
  }
}
