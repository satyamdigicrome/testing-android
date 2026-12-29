import 'package:hywork/features/orders/domain/backend_order.dart';

/// Which transactions the history shows.
enum WalletFilter { all, received, paid, pending }

enum WalletTransactionState { done, pending, cancelled }

/// Money that comes in with a sale or goes out with a purchase. The server has
/// no list of payments, so each one is an order.
class WalletTransaction {
  const WalletTransaction({
    required this.orderId,
    required this.orderNumber,
    required this.incoming,
    required this.title,
    required this.partyName,
    required this.partyImage,
    required this.amount,
    required this.state,
    required this.status,
    required this.paymentMethod,
    required this.date,
  });

  factory WalletTransaction.fromOrder(
    BackendOrderListItem order, {
    required bool incoming,
  }) {
    final party = incoming ? order.buyer : order.seller;
    return WalletTransaction(
      orderId: order.id,
      orderNumber: order.orderNumber,
      incoming: incoming,
      title: order.items.firstOrNull?.title ?? order.orderNumber,
      partyName: party?.name ?? party?.username ?? '',
      partyImage: party?.avatarUrl ?? '',
      amount: order.finalAmount,
      state: switch (order.status) {
        BackendOrderStatus.completed => WalletTransactionState.done,
        BackendOrderStatus.cancelled ||
        BackendOrderStatus.refunded => WalletTransactionState.cancelled,
        _ => WalletTransactionState.pending,
      },
      status: order.status?.wire ?? order.unknownStatus ?? '',
      paymentMethod: order.paymentMethod,
      date: order.placedAt,
    );
  }

  final String orderId, orderNumber;

  /// A sale; otherwise a purchase.
  final bool incoming;
  final String title, partyName, partyImage;

  /// In rial, as the server sends it.
  final int amount;
  final WalletTransactionState state;

  /// The order's status as the server names it.
  final String status;
  final BackendOrderPaymentMethod? paymentMethod;
  final DateTime date;
}
