import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/network/realtime/realtime_events.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/notifications/models/backend_notification.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';

import '../../data/work_timer_repository.dart';
import '../../domain/work_billing.dart';
import '../../domain/work_timer.dart';
import '../../domain/work_timer_message.dart';
import 'work_timer_state.dart';

/// The timer of the order on the screen. The provider runs it; the customer's
/// follows it live.
class WorkTimerCubit extends Cubit<WorkTimerState> {
  WorkTimerCubit(this._repository, this._orders)
    : super(const WorkTimerState()) {
    _repository.jobs.addListener(_followJob);
    _orderChanges = _orders.stream.listen((_) => _followOrder());
    _events = _repository.events.listen(_onEvent);
    _followOrder();
  }

  final WorkTimerRepository _repository;
  final OrderDetailCubit _orders;
  late final StreamSubscription<Object?> _orderChanges;
  late final StreamSubscription<RealtimeEvent> _events;

  /// The live connection brings each change at once. This is for when it is
  /// down.
  static const _pollEvery = Duration(seconds: 30);

  Timer? _poll, _orderRefresh;
  bool _searched = false;

  BackendOrderDetail? get _order => _orders.state.detail;

  /// The time to show: the server's, or when the timer stopped counting.
  DateTime now() {
    final now = _repository.now(), stopped = state.stoppedAt;
    return stopped != null && stopped.isBefore(now) ? stopped : now;
  }

  void start() {
    if (state.canControl && state.timer == null) _put(WorkTimer.start(now()));
  }

  void pause() => _change((timer) => timer.pause(now()));

  void resume() => _change((timer) => timer.resume(now()));

  /// What the job comes to if the work ended at [end].
  WorkBill? billAt(DateTime end) => state.billing == null || state.timer == null
      ? null
      : WorkBill(state.timer!.finish(end), state.billing!);

  void finish(DateTime end) => _change((timer) => timer.finish(end));

  /// The finished timer, for the order's "work done" step on the server.
  String? get record {
    final timer = state.timer, order = _order;
    if (order == null || timer == null || !timer.finished) return null;
    return WorkTimerMessage(
      orderNumber: order.orderNumber,
      timer: timer,
    ).toText(limit: WorkTimerMessage.noteLimit);
  }

  void _change(WorkTimer Function(WorkTimer timer) change) {
    final timer = state.timer;
    if (!state.canControl || timer == null) return;
    final next = change(timer);
    if (next != timer) _put(next);
  }

  void _put(WorkTimer timer, {bool sent = false}) {
    final order = _order;
    if (order == null) return;
    _repository.put(
      WorkJob(
        orderId: order.id,
        orderNumber: order.orderNumber,
        customerId: order.buyer.id,
        timer: timer,
        sent: sent,
      ),
    );
  }

  void _followOrder() {
    final order = _order;
    if (isClosed ||
        order == null ||
        order.postType != BackendCartListingType.service) {
      return;
    }
    final record = WorkTimerMessage.recordOf(order);
    final provider = order.role == BackendOrderRole.seller;
    final placed = order.status == BackendOrderStatus.placed;
    final billing = WorkBilling.of(order);
    final over =
        order.status == BackendOrderStatus.cancelled ||
        order.status == BackendOrderStatus.refunded;
    emit(
      WorkTimerState(
        billing: over && record == null ? null : billing,
        timer: record ?? state.timer,
        isProvider: provider,
        canControl: provider && order.actions.canMarkDelivered,
        awaitingStart: !provider && placed && billing.rate != null,
        loading: record == null && state.loading,
        reach: state.reach,
        stoppedAt: placed || record != null ? null : _leftAt(order),
      ),
    );
    if (record != null) {
      _poll?.cancel();
      if (provider) _repository.forget(order.id);
    } else if (!_searched && !over) {
      _searched = true;
      unawaited(provider ? _findJob(order) : _follow(order));
    }
  }

  static DateTime _leftAt(BackendOrderDetail order) {
    for (final entry in order.timeline) {
      if (entry.status != BackendOrderStatus.placed &&
          entry.status != BackendOrderStatus.pendingPayment) {
        return entry.at;
      }
    }
    return order.deliveredAt ?? order.placedAt;
  }

  /// The provider's own timer: on this phone, or in the chat if it was started
  /// on another one.
  Future<void> _findJob(BackendOrderDetail order) async {
    await _repository.ready;
    if (isClosed) return;
    if (!_repository.jobs.value.containsKey(order.id)) {
      final timer = await _fetch(order, mine: true);
      if (isClosed) return;
      if (timer != null && !_repository.jobs.value.containsKey(order.id)) {
        _put(timer, sent: true);
      }
    }
    _followJob();
    emit(state.loaded());
  }

  void _followJob() {
    final job = _repository.jobs.value[_order?.id];
    if (isClosed || job == null || !state.isProvider) return;
    if (WorkTimerMessage.recordOf(_order!) != null) return;
    emit(
      state.withTimer(
        job.timer,
        reach: job.unreachable
            ? WorkTimerReach.unreachable
            : job.sent
            ? WorkTimerReach.live
            : WorkTimerReach.waiting,
      ),
    );
  }

  Future<void> _follow(BackendOrderDetail order) async {
    _poll = Timer.periodic(_pollEvery, (_) => _refresh(order));
    await _refresh(order);
    if (!isClosed) emit(state.loaded());
  }

  Future<void> _refresh(BackendOrderDetail order) async {
    final timer = await _fetch(order, mine: false);
    if (timer != null) _take(timer);
  }

  Future<WorkTimer?> _fetch(
    BackendOrderDetail order, {
    required bool mine,
  }) async {
    try {
      return await _repository.fetch(
        peerId: mine ? order.buyer.id : order.seller.id,
        orderNumber: order.orderNumber,
        since: order.placedAt,
        mine: mine,
      );
    } catch (_) {
      // Tried again by the next poll or when the connection is back.
      return null;
    }
  }

  void _take(WorkTimer timer) {
    final current = state.timer;
    if (isClosed || (current != null && !timer.isAheadOf(current))) return;
    if (state.isProvider) {
      _put(timer, sent: true);
      return;
    }
    emit(state.withTimer(timer));
    if (timer.finished) {
      _poll?.cancel();
      // The provider's app marks the order as done right after this.
      _orderRefresh?.cancel();
      _orderRefresh = Timer(const Duration(seconds: 3), _refreshOrder);
    }
  }

  void _onEvent(RealtimeEvent event) {
    final order = _order;
    if (isClosed || order == null || state.billing == null) return;
    switch (event) {
      case RealtimeChatMessage(:final message)
          when !message.deleted && message.senderId == order.seller.id:
        final update = WorkTimerMessage.fromText(message.text ?? '');
        if (update != null && update.isFor(order.orderNumber)) {
          _take(update.timer);
        }
      case RealtimeRecovered():
        if (!state.isProvider && state.bill == null) unawaited(_refresh(order));
        _refreshOrder();
      case RealtimeNotificationNew(:final notification)
          when notification.target?.type == NotificationTargetType.order &&
              notification.target?.id == order.id:
        _refreshOrder();
      default:
        break;
    }
  }

  /// Loads the order again, so that its status and buttons follow the work.
  void _refreshOrder() {
    if (!_orders.isClosed) unawaited(_orders.sync());
  }

  @override
  Future<void> close() async {
    _poll?.cancel();
    _orderRefresh?.cancel();
    _repository.jobs.removeListener(_followJob);
    await _orderChanges.cancel();
    await _events.cancel();
    return super.close();
  }
}
