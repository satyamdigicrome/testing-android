import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';
import 'package:hywork/features/orders/cubit/order_detail_state.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/orders/widgets/order_notification_sheet/order_notification_sheet.dart';
import 'package:hywork/features/posts/domain/models/profile_category.dart';

String? _openOrderNotificationSheetId;

/// Opens the order sheet for whichever role `GET /orders/{id}` returns.
///
/// Seller notifications keep [SellerOrderSheet]. Buyer status notifications
/// open [BuyerOrderSheet]. The role is never taken from notification text.
Future<void> openOrderNotificationSheet(
  BuildContext context,
  String orderId,
) async {
  if (!ProfileCategory.isBackendId(orderId)) return;
  if (_openOrderNotificationSheetId == orderId) return;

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

  if (!current()) return;

  _openOrderNotificationSheetId = orderId;
  try {
    await showAppBottomSheet<void>(
      context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => BlocProvider(
        create: (_) => OrderDetailCubit(
          api,
          orderId: orderId,
          audience: OrderDetailAudience.participant,
          isCurrentAccount: current,
          accountUserId: () => current() ? session.state.userId : null,
        ),
        child: OrderNotificationSheet(
          orderId: orderId,
          hostContext: context,
          isCurrentAccount: current,
        ),
      ),
    );
  } finally {
    if (_openOrderNotificationSheetId == orderId) {
      _openOrderNotificationSheetId = null;
    }
  }
}
