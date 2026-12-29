import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/utils/order_access.dart';
import 'package:hywork/features/cart/cubit/cart_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';
import 'package:hywork/features/orders/cubit/order_history_cubit.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/payment/models/dispute_attachment.dart';
import 'package:hywork/features/payment/widgets/dispute/order_problem_form.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

class DisputeScreen extends StatelessWidget {
  const DisputeScreen({super.key, required this.orderId, this.backend = false});
  final String orderId;

  final bool backend;

  @override
  Widget build(BuildContext context) {
    if (backend) {
      final state = context.watch<OrderDetailCubit>().state;
      final allowed = state.order != null && !state.forbidden;
      return _scaffold(
        context,
        allowed: allowed,
        child: OrderProblemForm(
          heading: ReceiptStrings.problemHeading,
          hint: ReceiptStrings.describeProblem,
          requiredMessage: ReceiptStrings.descriptionRequired,
          lengthMessage: ReceiptStrings.disputeReasonLength,
          minLength: ApiOrdersRepository.disputeReasonMin,
          maxLength: ApiOrdersRepository.disputeReasonMax,
          failureMessage: null,
          actionLabel: ReceiptStrings.sendDispute,
          successMessage: ReceiptStrings.disputeOpened,
          localNotice: '',
          photoLimit: ApiOrdersRepository.disputePhotosMax,
          readOnly: !state.canDispute || state.actionPending,
          onSubmit: (text, attachments) =>
              _submitRemote(context, text, attachments),
        ),
      );
    }

    final cart = context.watch<CartCubit>();
    final order = cart.findOrder(orderId);
    final allowed =
        order != null && OrderAccess.isBuyer(order, cart.localUser.id);
    final dispute = allowed ? order.dispute : null;
    return _scaffold(
      context,
      allowed: allowed,
      child: allowed
          ? OrderProblemForm(
              heading: ReceiptStrings.problemHeading,
              hint: ReceiptStrings.describeProblem,
              requiredMessage: ReceiptStrings.descriptionRequired,
              actionLabel: ReceiptStrings.sendDispute,
              successMessage: ReceiptStrings.disputeSaved,
              localNotice: ReceiptStrings.disputeLocalNotice,
              initialText: dispute?.description,
              initialAttachments: dispute?.attachments ?? const [],
              readOnly: !OrderAccess.canDispute(order, cart.localUser.id),
              onSubmit: (text, attachments) =>
                  cart.submitOrderDispute(orderId, text, attachments),
            )
          : const SizedBox.shrink(),
    );
  }

  Future<bool> _submitRemote(
    BuildContext context,
    String text,
    List<DisputeAttachment> attachments,
  ) async {
    final cubit = context.read<OrderDetailCubit>();
    final history = context.read<OrderHistoryCubit?>();
    final photos = [
      for (final item in attachments)
        if (item.isImage) File(item.path),
    ];
    final saved = await cubit.openDispute(text.trim(), photos);
    if (saved) {
      final order = cubit.state.order;
      if (order != null) history?.upsertOrder(order);
    } else {
      if (!context.mounted) return false;
      AppToast.warning(
        context,
        cubit.state.actionError ?? ReceiptStrings.disputeFailed,
      );
    }
    return saved;
  }

  Widget _scaffold(
    BuildContext context, {
    required bool allowed,
    required Widget child,
  }) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Align(
          alignment: Alignment.centerRight,
          child: Text(
            ReceiptStrings.dispute,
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
                  ReceiptStrings.unavailable,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
              ),
            )
          : child,
    );
  }
}
