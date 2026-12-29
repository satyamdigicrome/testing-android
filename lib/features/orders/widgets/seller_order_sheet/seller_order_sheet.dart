import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/cart/widgets/cart_loading/cart_loading.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/features/order_cancellation/screens/order_cancellation_screen.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_state.dart';
import 'package:hywork/features/orders/cubit/sales_cubit.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/orders/domain/seller_order_acceptance.dart';
import 'package:hywork/features/orders/presentation/open_seller_order.dart';
import 'package:hywork/features/orders/widgets/seller_order_sheet/seller_order_completed_dialog.dart';
import 'package:hywork/features/orders/widgets/seller_order_sheet/seller_order_sheet_actions.dart';
import 'package:hywork/features/orders/widgets/seller_order_sheet/seller_order_sheet_header.dart';
import 'package:hywork/features/orders/widgets/seller_order_sheet/seller_order_sheet_items.dart';
import 'package:hywork/features/orders/widgets/seller_order_sheet/seller_order_sheet_summary.dart';
import 'package:hywork/features/work_timer/presentation/cubit/work_timer_cubit.dart';
import 'package:hywork/features/work_timer/presentation/widgets/finish_work_sheet.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_timer_bar.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_timer_view.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

class SellerOrderSheet extends StatelessWidget {
  const SellerOrderSheet({
    super.key,
    required this.orderId,
    required this.hostContext,
    required this.isCurrentAccount,
  });

  final String orderId;

  final BuildContext hostContext;
  final bool Function() isCurrentAccount;

  void _upsertSales(OrderDetailCubit cubit) {
    final order = cubit.state.order;
    if (order != null &&
        cubit.state.detail?.role == BackendOrderRole.seller &&
        hostContext.mounted) {
      hostContext.read<SalesCubit>().upsertOrder(order);
    }
  }

  Future<void> _runAction(
    BuildContext context,
    Future<bool> Function() action,
    String successMessage,
  ) async {
    final cubit = context.read<OrderDetailCubit>();
    final saved = await action();
    if (!context.mounted) return;
    if (saved) {
      _upsertSales(cubit);
      AppToast.success(context, successMessage);
    } else {
      AppToast.warning(
        context,
        cubit.state.actionError ?? ProviderOrderStrings.unavailable,
      );
    }
  }

  /// Marks the work as done, with the timer's record if there is one. A timer
  /// that is still on is finished first.
  Future<void> _finishWork(BuildContext context) async {
    final orders = context.read<OrderDetailCubit>();
    final timer = context.read<WorkTimerCubit>();
    if (orders.state.actionPending) return;
    if (timer.state.timer != null) {
      if (!await finishWork(context, timer) || !context.mounted) return;
    }
    final record = timer.record;
    await _runAction(
      context,
      () => orders.markDelivered(note: record),
      record == null
          ? ProviderOrderStrings.updated
          : WorkTimerStrings.invoiceIssued,
    );
  }

  Future<void> _runShip(BuildContext context) async {
    final cubit = context.read<OrderDetailCubit>();
    final saved = await cubit.ship();
    if (!context.mounted) return;
    if (!saved) {
      AppToast.warning(
        context,
        cubit.state.actionError ?? ProviderOrderStrings.unavailable,
      );
      return;
    }
    _upsertSales(cubit);
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    if (hostContext.mounted) {
      await showSellerOrderCompletedDialog(hostContext);
    }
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
          final isService =
              detail?.postType == BackendCartListingType.service ||
              (order != null &&
                  order.items.isNotEmpty &&
                  order.items.every((item) => item.isService));

          void accept() {
            SellerOrderAcceptance.accept(orderId);
            AppToast.success(context, ProviderOrderStrings.accepted);
          }

          void cancel() => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<OrderDetailCubit>(),
                child: OrderCancellationScreen(orderId: orderId, backend: true),
              ),
            ),
          );

          return SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: state.loading && order == null
                          ? const Padding(
                              padding: EdgeInsets.all(24),
                              child: CartLoading(),
                            )
                          : state.forbidden || (state.error && order == null)
                          ? Padding(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    ProviderOrderStrings.unavailable,
                                    textAlign: TextAlign.right,
                                    textDirection: TextDirection.rtl,
                                  ),
                                  if (state.error) ...[
                                    const SizedBox(height: 12),
                                    TextButton(
                                      onPressed: () => context
                                          .read<OrderDetailCubit>()
                                          .retry(),
                                      child: const Text(
                                        CartStrings.retry,
                                        textDirection: TextDirection.ltr,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            )
                          : order == null
                          ? const SizedBox.shrink()
                          : ListView(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                              shrinkWrap: true,
                              children: [
                                SellerOrderSheetHeader(
                                  order: order,
                                  onClose: () =>
                                      Navigator.of(context).maybePop(),
                                ),
                                if (work.visible) ...[
                                  const SizedBox(height: 8),
                                  WorkTimerView(
                                    maxSize: 240,
                                    onStart: () {
                                      SellerOrderAcceptance.accept(orderId);
                                      context.read<WorkTimerCubit>().start();
                                    },
                                  ),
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
                    if (order != null && !state.forbidden)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: SellerOrderSheetActions(
                          state: state,
                          order: order,
                          isService: isService,
                          workLabel: work.bill != null && state.canMarkDelivered
                              ? WorkTimerStrings.issueInvoice
                              : null,
                          workBar: work.isOpen
                              ? WorkTimerBar(
                                  orderId: orderId,
                                  saving: state.actionPending,
                                  onAccept: accept,
                                  onFinish: () => _finishWork(context),
                                  onCancel: state.canCancel ? cancel : null,
                                )
                              : null,
                          onViewFull: () {
                            Navigator.of(context).pop();
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (hostContext.mounted) {
                                openSellerOrder(hostContext, orderId);
                              }
                            });
                          },
                          onAccept: accept,
                          onCancel: cancel,
                          onShipOrDeliver: () {
                            if (state.canShip) {
                              _runShip(context);
                              return;
                            }
                            if (state.canMarkDelivered) _finishWork(context);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
