import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';

enum OrderDetailAudience { buyer, seller, participant }

class OrderDetailState {
  const OrderDetailState({
    this.order,
    this.detail,
    this.loading = false,
    this.refreshing = false,
    this.error = false,
    this.forbidden = false,
    this.actionPending = false,
    this.actionError,
  });

  final CartOrder? order;
  final BackendOrderDetail? detail;
  final bool loading;
  final bool refreshing;
  final bool error;
  final bool forbidden;
  final bool actionPending;
  final String? actionError;

  BackendOrderActions? get actions => detail?.actions;

  bool get canShip => actions?.canShip == true;
  bool get canMarkDelivered => actions?.canMarkDelivered == true;
  bool get canConfirm => actions?.canConfirm == true;
  bool get canCancel => actions?.canCancel == true;

  /// Dispute already opened on this order, if any.
  String? get disputeId => detail?.dispute?.id;

  /// Buyer may open a dispute: the server flag when sent, otherwise while the
  /// order is shipped or awaiting confirmation and has no dispute yet.
  bool get canDispute {
    final current = detail;
    if (current == null ||
        current.role != BackendOrderRole.buyer ||
        current.dispute != null) {
      return false;
    }
    final flag = current.actions.canDispute;
    if (flag != null) return flag;
    return current.status == BackendOrderStatus.shipped ||
        current.status == BackendOrderStatus.awaitingConfirmation;
  }

  OrderDetailState copyWith({
    CartOrder? order,
    BackendOrderDetail? detail,
    bool clearOrder = false,
    bool? loading,
    bool? refreshing,
    bool? error,
    bool? forbidden,
    bool? actionPending,
    String? actionError,
    bool clearActionError = false,
  }) {
    return OrderDetailState(
      order: clearOrder ? null : (order ?? this.order),
      detail: clearOrder ? null : (detail ?? this.detail),
      loading: loading ?? this.loading,
      refreshing: refreshing ?? this.refreshing,
      error: error ?? this.error,
      forbidden: forbidden ?? this.forbidden,
      actionPending: actionPending ?? this.actionPending,
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }
}
