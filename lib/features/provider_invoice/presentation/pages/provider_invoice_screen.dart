import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/cubit/cart_cubit.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/cart/utils/order_access.dart';
import 'package:hywork/features/cart/widgets/cart_loading/cart_loading.dart';
import 'package:hywork/features/chat/utils/open_order_conversation.dart';
import 'package:hywork/features/order_cancellation/screens/order_cancellation_screen.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_state.dart';
import 'package:hywork/features/orders/cubit/sales_cubit.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/payment/screens/dispute/dispute_thread_screen.dart';
import 'package:hywork/features/orders/domain/seller_order_acceptance.dart';
import 'package:hywork/features/orders/widgets/seller_order_sheet/seller_order_completed_dialog.dart';
import 'package:hywork/features/payment/utils/receipt_navigation.dart';
import 'package:hywork/features/payment/widgets/invoice/order_invoice_content.dart';
import 'package:hywork/features/provider_invoice/presentation/widgets/common/provider_invoice_actions.dart';
import 'package:hywork/features/work_timer/presentation/cubit/work_timer_cubit.dart';
import 'package:hywork/features/work_timer/presentation/cubit/work_timer_state.dart';
import 'package:hywork/features/work_timer/presentation/widgets/finish_work_sheet.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_timer_bar.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_timer_view.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/widgets/app_header_title/app_header_title.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/shared/widgets/round_option_bar/round_option_bar.dart';

class ProviderInvoiceScreen extends StatefulWidget {
  const ProviderInvoiceScreen({super.key, this.orderId, this.backend = false});

  final String? orderId;
  final bool backend;

  @override
  State<ProviderInvoiceScreen> createState() => _ProviderInvoiceScreenState();
}

class _ProviderInvoiceScreenState extends State<ProviderInvoiceScreen> {
  bool _saving = false;

