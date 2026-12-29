import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_state.dart';
import 'package:hywork/features/orders/cubit/order_history_cubit.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/orders/presentation/open_buyer_order.dart';
import 'package:hywork/features/orders/widgets/buyer_order_sheet/buyer_order_sheet_actions.dart';
import 'package:hywork/features/orders/widgets/seller_order_sheet/seller_order_sheet_header.dart';
import 'package:hywork/features/orders/widgets/seller_order_sheet/seller_order_sheet_items.dart';
import 'package:hywork/features/orders/widgets/seller_order_sheet/seller_order_sheet_summary.dart';
import 'package:hywork/features/work_timer/presentation/cubit/work_timer_cubit.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_bill_rows.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_timer_view.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

class BuyerOrderSheet extends StatelessWidget {
  const BuyerOrderSheet({
    super.key,
    required this.orderId,
    required this.hostContext,
    required this.isCurrentAccount,
  });

  final String orderId;
  final BuildContext hostContext;
  final bool Function() isCurrentAccount;

  Future<void> _confirm(BuildContext context) async {
    if (!hostContext.mounted) return;
    final theme = popupSheetTheme(hostContext);
    final bill = context.read<WorkTimerCubit>().state.bill;
    final agreed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Theme(
        data: theme,
        child: AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          title: const Text(
            ReceiptStrings.confirmReceipt,
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
          ),
          content: Text(
            workConfirmation(bill) ?? ReceiptStrings.confirmCompletionHelp,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                AppStrings.cancel,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                ReceiptStrings.confirm,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
    if (agreed != true || !context.mounted) return;

    final cubit = context.read<OrderDetailCubit>();
    final saved = await cubit.confirm();
    if (!context.mounted) return;
    if (!saved) {
      AppToast.warning(
        context,
        cubit.state.actionError ?? ProviderOrderStrings.unavailable,
      );
      return;
    }
    final order = cubit.state.order;
    final role = cubit.state.detail?.role;
    if (order != null &&
        role == BackendOrderRole.buyer &&
        hostContext.mounted) {
      hostContext.read<OrderHistoryCubit>().upsertOrder(order);
    }
    AppToast.success(context, ReceiptStrings.completed);
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;
    return BlocListener<SessionCubit, SessionState>(
      listenWhen: (previous, next) =>
          previous.accountRevision != next.accountRevision ||
          previous.status != next.status ||
          previous.userId != next.userId ||
          next.isLoggingOut ||
          next.logoutCleanupRequired,
      listener: (context, state) {
        if (!isCurrentAccount() && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      child: BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          final order = state.order;
          final detail = state.detail;
          final work = context.watch<WorkTimerCubit>().state;
          if (order == null || detail?.role != BackendOrderRole.buyer) {
            return const SizedBox.shrink();
          }
          final sellerName = order.seller?.name.trim();
          return SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                      shrinkWrap: true,
                      children: [
                        SellerOrderSheetHeader(
                          order: order,
                          partyName: sellerName,
                          onClose: () => Navigator.of(context).maybePop(),
                        ),
                        if (work.visible) ...const [
                          SizedBox(height: 8),
                          WorkTimerView(maxSize: 240),
                        ],
                        const SizedBox(height: 16),
                        SellerOrderSheetItems(order: order),
                        const SizedBox(height: 16),
                        SellerOrderSheetSummary(
                          order: order,
                          detail: detail,
                          bill: work.bill,
                        ),
                        if (order.address != null &&
                            order.address!.trim().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            order.address!,
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.ltr,
                            style: AppTextStyles.helper,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: BuyerOrderSheetActions(
                      state: state,
                      onViewFull: () {
                        Navigator.of(context).pop();
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (hostContext.mounted) {
                            openBuyerOrder(hostContext, orderId);
                          }
                        });
                      },
                      onConfirm: () => _confirm(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
