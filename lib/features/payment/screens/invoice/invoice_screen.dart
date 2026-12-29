import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/review_strings.dart';
import 'package:hywork/features/reviews/data/api_reviews_repository.dart';
import 'package:hywork/features/reviews/presentation/widgets/review_sheets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/utils/order_access.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/cart/cubit/cart_cubit.dart';
import 'package:hywork/features/cart/widgets/cart_loading/cart_loading.dart';
import 'package:hywork/features/chat/utils/open_order_conversation.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_state.dart';
import 'package:hywork/features/orders/cubit/order_history_cubit.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/payment/screens/dispute/dispute_screen.dart';
import 'package:hywork/features/payment/screens/dispute/dispute_thread_screen.dart';
import 'package:hywork/features/payment/widgets/invoice/order_invoice_content.dart';
import 'package:hywork/features/provider_invoice/presentation/helpers/open_provider_invoice.dart';
import 'package:hywork/features/work_timer/presentation/cubit/work_timer_cubit.dart';
import 'package:hywork/features/work_timer/presentation/cubit/work_timer_state.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_bill_rows.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_timer_view.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_header_title/app_header_title.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/shared/widgets/round_option_bar/round_option_bar.dart';

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen({super.key, required this.orderId, this.backend = false});
  final String orderId;

  final bool backend;

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  bool _saving = false;

  Future<void> _confirm() async {
    if (_saving) return;
    final bill = widget.backend
        ? context.read<WorkTimerCubit>().state.bill
        : null;
    final agreed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          ReceiptStrings.confirmCompletion,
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
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              AppStrings.cancel,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              ReceiptStrings.confirm,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
    if (!mounted || agreed != true) return;
    setState(() => _saving = true);
    final bool saved;
    if (widget.backend) {
      final cubit = context.read<OrderDetailCubit>();
      final history = context.read<OrderHistoryCubit>();
      saved = await cubit.confirm();
      if (saved && cubit.state.detail?.role == BackendOrderRole.buyer) {
        final order = cubit.state.order;
        if (order != null) history.upsertOrder(order);
      }
    } else {
      saved = await context.read<CartCubit>().confirmPaidOrder(widget.orderId);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) {
      AppToast.success(context, ReceiptStrings.completed);
      Navigator.of(context).pop();
    } else {
      final error = widget.backend
          ? context.read<OrderDetailCubit>().state.actionError
          : null;
      AppToast.warning(context, error ?? ReceiptStrings.saveFailed);
    }
  }

  /// Orders past the point of confirming or raising a problem.
  static bool _finished(CartOrder? order) => switch (order?.status) {
    CartOrderStatus.completed ||
    CartOrderStatus.canceled ||
    CartOrderStatus.refunded ||
    CartOrderStatus.returned ||
    CartOrderStatus.failed ||
    CartOrderStatus.unsuccessful => true,
    _ => false,
  };

  List<BackendOrderDetailItem> _reviewable(OrderDetailState state) {
    final detail = state.detail;
    if (detail == null || detail.role != BackendOrderRole.buyer)
      return const [];
    return [
      for (final item in detail.items)
        if (item.canReview && item.postId != null) item,
    ];
  }

  Future<void> _rate(List<BackendOrderDetailItem> items) async {
    final cubit = context.read<OrderDetailCubit>();
    final api = ApiReviewsRepository.from(context.read<ApiOrdersRepository>());
    final item = items.length == 1
        ? items.first
        : await showModalBottomSheet<BackendOrderDetailItem>(
            context: context,
            showDragHandle: true,
            builder: (sheetContext) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final item in items)
                    ListTile(
                      title: Text(
                        item.title,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.ltr,
                      ),
                      onTap: () => Navigator.of(sheetContext).pop(item),
                    ),
                ],
              ),
            ),
          );
    if (item == null || !mounted) return;
    final seller = cubit.state.detail?.seller;
    final saved = await showReviewEditorSheet(
      context,
      api: api,
      subject: seller?.name ?? seller?.username ?? item.title,
      subjectImage: seller?.avatarUrl ?? item.image,
      onSubmit: (rating, text, photos) => api.create(
        orderId: widget.orderId,
        postId: item.postId!,
        rating: rating,
        text: text,
        photos: photos,
      ),
    );
    if (saved != null) await cubit.refresh();
  }

  void _problem() {
    if (widget.backend) {
      final cubit = context.read<OrderDetailCubit>();
      final disputeId = cubit.state.disputeId;
      final api = context.read<ApiOrdersRepository>();
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => disputeId != null
              ? DisputeThreadScreen(api: api, disputeId: disputeId)
              : BlocProvider.value(
                  value: cubit,
                  child: DisputeScreen(orderId: widget.orderId, backend: true),
                ),
        ),
      );
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => DisputeScreen(orderId: widget.orderId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.backend) {
      return BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          final order = state.order;
          final contact = order == null
              ? null
              : orderChatContact(
                  order,
                  currentUserId: order.customerId ?? '',
                  asProvider: false,
                );
          return _scaffold(
            context,
            order: order,
            allowed: order != null && !state.forbidden && !state.error,
            loading: state.loading && order == null,
            error: state.error || state.forbidden,
            canConfirm: state.canConfirm,
            canManageSale: false,
            canDispute:
                !state.forbidden &&
                (state.disputeId != null || state.canDispute),
            onRate: _reviewable(state).isEmpty
                ? null
                : () => _rate(_reviewable(state)),
            contact: contact,
            onRetry: () => context.read<OrderDetailCubit>().retry(),
            actionPending: state.actionPending,
            hasDispute: state.disputeId != null,
            work: context.watch<WorkTimerCubit>().state,
          );
        },
      );
    }

    final cart = context.watch<CartCubit>();
    final order = cart.findOrder(widget.orderId);
    final allowed =
        order != null &&
        order.isPaidReceipt &&
        OrderAccess.isBuyer(order, cart.localUser.id);
    final canConfirm =
        allowed && OrderAccess.canComplete(order, cart.localUser.id);
    final canManageSale =
        allowed && OrderAccess.isProvider(order, cart.localUser.id);
    final canDispute =
        allowed &&
        (order.dispute != null ||
            OrderAccess.canDispute(order, cart.localUser.id));
    final contact = allowed
        ? orderChatContact(
            order,
            currentUserId: cart.localUser.id,
            asProvider: false,
          )
        : null;
    return _scaffold(
      context,
      order: order,
      allowed: allowed,
      loading: false,
      error: !allowed,
      canConfirm: canConfirm,
      canManageSale: canManageSale,
      canDispute: canDispute,
      contact: contact,
      onRetry: null,
      actionPending: false,
    );
  }

  Widget _scaffold(
    BuildContext context, {
    required CartOrder? order,
    required bool allowed,
    required bool loading,
    required bool error,
    required bool canConfirm,
    required bool canManageSale,
    required bool canDispute,
    required PostSeller? contact,
    required VoidCallback? onRetry,
    required bool actionPending,
    VoidCallback? onRate,
    bool hasDispute = false,
    WorkTimerState? work,
  }) {
    // The page has the round bar for as long as it has the round timer.
    final live = allowed && work != null && work.visible;
    final busy = _saving || actionPending;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: AppHeaderTitle.spacing,
          title: AppHeaderTitle(
            buttons: [
              if (canDispute)
                IconButton(
                  tooltip: ReceiptStrings.problem,
                  icon: const AppIcon(AppIcons.more, size: 20),
                  onPressed: _saving ? null : _problem,
                ),
              if (contact != null)
                IconButton(
                  tooltip: ProviderOrderStrings.messageProvider,
                  icon: const AppIcon(AppIcons.send, size: 24),
                  onPressed: _saving
                      ? null
                      : () => openOrderConversation(context, contact),
                ),
              if (canManageSale && order != null)
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => openProviderInvoice(context, order.id),
                  child: const Text(
                    ProviderOrderStrings.manageSale,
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
                          ReceiptStrings.unavailable,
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
                work: work != null && work.visible
                    ? const WorkTimerView()
                    : null,
                statusHint: widget.backend
                    ? null
                    : order.status == CartOrderStatus.paid &&
                          order.provider != null
                    ? ProviderOrderStrings.awaitingProvider
                    : !canConfirm &&
                          OrderAccess.canDispute(
                            order,
                            context.read<CartCubit>().localUser.id,
                          )
                    ? ProviderOrderStrings.awaitingFulfillment
                    : null,
              )
            : const Center(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    ReceiptStrings.unavailable,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
        extendBody: live,
        bottomNavigationBar: !allowed
            ? null
            : live
            ? FloatingOptionBar(
                child: RoundOptionBar(
                  options: [
                    if (canConfirm)
                      RoundOption(
                        key: const ValueKey('invoice-confirm'),
                        label: ReceiptStrings.confirm,
                        icon: AppIcons.check,
                        selected: true,
                        loading: busy,
                        onPressed: busy ? null : _confirm,
                      ),
                    RoundOption(
                      label: ProviderOrderStrings.messageProvider,
                      icon: AppIcons.chat,
                      onPressed: busy || contact == null
                          ? null
                          : () => openOrderConversation(context, contact),
                    ),
                    RoundOption(
                      key: const ValueKey('invoice-problem'),
                      label: hasDispute
                          ? ReceiptStrings.viewDispute
                          : ReceiptStrings.haveProblem,
                      icon: AppIcons.warning,
                      onPressed: busy || !canDispute ? null : _problem,
                    ),
                  ],
                ),
              )
            : widget.backend && !canConfirm && onRate != null
            ? SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: AppButton(
                    label: ReviewStrings.rateOrder,
                    onPressed: _saving ? null : onRate,
                  ),
                ),
              )
            : _finished(order)
            ? null
            : _InvoiceActions(
                canConfirm: canConfirm,
                canDispute: canDispute,
                hasDispute: order?.dispute != null || hasDispute,
                busy: _saving || actionPending,
                onConfirm: _confirm,
                onProblem: _problem,
              ),
      ),
    );
  }
}

/// The invoice's bottom bar: "I have a problem" and "Confirm". Confirm works
/// once the order can be completed; until then a short note says when.
class _InvoiceActions extends StatelessWidget {
  const _InvoiceActions({
    required this.canConfirm,
    required this.canDispute,
    required this.hasDispute,
    required this.busy,
    required this.onConfirm,
    required this.onProblem,
  });

  final bool canConfirm, canDispute, hasDispute, busy;
  final VoidCallback onConfirm, onProblem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.dividerColor, width: 0)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!canConfirm) ...[
                    Text(
                      ReceiptStrings.confirmLater,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.helper.copyWith(
                        color: theme.hintColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          key: const ValueKey('invoice-problem'),
                          label: hasDispute
                              ? ReceiptStrings.viewDispute
                              : ReceiptStrings.haveProblem,
                          variant: AppButtonVariant.outlined,
                          onPressed: !busy && canDispute ? onProblem : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: AppButton(
                          key: const ValueKey('invoice-confirm'),
                          label: ReceiptStrings.confirm,
                          isLoading: busy,
                          onPressed: canConfirm && !busy ? onConfirm : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