  Future<void> _update(Future<bool> Function() action, String message) async {
    if (_saving) return;
    setState(() => _saving = true);
    final saved = await action();
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) {
      AppToast.success(context, message);
    } else {
      AppToast.warning(context, ReceiptStrings.saveFailed);
    }
  }

  Future<void> _backendAction(
    Future<bool> Function() action,
    String message, {
    bool showCompletedDialog = false,
  }) async {
    if (_saving) return;
    setState(() => _saving = true);
    final saved = await action();
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) {
      final detailState = context.read<OrderDetailCubit>().state;
      final order = detailState.order;
      if (order != null &&
          detailState.detail?.role == BackendOrderRole.seller) {
        context.read<SalesCubit>().upsertOrder(order);
      }
      if (showCompletedDialog) {
        await showSellerOrderCompletedDialog(context);
      } else {
        AppToast.success(context, message);
      }
    } else {
      final error = context.read<OrderDetailCubit>().state.actionError;
      AppToast.warning(context, error ?? ReceiptStrings.saveFailed);
    }
  }

  void _startWork() {
    final orders = context.read<OrderDetailCubit>();
    SellerOrderAcceptance.accept(orders.orderId);
    context.read<WorkTimerCubit>().start();
  }

  /// Marks the work as done, with the timer's record if there is one. A timer
  /// that is still on is finished first.
  Future<void> _finishWork() async {
    if (_saving) return;
    final orders = context.read<OrderDetailCubit>();
    final timer = context.read<WorkTimerCubit>();
    if (timer.state.timer != null) {
      if (!await finishWork(context, timer) || !mounted) return;
    }
    final record = timer.record;
    await _backendAction(
      () => orders.markDelivered(note: record),
      record == null
          ? ProviderOrderStrings.updated
          : WorkTimerStrings.invoiceIssued,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.backend) {
      return BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          final work = context.watch<WorkTimerCubit>().state;
          final order = state.order;
          final detail = state.detail;
          final allowed = order != null && !state.forbidden && !state.error;
          final contact = allowed
              ? orderChatContact(
                  order,
                  currentUserId: order.seller?.id ?? '',
                  asProvider: true,
                )
              : null;
          final isService =
              detail?.postType == BackendCartListingType.service ||
              (order?.items.isNotEmpty == true &&
                  order!.items.every((item) => item.isService));
          void accept() {
            SellerOrderAcceptance.accept(order!.id);
            AppToast.success(context, ProviderOrderStrings.accepted);
          }

          void cancel() => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<OrderDetailCubit>(),
                child: OrderCancellationScreen(
                  orderId: order!.id,
                  backend: true,
                ),
              ),
            ),
          );

          return _scaffold(
            context,
            order: order,
            allowed: allowed,
            loading: state.loading && order == null,
            error: state.error || state.forbidden,
            contact: contact,
            onRetry: () => context.read<OrderDetailCubit>().retry(),
            disputeId: allowed ? state.disputeId : null,
            work: work,
            actions: order == null || !allowed
                ? null
                : work.isOpen
                ? FloatingOptionBar(
                    child: WorkTimerBar(
                      orderId: order.id,
                      saving: _saving || state.actionPending,
                      onAccept: accept,
                      onFinish: _finishWork,
                      onCancel: state.canCancel ? cancel : null,
                    ),
                  )
                : ProviderInvoiceActions(
                    order: order,
                    userId: order.seller?.id ?? '',
                    saving: _saving || state.actionPending,
                    backendCanShip: state.canShip,
                    backendCanMarkDelivered: state.canMarkDelivered,
                    backendCanCancel: state.canCancel,
                    isService: isService,
                    workLabel: work.bill != null && state.canMarkDelivered
                        ? WorkTimerStrings.issueInvoice
                        : null,
                    onAccept: accept,
                    onAdvance: () {
                      final cubit = context.read<OrderDetailCubit>();
                      if (state.canShip) {
                        _backendAction(
                          () => cubit.ship(),
                          ProviderOrderStrings.updated,
                          showCompletedDialog: true,
                        );
                        return;
                      }
                      if (state.canMarkDelivered) _finishWork();
                    },
                    onCancel: cancel,
                  ),
          );
        },
      );
    }

    final orderId = widget.orderId;
    if (orderId == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            ProviderOrderStrings.unavailable,
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }
    final cart = context.watch<CartCubit>();
    final order = cart.findOrder(orderId);
    final allowed =
        order != null && OrderAccess.isProvider(order, cart.localUser.id);
    final contact = allowed
        ? orderChatContact(
            order,
            currentUserId: cart.localUser.id,
            asProvider: true,
          )
        : null;
    return _scaffold(
      context,
      order: order,
      allowed: allowed,
      loading: false,
      error: !allowed,
      contact: contact,
      onRetry: null,
      actions: order == null || !allowed
          ? null
          : ProviderInvoiceActions(
              order: order,
              userId: cart.localUser.id,
              saving: _saving,
              onAccept: () => _update(
                () => cart.acceptProviderOrder(order.id),
                ProviderOrderStrings.accepted,
              ),
              onAdvance: () => _update(
                () => cart.advanceProviderOrder(order.id),
                ProviderOrderStrings.updated,
              ),
              onCancel: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => OrderCancellationScreen(orderId: order.id),
                ),
              ),
            ),
    );
  }

  Widget _scaffold(
    BuildContext context, {
    required CartOrder? order,
    required bool allowed,
    required bool loading,
    required bool error,
    required PostSeller? contact,
    required VoidCallback? onRetry,
    required Widget? actions,
    String? disputeId,
    WorkTimerState? work,
  }) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: AppHeaderTitle.spacing,
          title: AppHeaderTitle(
            buttons: [
              if (contact != null)
                IconButton(
                  tooltip: ProviderOrderStrings.messageBuyer,
                  icon: const AppIcon(AppIcons.send, size: 24),
                  onPressed: _saving
                      ? null
                      : () => openOrderConversation(context, contact),
                ),
              if (disputeId != null)
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => DisputeThreadScreen(
                              api: context.read<ApiOrdersRepository>(),
                              disputeId: disputeId,
                            ),
                          ),
                        ),
                  child: const Text(
                    ReceiptStrings.viewDispute,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                  ),
                ),
              if (allowed &&
                  order != null &&
                  !widget.backend &&
                  OrderAccess.isBuyer(
                    order,
                    context.read<CartCubit>().localUser.id,
                  ))
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => openSavedInvoice(context, order.id),
                  child: const Text(
                    ProviderOrderStrings.buyerInvoice,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                  ),
                ),
            ],
            title: const Text(
              ReceiptStrings.invoice,
              style: AppTextStyles.screenTitle,
              textAlign: TextAlign.right,
              textDirection: TextDirection.ltr,
            ),
          ),
          centerTitle: false,
          actions: [
            IconButton(
              tooltip: AppStrings.back,
              onPressed: _saving
                  ? null
                  : () => Navigator.of(context).maybePop(),
              icon: const AppIcon(AppIcons.backRight, size: AppIcons.backSize),
            ),
          ],
        ),
        body: loading
            ? const CartLoading()
            : error
            ? onRetry == null
                  ? const Center(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          ProviderOrderStrings.unavailable,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          TextButton(
                            onPressed: onRetry,
                            child: const Text(
                              CartStrings.retry,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.right,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              CartStrings.orderDetailError,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              style: AppTextStyles.helper,
                            ),
                          ),
                        ],
                      ),
                    )
            : allowed && order != null
            ? OrderInvoiceContent(
                order: order,
                bill: work?.bill,
                forProvider: true,
                work: work != null && work.visible
                    ? WorkTimerView(onStart: _startWork)
                    : null,
              )
            : const Center(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    ProviderOrderStrings.unavailable,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
        extendBody: actions is FloatingOptionBar,
        bottomNavigationBar: actions,
      ),
    );
  }
}
