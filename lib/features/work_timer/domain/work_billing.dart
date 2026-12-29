import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/shared/models/post/post_unit.dart';

import 'work_timer.dart';

/// What a service costs for each second, minute or hour.
class WorkRate {
  const WorkRate(this.unit, this.rial);

  final PostUnit unit;
  final int rial;

  int get _unitSeconds => switch (unit) {
    PostUnit.second => 1,
    PostUnit.minute => 60,
    _ => 3600,
  };

  /// The cost of [time], to the nearest toman.
  int cost(Duration time) {
    final units = _unitSeconds * 10;
    return (rial * time.inSeconds + units ~/ 2) ~/ units * 10;
  }

  /// The unit of a service that is sold by time, whichever way it is written.
  static PostUnit? timeUnit(String? unit) =>
      switch (unit?.trim().toLowerCase()) {
        'second' || 'seconds' || 'sec' || 'ثانیه' => PostUnit.second,
        'minute' || 'minutes' || 'min' || 'دقیقه' => PostUnit.minute,
        'hour' || 'hours' || 'hourly' || 'ساعت' || 'ساعتی' => PostUnit.hour,
        _ => null,
      };
}

/// How an order's price follows from the time spent on it.
class WorkBilling {
  const WorkBilling({
    required this.totalRial,
    this.rate,
    this.units = 0,
    this.prepaid = false,
  });

  /// Orders of services without a unit of time, or with several rates, keep
  /// their price: [rate] is null and the timer only measures the time.
  factory WorkBilling.of(BackendOrderDetail order) {
    WorkRate? rate;
    var units = 0, timed = 0;
    for (final item in order.items) {
      final unit = WorkRate.timeUnit(item.unit);
      if (unit == null) continue;
      timed++;
      if (rate == null || (rate.unit == unit && rate.rial == item.unitPrice)) {
        rate = WorkRate(unit, item.unitPrice);
        units += item.quantity;
        timed--;
      }
    }
    final rated =
        order.postType == BackendCartListingType.service &&
        timed == 0 &&
        (rate?.rial ?? 0) > 0;
    return WorkBilling(
      totalRial: order.finalAmount,
      rate: rated ? rate : null,
      units: rated ? units : 0,
      prepaid: order.paymentMethod == BackendOrderPaymentMethod.online,
    );
  }

  final WorkRate? rate;

  /// How many seconds, minutes or hours were ordered.
  final int units;

  /// The order's total, for the time that was ordered.
  final int totalRial;

  /// Whether the customer has already paid, and not on delivery.
  final bool prepaid;

  Duration get ordered => Duration(seconds: units * (rate?._unitSeconds ?? 0));

  int get orderedRial => units * (rate?.rial ?? 0);
}

/// The final cost of a job.
class WorkBill {
  WorkBill(this.timer, this.billing) : worked = timer.worked(timer.changedAt);

  final WorkTimer timer;
  final WorkBilling billing;
  final Duration worked;

  int get cost => billing.rate == null
      ? billing.totalRial
      : worked == billing.ordered
      ? billing.orderedRial
      : billing.rate!.cost(worked);

  /// What the customer owes on top of the order, or gets back if negative.
  int get difference => billing.rate == null ? 0 : cost - billing.orderedRial;

  /// How far the work went over the time that was ordered, or stayed under it.
  Duration get differenceTime =>
      billing.rate == null ? Duration.zero : (worked - billing.ordered).abs();

  int get total => billing.totalRial + difference;
}
