// dart format width=100
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/cart/data/api_cart_repository.dart';
import 'package:hywork/features/cart/data/backend_cart_mapper.dart';
import 'package:hywork/features/cart/data/cart_repository.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/cart/models/cart_snapshot.dart';
import 'package:hywork/features/cart/utils/order_access.dart';
import 'package:hywork/features/home/data/home_post_data.dart';
import 'package:hywork/features/order_cancellation/models/order_cancellation.dart';
import 'package:hywork/features/payment/models/dispute_attachment.dart';
import 'package:hywork/features/payment/models/order_dispute.dart';
import 'package:hywork/features/payment/models/payment_details.dart';
import 'package:hywork/features/payment/models/payment_method.dart';
import 'package:hywork/shared/models/post/post_seller.dart';

import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit(ApiCartRepository api, {required this.orders, this.localUser = localPostSeller})
    : cartApi = api,
      remote = true,
      super(CartState(currentUserId: localUser.id));

  /// Memory cart for the team checkout preview. It never calls the cart API.
  CartCubit.preview(CartRepository source, {this.localUser = localPostSeller})
    : cartApi = null,
      orders = source,
      remote = false,
      super(CartState(currentUserId: localUser.id));

  final PostSeller localUser;
  final ApiCartRepository? cartApi;
  final bool remote;

  /// Buyer and seller history until the orders API exists. Cart lines in this
  /// file are not shown and are never uploaded.
  final CartRepository orders;
  static const undoDuration = Duration(seconds: 15);

  /// Exact ids from the removed demo seed. Seller id alone is not used,
  /// so a different line is kept even if it once pointed at that seller.
  static const _retiredDemoItemIds = {
    'training-1',
    'custom-2',
    'training-3',
    'training-4',
    'custom-5',
  };
  final Map<String, Timer> _removalTimers = {};
  final Map<String, int> _desiredQuantity = {};
  final Map<String, Future<bool>> _adds = {};
  Future<void> _writes = Future.value();
  Future<void> _mutations = Future.value();
  bool _loaded = false;
  bool _readFailed = false;
  bool _committingReceipt = false;
  int _cartRevision = 0;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    if (!remote) {
      await _loadPreview();
      return;
    }
    final history = await _readOrders();
    if (isClosed) return;
    emit(state.copyWith(orders: history));
    await _reloadCart(initial: true);
  }

  Future<void> _loadPreview() async {
    try {
      final saved = await orders.load();
      if (isClosed) return;
      emit(
        state.copyWith(
          items: saved?.items ?? const [],
          orders: saved?.orders ?? const [],
          loading: false,
          storageError: false,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, storageError: true));
    }
  }

  Future<void> refresh() => _reloadCart(initial: false);

  Future<List<CartOrder>> _readOrders() async {
    try {
      final saved = await orders.load();
      final stored = saved?.items ?? const <CartItem>[];
      final kept = [
        for (final item in stored)
          if (!_isRetiredDemo(item)) item,
      ];
      if (saved != null && kept.length != stored.length) {
        await orders.save(CartSnapshot(items: kept, orders: saved.orders));
      }
      return saved?.orders ?? const [];
    } catch (_) {
      return state.orders;
    }
  }

  Future<void> retryStorage() async {
    if (_committingReceipt) return;
    _readFailed = false;
    await _reloadCart(initial: state.items.isEmpty);
  }

  Future<void> _persist() async {
    await _saveSnapshot(state.orders);
  }

  Future<bool> _saveSnapshot(List<CartOrder> nextOrders) {
    var saved = false;
    _writes = _writes.then((_) async {
      try {
        final savedFile = await orders.load();
        final stored = savedFile?.items ?? const <CartItem>[];
        final kept = [
          for (final item in stored)
            if (!_isRetiredDemo(item)) item,
        ];
        await orders.save(CartSnapshot(items: kept, orders: nextOrders));
        saved = true;
        if (!isClosed) emit(state.copyWith(storageError: false));
      } catch (_) {
        if (!isClosed) emit(state.copyWith(storageError: true));
      }
    });
    return _writes.then((_) => saved);
  }

  bool get _editable => !state.loading && !_readFailed && !_committingReceipt;

  Future<bool> _commitReceiptState(CartState next) async {
    if (!_editable) return false;
    _committingReceipt = true;
    try {
      final saved = await _saveSnapshot(next.orders);
      if (!saved || isClosed) return false;
      emit(next.copyWith(storageError: false, removals: state.removals));
      return true;
    } finally {
      _committingReceipt = false;
    }
  }

  /// Real checkout is not available yet. This never writes a paid receipt.
  Future<CartOrder?> completeDemoPayment(PaymentDetails details, PaymentMethod method) async {
    return null;
  }

  Future<bool> confirmPaidOrder(String id) async {
    final order = findOrder(id);
    if (!_editable || order == null || !OrderAccess.canComplete(order, localUser.id)) {
      return false;
    }
    return _commitReceiptState(
      state.copyWith(
        orders: [
          for (final saved in state.orders)
            if (saved.id == id) saved.withStatus(CartOrderStatus.completed) else saved,
        ],
      ),
    );
  }

  Future<bool> submitOrderDispute(
    String id,
    String description,
    List<DisputeAttachment> attachments,
  ) async {
    final order = findOrder(id);
    if (!_editable ||
        order == null ||
        !OrderAccess.canDispute(order, localUser.id) ||
        description.trim().isEmpty) {
      return false;
    }
    final dispute = OrderDispute(
      id: 'DSP-${DateTime.now().microsecondsSinceEpoch}',
      description: description.trim(),
      createdAt: DateTime.now(),
      attachments: attachments,
    );
    return _commitReceiptState(
      state.copyWith(
        orders: [
          for (final saved in state.orders)
            if (saved.id == id) saved.withDispute(dispute).markRead(asProvider: false) else saved,
        ],
      ),
    );
  }

  Future<bool> acceptProviderOrder(String id) async {
    final order = findOrder(id);
    if (order == null || !OrderAccess.canAccept(order, localUser.id)) return false;
    final status = order.isPaidReceipt ? CartOrderStatus.accepted : CartOrderStatus.pendingPay;
    return _saveOrder(order.withStatus(status).markRead(asProvider: true));
  }

  Future<bool> advanceProviderOrder(String id) async {
    final order = findOrder(id);
    if (order == null) return false;
    final next = OrderAccess.nextProviderStatus(order, localUser.id);
    if (next == null) return false;
    return _saveOrder(order.withStatus(next).markRead(asProvider: true));
  }

  Future<bool> cancelProviderOrder(
    String id,
    String reason,
    List<DisputeAttachment> attachments,
  ) async {
    final order = findOrder(id);
    if (order == null || !OrderAccess.canCancel(order, localUser.id) || reason.trim().isEmpty) {
      return false;
    }
    final cancellation = OrderCancellation(
      providerId: localUser.id,
      reason: reason.trim(),
      createdAt: DateTime.now(),
      attachments: attachments,
    );
    return _saveOrder(order.withCancellation(cancellation));
  }

  Future<bool> markOrderRead(String id, {required bool asProvider}) async {
    final order = findOrder(id);
    if (order == null ||
        !(asProvider
            ? OrderAccess.isProvider(order, localUser.id)
            : OrderAccess.isBuyer(order, localUser.id))) {
      return false;
    }
    final readAt = asProvider ? order.providerReadAt : order.customerReadAt;
    final eventAt = order.timeline[order.status] ?? order.createdAt;
    if (readAt != null && !readAt.isBefore(eventAt)) return true;
    return _saveOrder(order.markRead(asProvider: asProvider));
  }

  Future<bool> _saveOrder(CartOrder order) => _commitReceiptState(
    state.copyWith(
      orders: [
        for (final saved in state.orders)
          if (saved.id == order.id) order else saved,
      ],
    ),
  );

  Future<bool> toggleItem(CartItem item) async {
    if (!_editable) return false;
    if (!remote) {
      if (!state.items.any((entry) => entry.id == item.id)) return _localAdd(item);
      _localRemove(item.id);
      return true;
    }
    if (!state.items.any((entry) => entry.id == item.id)) return add(item);
    return remove(item.id);
  }

  Future<bool> add(CartItem item) {
    if (!remote) return Future.value(_localAdd(item));
    final units = _wholeUnits(item.quantity, stock: item.stockUnits);
    if (!_editable || units == null) return Future.value(false);
    if (item.lineTotalRial == null && !item.accepts(item.quantity)) return Future.value(false);
    final pending = _adds[item.id];
    if (pending != null) return pending;
    final future = _mutate(() async {
      final cart = await cartApi!.addItem(item.id, quantity: units);
      _applyCart(cart);
      return true;
    });
    _adds[item.id] = future;
    return future.whenComplete(() => _adds.remove(item.id));
  }

  Future<bool> updateQuantity(String id, int quantity) async {
    if (!remote) return _localQuantity(id, quantity);
    final current = _item(id);
    final units = current == null ? null : _wholeUnits(quantity, stock: current.stockUnits);
    if (!_editable || current == null || current.cartLineId == null || units == null) {
      return false;
    }
    if (current.lineTotalRial == null && !current.accepts(quantity)) return false;
    _desiredQuantity[id] = units;
    return _mutate(() async {
      while (true) {
        if (isClosed) return false;
        final next = _desiredQuantity.remove(id);
        final line = _item(id);
        if (next == null || line?.cartLineId == null) return next == null;
        final stock = line!.stockUnits;
        if (next < 1 || next > ApiCartRepository.maxQuantity || (stock != null && next > stock)) {
          if (!isClosed) emit(state.copyWith(storageError: true));
          return false;
        }
        try {
          final updated = await cartApi!.updateItemQuantity(line.cartLineId!, next);
          _applyCart(updated);
        } on CartApiException catch (error) {
          if (error.isNetwork) await _reconcile();
          if (_desiredQuantity.containsKey(id)) continue;
          if (!isClosed) emit(state.copyWith(storageError: true));
          return false;
        }
      }
    });
  }

  Future<bool> remove(String id) {
    if (!remote) {
      _localRemove(id);
      return Future.value(true);
    }
    final line = _item(id)?.cartLineId;
    if (!_editable || line == null) return Future.value(false);
    _desiredQuantity.remove(id);
    return _mutate(() async {
      final cart = await cartApi!.removeItem(line);
      _applyCart(cart);
      return true;
    });
  }

  /// Cart-list deletion offers undo; Home and Details bag toggles stay unchanged.
  Future<void> removeWithUndo(String id) async {
    if (remote) {
      final item = _item(id);
      if (!_editable || item == null) return;
      final removed = await remove(id);
      if (!removed || isClosed) return;
      final removal = CartRemoval(
        item: item,
        expiresAt: DateTime.now().add(undoDuration),
        itemOrder: [item.id],
      );
      _removalTimers.remove(id)?.cancel();
      _removalTimers[id] = Timer(undoDuration, () => _forgetRemoval(id));
      emit(state.copyWith(removals: [...state.removals, removal]));
      return;
    }
    if (!_editable) return;
    final index = state.items.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final originalItems = [...state.items];
    // Include earlier deletions so undoing several items preserves their order.
    for (final removal in state.removals.reversed) {
      _insertRestoredItem(originalItems, removal);
    }
    final removal = CartRemoval(
      item: state.items[index],
      expiresAt: DateTime.now().add(undoDuration),
      itemOrder: originalItems.map((item) => item.id).toList(),
    );
    _removalTimers.remove(id)?.cancel();
    _removalTimers[id] = Timer(undoDuration, () => _forgetRemoval(id));
    emit(
      state.copyWith(
        items: state.items.where((item) => item.id != id).toList(),
        removals: [...state.removals, removal],
      ),
    );
    _persist();
  }

  Future<bool> undoRemove(String id) async {
    if (remote) {
      final index = state.removals.indexWhere((removal) => removal.item.id == id);
      if (index < 0) return false;
      final removal = state.removals[index];
      if (state.items.any((item) => item.id == id)) {
        _forgetRemoval(id);
        return false;
      }
      if (_wholeUnits(removal.item.quantity, stock: removal.item.stockUnits) == null) {
        return false;
      }
      _removalTimers.remove(id)?.cancel();
      final restored = await add(removal.item);
      if (restored) {
        _forgetRemoval(id);
        return true;
      }
      if (!isClosed && state.removals.any((entry) => entry.item.id == id)) {
        _removalTimers[id] = Timer(undoDuration, () => _forgetRemoval(id));
      }
      return false;
    }
    if (!_editable) return false;
    final index = state.removals.indexWhere((removal) => removal.item.id == id);
    if (index < 0) return false;
    final removal = state.removals[index];
    if (!DateTime.now().isBefore(removal.expiresAt) || state.items.any((item) => item.id == id)) {
      _forgetRemoval(id);
      return false;
    }
    final items = [...state.items];
    _insertRestoredItem(items, removal);
    _removalTimers.remove(id)?.cancel();
    emit(
      state.copyWith(
        items: items,
        removals: state.removals.where((removal) => removal.item.id != id).toList(),
      ),
    );
    _persist();
    return true;
  }

  void _insertRestoredItem(List<CartItem> items, CartRemoval removal) {
    if (items.any((item) => item.id == removal.item.id)) return;
    final order = removal.itemOrder;
    final originalIndex = order.indexOf(removal.item.id);
    for (final id in order.skip(originalIndex + 1)) {
      final nextIndex = items.indexWhere((item) => item.id == id);
      if (nextIndex >= 0) {
        items.insert(nextIndex, removal.item);
        return;
      }
    }
    for (final id in order.take(originalIndex).toList().reversed) {
      final previousIndex = items.indexWhere((item) => item.id == id);
      if (previousIndex >= 0) {
        items.insert(previousIndex + 1, removal.item);
        return;
      }
    }
    items.add(removal.item);
  }

  void _forgetRemoval(String id) {
    _removalTimers.remove(id)?.cancel();
    if (isClosed) return;
    emit(state.copyWith(removals: state.removals.where((entry) => entry.item.id != id).toList()));
  }

  Future<void> clear() async {
    if (!_editable) return;
    _desiredQuantity.clear();
    for (final timer in _removalTimers.values) {
      timer.cancel();
    }
    _removalTimers.clear();
    if (!remote) {
      emit(state.copyWith(items: [], removals: [], charges: 0));
      _persist();
      return;
    }
    if (state.items.isEmpty) return;
    await _mutate(() async {
      final cart = await cartApi!.clearCart();
      _applyCart(cart);
      return true;
    });
  }

  void filterByStatus(CartOrderStatus? status) =>
      emit(state.copyWith(statusFilter: status, clearStatusFilter: status == null));

  void selectTab(CartTab tab) => emit(state.copyWith(tab: tab));
  void checkout({String? itemId}) {
    if (!_editable || state.items.isEmpty) return;
    final candidates = itemId == null ? state.visibleItems : state.items;
    final ids = candidates
        .where((item) => item.payable && (itemId == null || item.id == itemId))
        .map((item) => item.id)
        .toSet();
    if (ids.isEmpty) return;
    emit(state.copyWith(stage: CartStage.checkout, checkoutIds: ids, charges: 0));
  }

  void setMethod(PaymentMethod method) => emit(state.copyWith(method: method));
  void setCharges(int amount) {
    if (_editable && amount >= 0 && amount <= 99999999900) {
      emit(state.copyWith(charges: amount));
    }
  }

  void back() => emit(state.copyWith(stage: CartStage.cart));

  CartOrder? findOrder(String id) {
    for (final order in state.orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  List<CartOrder> requestProducts({required String address, required String phone}) {
    return const [];
  }

  void respondToProductRequest(String id, {required bool accept}) => _transitionOrder(
    id,
    CartOrderStatus.pendingApproval,
    accept ? CartOrderStatus.pendingPay : CartOrderStatus.unsuccessful,
  );

  void cancelProductOrder(String id) {
    final order = findOrder(id);
    if (order?.status == CartOrderStatus.pendingApproval ||
        order?.status == CartOrderStatus.pendingPay) {
      _transitionOrder(id, order!.status!, CartOrderStatus.canceled);
    }
  }

  // Called only by a verified payment result; demo completion never calls this.
  void confirmProductPayment(String id) =>
      _transitionOrder(id, CartOrderStatus.pendingPay, CartOrderStatus.accepted);
  void prepareProductOrder(String id) =>
      _transitionOrder(id, CartOrderStatus.accepted, CartOrderStatus.preparing);
  void shipProductOrder(String id) =>
      _transitionOrder(id, CartOrderStatus.preparing, CartOrderStatus.shipped);
  void receiveProductOrder(String id) =>
      _transitionOrder(id, CartOrderStatus.shipped, CartOrderStatus.completed);

  void _transitionOrder(String id, CartOrderStatus from, CartOrderStatus to) {
    if (!_editable) return;
    final order = findOrder(id);
    if (order == null || !order.isProductRequest || order.status != from) return;
    emit(
      state.copyWith(
        orders: [
          for (final saved in state.orders)
            if (saved.id == id) saved.withStatus(to) else saved,
        ],
      ),
    );
    _persist();
  }

  /// Whole backend units only. 100 hundredths is 1. Fractions are rejected.
  int? _wholeUnits(int hundredths, {int? stock}) {
    if (hundredths <= 0 || hundredths % 100 != 0) return null;
    final units = hundredths ~/ 100;
    if (units < 1 || units > ApiCartRepository.maxQuantity) return null;
    if (stock != null && units > stock) return null;
    return units;
  }

  bool _isRetiredDemo(CartItem item) => _retiredDemoItemIds.contains(item.id);

  CartItem? _item(String id) {
    for (final item in state.items) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> _reloadCart({required bool initial}) async {
    final api = cartApi;
    if (api == null) return;
    final revision = ++_cartRevision;
    try {
      final cart = await api.getCart();
      if (isClosed || revision != _cartRevision) return;
      _readFailed = false;
      _applyCart(cart);
    } on CartApiException {
      if (isClosed || revision != _cartRevision) return;
      _readFailed = initial && state.items.isEmpty;
      emit(state.copyWith(loading: false, storageError: true));
    } on FormatException {
      if (isClosed || revision != _cartRevision) return;
      _readFailed = initial && state.items.isEmpty;
      emit(state.copyWith(loading: false, storageError: true));
    }
  }

  Future<void> _reconcile() async {
    final api = cartApi;
    if (api == null || isClosed) return;
    try {
      final cart = await api.getCart();
      if (!isClosed) _applyCart(cart);
    } on CartApiException {
      if (!isClosed) emit(state.copyWith(storageError: true));
    }
  }

  /// Apply a server cart returned from order placement.
  ///
  /// Waits for in-flight cart mutations so a stale checkout snapshot cannot
  /// overwrite fresher line state.
  Future<void> applyServerCart(BackendCart cart) async {
    if (!remote || isClosed) return;
    await _mutations;
    if (!isClosed) _applyCart(cart);
  }

  void _applyCart(BackendCart cart) {
    if (isClosed) return;
    _cartRevision++;
    _readFailed = false;
    final items = cartItemsFromBackend(cart);
    final ids = items.map((item) => item.id).toSet();
    emit(
      state.copyWith(
        items: items,
        loading: false,
        storageError: false,
        serverPayableHundredths: tomanHundredthsFromRial(cart.itemsTotal),
        checkoutIds: state.checkoutIds.where(ids.contains).toSet(),
      ),
    );
  }

  Future<bool> _mutate(Future<bool> Function() action) {
    final result = _mutations.then((_) async {
      try {
        return await action();
      } on CartApiException catch (error) {
        if (error.isNetwork) await _reconcile();
        if (!isClosed) emit(state.copyWith(storageError: true));
        return false;
      } on FormatException {
        if (!isClosed) emit(state.copyWith(storageError: true));
        return false;
      }
    });
    _mutations = result.then((_) {});
    return result;
  }

  bool _localAdd(CartItem item) {
    if (!_editable) return false;
    final index = state.items.indexWhere((entry) => entry.id == item.id);
    final items = [...state.items];
    if (index < 0) {
      if (!item.accepts(item.quantity)) return false;
      items.insert(0, item);
    } else {
      final old = items[index];
      if (old.seller != null && item.seller != null && old.seller!.id != item.seller!.id) {
        return false;
      }
      if (!old.accepts(old.quantity + item.quantity)) return false;
      items[index] = old.withQuantity(old.quantity + item.quantity, seller: item.seller);
    }
    emit(state.copyWith(items: items));
    return true;
  }

  bool _localQuantity(String id, int quantity) {
    if (!_editable) return false;
    final index = state.items.indexWhere((item) => item.id == id);
    if (index < 0 || !state.items[index].accepts(quantity)) return false;
    final items = [...state.items];
    items[index] = items[index].withQuantity(quantity);
    emit(state.copyWith(items: items));
    return true;
  }

  void _localRemove(String id) {
    if (!_editable) return;
    emit(state.copyWith(items: state.items.where((item) => item.id != id).toList()));
  }

  @override
  Future<void> close() {
    for (final timer in _removalTimers.values) {
      timer.cancel();
    }
    _removalTimers.clear();
    return super.close();
  }
}
