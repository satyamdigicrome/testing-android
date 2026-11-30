import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/network/realtime/realtime_events.dart';
import 'package:hywork/core/network/realtime/realtime_socket_client.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/notifications/models/backend_notification.dart';
import 'package:hywork/features/orders/cubit/order_history_state.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/orders/data/backend_order_mapper.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/orders/domain/order_notification_list.dart';

/// Buyer order history from `GET /orders`. Independent of CartCubit and Sales.
class OrderHistoryCubit extends Cubit<OrderHistoryState> {
  OrderHistoryCubit(
    this._api, {
    required this.isCurrentAccount,
    required this.buyerUserId,
    RealtimeSocketClient? realtime,
  }) : super(const OrderHistoryState(loading: true)) {
    _bindRealtime(realtime);
    final userId = buyerUserId();
    if (isCurrentAccount() && userId != null && userId.isNotEmpty) {
      unawaited(load());
    } else {
      emit(const OrderHistoryState());
    }
  }

  final ApiOrdersRepository _api;
  final bool Function() isCurrentAccount;
  final String? Function() buyerUserId;

  static const _limit = ApiOrdersRepository.defaultLimit;

  int _revision = 0;
  Future<void>? _loadMoreInFlight;
  Future<void>? _refreshInFlight;
  bool _refreshAgain = false;
  Future<void>? _notificationRefreshInFlight;
  bool _staleFromOrderNotification = false;
  StreamSubscription<RealtimeEvent>? _realtime;

  void _bindRealtime(RealtimeSocketClient? realtime) {
    if (realtime == null) return;
    _realtime = realtime.events.listen(_onRealtimeEvent);
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    if (isClosed || !isCurrentAccount()) return;
    switch (event) {
      case RealtimeNotificationNew(:final notification):
        if (notification.target?.type == NotificationTargetType.order &&
            orderNotificationRefreshesHistory(notification)) {
          _onOrderNotification();
        }
      case RealtimeRecovered():
        if (_staleFromOrderNotification ||
            state.orders.isNotEmpty ||
            state.isEmptySuccess) {
          unawaited(refresh());
        }
      default:
        break;
    }
  }

  void _onOrderNotification() {
    _staleFromOrderNotification = true;
    if (state.loading || state.refreshing) return;
    if (state.orders.isNotEmpty || state.isEmptySuccess) {
      unawaited(_refreshFromNotification());
    }
  }

  Future<void> _refreshFromNotification() async {
    final pending = _notificationRefreshInFlight;
    if (pending != null) return pending;
    final future = refresh();
    _notificationRefreshInFlight = future;
    try {
      await future;
      _staleFromOrderNotification = false;
    } finally {
      if (identical(_notificationRefreshInFlight, future)) {
        _notificationRefreshInFlight = null;
      }
    }
  }

  Future<void> load() => _fetch(reset: true, refreshing: false);

  /// Waits for a refresh that starts after this call, even if one is already running.
  Future<void> refresh() async {
    if (!isCurrentAccount()) return;
    if (_refreshInFlight != null) {
      _refreshAgain = true;
      await _refreshInFlight;
      if (isClosed || !_refreshAgain) return;
      _refreshAgain = false;
      await refresh();
      return;
    }
    final future = _fetch(reset: true, refreshing: true);
    _refreshInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_refreshInFlight, future)) _refreshInFlight = null;
    }
  }

  Future<void> retry() => load();

  Future<void> setTab(BackendOrderListTab tab) async {
    if (state.tab == tab && state.orders.isNotEmpty && !state.error) return;
    emit(
      state.copyWith(
        tab: tab,
        orders: const [],
        page: 0,
        total: 0,
        clearCounts: true,
        hasMore: false,
        error: false,
        loadMoreError: false,
        loading: true,
      ),
    );
    await _fetch(reset: true, refreshing: false);
  }

  Future<void> loadMore() async {
    if (!isCurrentAccount() ||
        state.loading ||
        state.refreshing ||
        state.loadingMore ||
        !state.hasMore ||
        state.error) {
      return;
    }
    final pending = _loadMoreInFlight;
    if (pending != null) return pending;
    final future = _fetch(reset: false, refreshing: false);
    _loadMoreInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_loadMoreInFlight, future)) _loadMoreInFlight = null;
    }
  }

  Future<void> ensureLoaded() async {
    if (!isCurrentAccount()) return;
    if (state.loading || state.refreshing) return;
    if (_staleFromOrderNotification) {
      await _refreshFromNotification();
      return;
    }
    if (state.orders.isNotEmpty || state.isEmptySuccess) return;
    await load();
  }

  /// Replace one purchase after a mutation while preserving list order.
  ///
  /// Sales are ignored: the buyer on the order must be this account.
  void upsertOrder(CartOrder order) {
    if (isClosed || !isCurrentAccount()) return;
    final userId = buyerUserId();
    final isBuyer =
        userId != null &&
        userId.isNotEmpty &&
        (order.customerId == userId || order.buyer?.id == userId);
    if (!isBuyer) return;
    final next = [...state.orders];
    final index = next.indexWhere((entry) => entry.id == order.id);
    if (index >= 0) {
      next[index] = order;
    } else {
      next.insert(0, order);
    }
    emit(state.copyWith(orders: next));
  }

  Future<void> _fetch({required bool reset, required bool refreshing}) async {
    if (!isCurrentAccount()) {
      if (!isClosed) emit(const OrderHistoryState());
      return;
    }
    final userId = buyerUserId();
    if (userId == null || userId.isEmpty) {
      if (!isClosed) {
        emit(const OrderHistoryState(error: true));
      }
      return;
    }

    final revision = ++_revision;
    final tab = state.tab;
    final nextPage = reset ? 1 : state.page + 1;

    if (!isClosed) {
      emit(
        state.copyWith(
          loading: reset && !refreshing && state.orders.isEmpty,
          refreshing: refreshing,
          loadingMore: !reset,
          error: reset ? false : state.error,
          loadMoreError: false,
        ),
      );
    }

    try {
      final page = await _api.getOrders(
        tab: tab,
        page: nextPage,
        limit: _limit,
      );
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      if (buyerUserId() != userId) return;

      final mapped = [
        for (final order in page.orders)
          cartOrderFromListItem(order, buyerUserId: userId),
      ];
      final merged = reset ? mapped : _dedupe([...state.orders, ...mapped]);
      final hasMore = merged.length < page.total && mapped.isNotEmpty;

      emit(
        state.copyWith(
          orders: merged,
          tab: tab,
          page: page.page,
          total: page.total,
          counts: page.counts,
          loading: false,
          refreshing: false,
          loadingMore: false,
          hasMore: hasMore,
          error: false,
          loadMoreError: false,
        ),
      );
      if (reset) _staleFromOrderNotification = false;
    } on OrdersApiException {
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      emit(
        state.copyWith(
          loading: false,
          refreshing: false,
          loadingMore: false,
          error: reset && state.orders.isEmpty,
          loadMoreError: !reset,
        ),
      );
    } on FormatException {
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      emit(
        state.copyWith(
          loading: false,
          refreshing: false,
          loadingMore: false,
          error: reset && state.orders.isEmpty,
          loadMoreError: !reset,
        ),
      );
    }
  }

  List<CartOrder> _dedupe(List<CartOrder> items) {
    final seen = <String>{};
    return [
      for (final item in items)
        if (seen.add(item.id)) item,
    ];
  }

  @override
  Future<void> close() async {
    await _realtime?.cancel();
    return super.close();
  }
}
