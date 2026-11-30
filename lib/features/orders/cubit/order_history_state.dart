import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';

class OrderHistoryState {
  const OrderHistoryState({
    this.orders = const [],
    this.tab = BackendOrderListTab.all,
    this.page = 0,
    this.total = 0,
    this.counts,
    this.loading = false,
    this.refreshing = false,
    this.loadingMore = false,
    this.hasMore = false,
    this.error = false,
    this.loadMoreError = false,
  });

  final List<CartOrder> orders;
  final BackendOrderListTab tab;
  final int page;
  final int total;
  final BackendOrderListCounts? counts;
  final bool loading;
  final bool refreshing;
  final bool loadingMore;
  final bool hasMore;
  final bool error;
  final bool loadMoreError;

  bool get isEmptySuccess => !loading && !error && orders.isEmpty;

  OrderHistoryState copyWith({
    List<CartOrder>? orders,
    BackendOrderListTab? tab,
    int? page,
    int? total,
    BackendOrderListCounts? counts,
    bool clearCounts = false,
    bool? loading,
    bool? refreshing,
    bool? loadingMore,
    bool? hasMore,
    bool? error,
    bool? loadMoreError,
  }) {
    return OrderHistoryState(
      orders: orders ?? this.orders,
      tab: tab ?? this.tab,
      page: page ?? this.page,
      total: total ?? this.total,
      counts: clearCounts ? null : (counts ?? this.counts),
      loading: loading ?? this.loading,
      refreshing: refreshing ?? this.refreshing,
      loadingMore: loadingMore ?? this.loadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: error ?? this.error,
      loadMoreError: loadMoreError ?? this.loadMoreError,
    );
  }
}
