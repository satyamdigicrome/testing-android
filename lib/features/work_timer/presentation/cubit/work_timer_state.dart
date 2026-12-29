import '../../domain/work_billing.dart';
import '../../domain/work_timer.dart';

/// How much of the provider's timer the customer can see.
enum WorkTimerReach { live, waiting, unreachable }

class WorkTimerState {
  const WorkTimerState({
    this.billing,
    this.timer,
    this.isProvider = false,
    this.canControl = false,
    this.awaitingStart = false,
    this.loading = true,
    this.reach = WorkTimerReach.live,
    this.stoppedAt,
  });

  /// Null until the order has loaded, and for orders without a service.
  final WorkBilling? billing;

  /// Null until the work has started.
  final WorkTimer? timer;
  final bool isProvider;

  /// Whether this is the provider and the work can still be done.
  final bool canControl;

  /// Whether the customer can expect the work to start.
  final bool awaitingStart;

  /// Whether a timer that is already running may still be found.
  final bool loading;
  final WorkTimerReach reach;

  /// When the order left the provider's hands without a finished timer, for
  /// example because of a dispute. The timer does not go on after that.
  final DateTime? stoppedAt;

  /// Whether the live timer belongs on the page.
  bool get visible =>
      billing != null &&
      (timer == null ? canControl || awaitingStart : !timer!.finished);

  /// Whether the time goes on now.
  bool get counting => stoppedAt == null && (timer?.running ?? false);

  /// Whether the timer and its options are the provider's to use.
  bool get isOpen => canControl && visible;

  WorkBill? get bill => billing != null && (timer?.finished ?? false)
      ? WorkBill(timer!, billing!)
      : null;

  WorkTimerState withTimer(WorkTimer timer, {WorkTimerReach? reach}) =>
      _copy(timer: timer, loading: false, reach: reach);

  WorkTimerState loaded() => _copy(loading: false);

  WorkTimerState _copy({
    WorkTimer? timer,
    bool? loading,
    WorkTimerReach? reach,
  }) => WorkTimerState(
    billing: billing,
    timer: timer ?? this.timer,
    isProvider: isProvider,
    canControl: canControl,
    awaitingStart: awaitingStart,
    loading: loading ?? this.loading,
    reach: reach ?? this.reach,
    stoppedAt: stoppedAt,
  );
}
