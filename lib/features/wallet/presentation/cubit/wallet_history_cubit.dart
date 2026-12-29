import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';

import '../../domain/wallet_transaction.dart';

class WalletHistoryState {
  const WalletHistoryState({
    this.filter = WalletFilter.all,
    this.items = const [],
    this.loading = false,
    this.loadingMore = false,
    this.hasMore = false,
    this.error = false,
    this.loadMoreError = false,
  });

  final WalletFilter filter;
  final List<WalletTransaction> items;

  /// The first page is on its way; [items] may still show the earlier ones.
  final bool loading;
  final bool loadingMore, hasMore, error, loadMoreError;
}

/// One of the two order lists that make up the history.
class _Source {
  _Source({required this.incoming});

  final bool incoming;
  final items = <WalletTransaction>[];
  int page = 0;
  bool hasMore = true;
}

/// Sales and purchases as one list, newest first, loaded page by page.
class WalletHistoryCubit extends Cubit<WalletHistoryState> {
  WalletHistoryCubit(
    this._orders, {
    WalletFilter filter = WalletFilter.all,
    this.pageSize = ApiOrdersRepository.defaultLimit,
  }) : super(WalletHistoryState(filter: filter)) {
    load();
  }

  final ApiOrdersRepository _orders;
  final int pageSize;
  List<_Source> _sources = const [];
  int _revision = 0;

  bool get _hasMore => _sources.any((source) => source.hasMore);

  Future<void> select(WalletFilter filter) async {
    if (filter == state.filter) return;
    _sources = const [];
    emit(WalletHistoryState(filter: filter, loading: true));
    await load();
  }

  Future<void> load() async {
    final revision = ++_revision;
    final filter = state.filter;
    final sources = [
      if (filter != WalletFilter.paid) _Source(incoming: true),
      if (filter != WalletFilter.received) _Source(incoming: false),
    ];
    emit(
      WalletHistoryState(
        filter: filter,
        items: state.items,
        hasMore: _hasMore,
        loading: true,
      ),
    );
    try {
      await Future.wait([for (final source in sources) _fetch(source, filter)]);
      if (isClosed || revision != _revision) return;
      _sources = sources;
      _show(filter);
    } catch (_) {
      if (isClosed || revision != _revision) return;
      emit(
        WalletHistoryState(
          filter: filter,
          items: state.items,
          hasMore: _hasMore,
          error: true,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final revision = _revision;
    final filter = state.filter;
    final shown = state.items.length;
    emit(
      WalletHistoryState(
        filter: filter,
        items: state.items,
        hasMore: true,
        loadingMore: true,
      ),
    );
    try {
      // A page may hold only older items than the other list still has to
      // send, so nothing new can be shown yet: go on with that other list.
      do {
        final next = _behind();
        if (next == null) break;
        await _fetch(next, filter);
        if (isClosed || revision != _revision) return;
      } while (_visible().length <= shown);
      _show(filter);
    } catch (_) {
      if (isClosed || revision != _revision) return;
      emit(
        WalletHistoryState(
          filter: filter,
          items: state.items,
          hasMore: true,
          loadMoreError: true,
        ),
      );
    }
  }

  Future<void> _fetch(_Source source, WalletFilter filter) async {
    final list = source.incoming ? _orders.getSales : _orders.getOrders;
    final result = await list(
      tab: filter == WalletFilter.pending
          ? BackendOrderListTab.active
          : BackendOrderListTab.all,
      page: source.page + 1,
      limit: pageSize,
    );
    source.page = result.page;
    source.hasMore =
        result.orders.isNotEmpty && result.page * result.limit < result.total;
    // An order placed since the last page pushes one already shown onto the
    // next.
    final known = {for (final item in source.items) item.orderId};
    source.items.addAll([
      for (final order in result.orders)
        if (known.add(order.id))
          WalletTransaction.fromOrder(order, incoming: source.incoming),
    ]);
  }

  /// The list with more to send that has come the least far back in time.
  _Source? _behind() {
    _Source? behind;
    for (final source in _sources) {
      if (!source.hasMore) continue;
      if (behind == null ||
          source.items.last.date.isAfter(behind.items.last.date)) {
        behind = source;
      }
    }
    return behind;
  }

  /// Everything loaded, except what is older than items still to come.
  List<WalletTransaction> _visible() {
    final limit = _behind()?.items.last.date;
    return [
      for (final source in _sources)
        for (final item in source.items)
          if (limit == null || !item.date.isBefore(limit)) item,
    ]..sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      // Without this, two orders of the same moment could trade places when
      // more load.
      return byDate != 0 ? byDate : b.orderId.compareTo(a.orderId);
    });
  }

  void _show(WalletFilter filter) => emit(
    WalletHistoryState(
      filter: filter,
      items: List.unmodifiable(_visible()),
      hasMore: _hasMore,
    ),
  );
}
