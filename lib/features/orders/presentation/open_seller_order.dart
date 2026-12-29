import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_state.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/provider_invoice/presentation/pages/provider_invoice_screen.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_timer_scope.dart';

Future<void> openSellerOrder(BuildContext context, String orderId) async {
  final session = context.read<SessionCubit>();
  final api = context.read<ApiOrdersRepository>();
  final initial = session.state;
  bool current() =>
      !session.isClosed &&
      session.state.status == SessionStatus.authenticated &&
      !session.state.isLoggingOut &&
      !session.state.logoutCleanupRequired &&
      session.state.userId != null &&
      session.state.userId == initial.userId &&
      session.state.accountRevision == initial.accountRevision;

  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => OrderDetailCubit(
          api,
          orderId: orderId,
          audience: OrderDetailAudience.seller,
          isCurrentAccount: current,
          accountUserId: () => current() ? session.state.userId : null,
        ),
        child: const WorkTimerScope(
          child: ProviderInvoiceScreen(backend: true),
        ),
      ),
    ),
  );
}
