import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/cubit/cart_cubit.dart';
import 'package:hywork/features/cart/utils/order_access.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';
import 'package:hywork/features/orders/cubit/order_history_cubit.dart';
import 'package:hywork/features/orders/cubit/sales_cubit.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/payment/models/dispute_attachment.dart';
import 'package:hywork/features/payment/widgets/dispute/order_problem_form.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class OrderCancellationScreen extends StatelessWidget {
  const OrderCancellationScreen({
    super.key,
    required this.orderId,
    this.backend = false,
  });
  final String orderId;
  final bool backend;

  @override
  Widget build(BuildContext context) {
    if (backend) {
      final detail = context.watch<OrderDetailCubit>().state;
      final order = detail.order;
      final canSubmit = order != null && !detail.forbidden && detail.canCancel;
      return _scaffold(
        context,
        allowed: order != null && !detail.forbidden,
        readOnly: !canSubmit || detail.actionPending,
        initialText: order?.cancellation?.reason,
        localNotice: '',
        photoLimit: 0,
        successMessage: ProviderOrderStrings.cancelledRemote,
        onSubmit: (text, _) async {
          final cubit = context.read<OrderDetailCubit>();
          final sales = context.read<SalesCubit>();
          final history = context.read<OrderHistoryCubit>();
          final saved = await cubit.cancel(text.trim());
          if (saved) {
            final updated = cubit.state.order;
            final role = cubit.state.detail?.role;
            if (updated != null && role == BackendOrderRole.seller) {
              sales.upsertOrder(updated);
            } else if (updated != null && role == BackendOrderRole.buyer) {
              history.upsertOrder(updated);
            }
          }
          return saved;
        },
      );
    }

    final cart = context.watch<CartCubit>();
    final order = cart.findOrder(orderId);
    final allowed =
        order != null && OrderAccess.isProvider(order, cart.localUser.id);
    final cancellation = allowed ? order.cancellation : null;
    return _scaffold(
      context,
      allowed: allowed,
      readOnly:
          order == null || !OrderAccess.canCancel(order, cart.localUser.id),
      initialText: cancellation?.reason,
      localNotice: ProviderOrderStrings.localNotice,
      successMessage: ProviderOrderStrings.cancelled,
      onSubmit: (text, attachments) =>
          cart.cancelProviderOrder(orderId, text, attachments),
    );
  }

  Widget _scaffold(
    BuildContext context, {
    required bool allowed,
    required bool readOnly,
    required String? initialText,
    required String localNotice,
    required String successMessage,
    required Future<bool> Function(String, List<DisputeAttachment>) onSubmit,
    int? photoLimit,
  }) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Align(
          alignment: Alignment.centerRight,
          child: const Text(
            ProviderOrderStrings.cancellation,
            style: AppTextStyles.pageTitle,
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
          ),
        ),
        centerTitle: false,
        titleSpacing: 4,
        actions: [
          IconButton(
            tooltip: AppStrings.back,
            icon: const AppIcon(AppIcons.backRight, size: AppIcons.backSize),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      body: !allowed
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  ProviderOrderStrings.unavailable,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
              ),
            )
          : OrderProblemForm(
              heading: ProviderOrderStrings.cancellationHeading,
              hint: ProviderOrderStrings.cancellationHint,
              requiredMessage: ProviderOrderStrings.reasonRequired,
              lengthMessage: ProviderOrderStrings.reasonLength,
              minLength: backend ? ApiOrdersRepository.cancelReasonMin : 1,
              maxLength: backend ? ApiOrdersRepository.cancelReasonMax : null,
              actionLabel: ProviderOrderStrings.cancelOrder,
              successMessage: successMessage,
              localNotice: localNotice,
              initialText: initialText,
              initialAttachments: const [],
              readOnly: readOnly,
              photoLimit: photoLimit,
              onSubmit: onSubmit,
            ),
    );
  }
}
