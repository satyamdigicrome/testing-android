import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/features/cart/widgets/cart_loading/cart_loading.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_state.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/orders/widgets/buyer_order_sheet/buyer_order_sheet.dart';
import 'package:hywork/features/orders/widgets/seller_order_sheet/seller_order_sheet.dart';

/// Chooses the buyer or seller sheet from `GET /orders/{id}` role.
class OrderNotificationSheet extends StatelessWidget {
  const OrderNotificationSheet({
    super.key,
    required this.orderId,
    required this.hostContext,
    required this.isCurrentAccount,
  });

  final String orderId;
  final BuildContext hostContext;
  final bool Function() isCurrentAccount;

  @override
  Widget build(BuildContext context) {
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
          final role = state.detail?.role;
          if (state.order != null && role == BackendOrderRole.seller) {
            return SellerOrderSheet(
              orderId: orderId,
              hostContext: hostContext,
              isCurrentAccount: isCurrentAccount,
            );
          }
          if (state.order != null && role == BackendOrderRole.buyer) {
            return BuyerOrderSheet(
              orderId: orderId,
              hostContext: hostContext,
              isCurrentAccount: isCurrentAccount,
            );
          }
          return _OrderNotificationStatus(state: state);
        },
      ),
    );
  }
}

class _OrderNotificationStatus extends StatelessWidget {
  const _OrderNotificationStatus({required this.state});

  final OrderDetailState state;

  @override
  Widget build(BuildContext context) {
    final failed = state.forbidden || (state.error && state.order == null);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: state.loading && state.order == null
            ? const CartLoading()
            : failed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    ProviderOrderStrings.unavailable,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.ltr,
                  ),
                  if (state.error) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => context.read<OrderDetailCubit>().retry(),
                      child: const Text(
                        CartStrings.retry,
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                  ],
                ],
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
