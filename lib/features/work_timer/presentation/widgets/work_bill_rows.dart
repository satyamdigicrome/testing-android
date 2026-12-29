import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_card.dart';

import '../../domain/work_billing.dart';
import '../utils/work_money.dart';

String _toman(int rial) => '${workMoney(rial)} ${AppStrings.toman}';

/// How the bill's difference is called, with a sign on the left of the amount.
/// Null when the work took just as long as was ordered.
(String, String)? workDifference(WorkBill bill) {
  final difference = bill.difference;
  if (difference == 0) return null;
  final time = WorkTimerStrings.words(bill.differenceTime);
  return difference > 0
      ? (WorkTimerStrings.extra(time), '\u200E+${workMoney(difference)}')
      : (
          bill.billing.prepaid
              ? WorkTimerStrings.refund(time)
              : WorkTimerStrings.unused(time),
          '\u200E-${workMoney(-difference)}',
        );
}

/// What is left to do about the money, which the server cannot do yet.
String? workSettlement(WorkBill bill, {required bool forProvider}) {
  if (bill.billing.rate == null) return null;
  final difference = bill.difference;
  if (!bill.billing.prepaid) {
    final total = workMoney(bill.total);
    return forProvider
        ? WorkTimerStrings.collectCash(total)
        : WorkTimerStrings.payCash(total);
  }
  if (difference == 0) return null;
  final amount = workMoney(difference.abs());
  return difference > 0
      ? forProvider
            ? WorkTimerStrings.collectExtra(amount)
            : WorkTimerStrings.payExtra(amount)
      : forProvider
      ? WorkTimerStrings.giveBack(amount)
      : WorkTimerStrings.getBack(amount);
}

/// What the customer agrees to when they confirm that the work is done.
String? workConfirmation(WorkBill? bill) => bill == null
    ? null
    : WorkTimerStrings.confirmBill(
        WorkTimerStrings.words(bill.worked),
        workMoney(bill.total),
      );

/// The duration and the breaks of the work, and how they make its cost.
class WorkBillRows extends StatelessWidget {
  const WorkBillRows({super.key, required this.bill});

  final WorkBill bill;

  @override
  Widget build(BuildContext context) {
    final billing = bill.billing, timer = bill.timer;
    final rate = billing.rate;
    final difference = workDifference(bill);
    final rows = [
      (WorkTimerStrings.workTime, WorkTimerStrings.words(bill.worked)),
      if (timer.breaks > 0)
        (
          WorkTimerStrings.breaks,
          WorkTimerStrings.breakCount(
            timer.breaks,
            timer.onBreak(timer.changedAt),
          ),
        ),
      if (rate == null)
        (WorkTimerStrings.fixedPrice, _toman(billing.totalRial))
      else ...[
        (
          WorkTimerStrings.rate,
          WorkTimerStrings.perUnit(_toman(rate.rial), rate.unit),
        ),
        (WorkTimerStrings.workCost, _toman(bill.cost)),
        (
          billing.prepaid
              ? WorkTimerStrings.prepaid
              : WorkTimerStrings.orderedCost,
          '${_toman(billing.orderedRial)} (${WorkTimerStrings.amountOf(billing.units, rate.unit)})',
        ),
        if (difference != null)
          (difference.$1, '${difference.$2} ${AppStrings.toman}'),
      ],
    ];
    return Column(
      children: [
        for (final (label, value) in rows)
          InvoiceRow(
            label: label,
            value: value,
            textDirection: TextDirection.rtl,
          ),
      ],
    );
  }
}
