import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/cart/utils/order_access.dart';
import 'package:hywork/features/orders/domain/seller_order_acceptance.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

class ProviderInvoiceActions extends StatelessWidget {
  const ProviderInvoiceActions({
    super.key,
    required this.order,
    required this.userId,
    required this.saving,
    required this.onCancel,
    required this.onAdvance,
    this.onAccept,
    this.backendCanShip,
    this.backendCanMarkDelivered,
    this.backendCanCancel,
    this.isService = false,
    this.workLabel,
  });
  final CartOrder order;
  final String userId;
  final bool saving;
  final VoidCallback? onAccept;
  final VoidCallback onCancel;
  final VoidCallback onAdvance;

  final bool? backendCanShip;
  final bool? backendCanMarkDelivered;
  final bool? backendCanCancel;
  final bool isService;

  /// Takes the place of "work done" once the work timer is finished.
  final String? workLabel;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: SellerOrderAcceptance.changes,
      builder: (context, _, _) => _actions(context),
    );
  }

  Widget _actions(BuildContext context) {
    final useBackend =
        backendCanShip != null ||
        backendCanMarkDelivered != null ||
        backendCanCancel != null;
    final canCancel = useBackend
        ? backendCanCancel == true
        : OrderAccess.canCancel(order, userId);
    final accept =
        !useBackend && onAccept != null && OrderAccess.canAccept(order, userId);
    final next = useBackend
        ? null
        : OrderAccess.nextProviderStatus(order, userId);
    final canShip = backendCanShip == true;
    final canDeliver = backendCanMarkDelivered == true;
    final needsDecision =
        useBackend &&
        workLabel == null &&
        order.status == CartOrderStatus.placed &&
        !SellerOrderAcceptance.contains(order.id);
    final backendAdvance = !needsDecision && (canShip || canDeliver);
    final label = needsDecision
        ? ProviderOrderStrings.accept
        : useBackend
        ? (canShip
              ? ProviderOrderStrings.markShipped
              : canDeliver
              ? workLabel ??
                    (isService
                        ? ProviderOrderStrings.markWorkDone
                        : ProviderOrderStrings.markDelivered)
              : order.status?.label ?? '')
        : accept
        ? ProviderOrderStrings.accept
        : switch (next) {
            CartOrderStatus.preparing => ProviderOrderStrings.startPreparing,
            CartOrderStatus.shipped => ProviderOrderStrings.markShipped,
            CartOrderStatus.scheduled => ProviderOrderStrings.schedule,
            CartOrderStatus.inProgress => ProviderOrderStrings.startService,
            _ => order.status?.label ?? '',
          };
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: needsDecision
                        ? ProviderOrderStrings.reject
                        : AppStrings.cancel,
                    variant: AppButtonVariant.outlined,
                    onPressed: !saving && canCancel ? onCancel : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: label,
                    isLoading: saving,
                    onPressed: saving
                        ? null
                        : needsDecision
                        ? onAccept
                        : useBackend
                        ? (backendAdvance ? onAdvance : null)
                        : accept
                        ? onAccept
                        : next != null
                        ? onAdvance
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
