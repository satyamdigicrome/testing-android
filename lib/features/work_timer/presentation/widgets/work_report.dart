import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_card.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_notice.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import '../../domain/work_billing.dart';
import 'work_bill_rows.dart';
import 'work_timer_digits.dart';

/// The invoice's account of the work: when it started and ended, how long it
/// took, and how that made the final amount.
class WorkReport extends StatelessWidget {
  const WorkReport({super.key, required this.bill, required this.forProvider});

  final WorkBill bill;
  final bool forProvider;

  @override
  Widget build(BuildContext context) {
    final settlement = workSettlement(bill, forProvider: forProvider);
    return InvoiceSection(
      title: WorkTimerStrings.report,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          InvoiceCard(
            child: Column(
              children: [
                WorkSpan(bill: bill),
                const SizedBox(height: 16),
                const InvoiceDashedDivider(),
                const SizedBox(height: 9),
                WorkBillRows(bill: bill),
              ],
            ),
          ),
          if (settlement != null)
            InvoiceNotice(icon: AppIcons.bankNote, message: settlement),
        ],
      ),
    );
  }
}

/// The start on the right, the end on the left, and the exact time between.
class WorkSpan extends StatelessWidget {
  const WorkSpan({super.key, required this.bill});

  final WorkBill bill;

  @override
  Widget build(BuildContext context) {
    final muted = invoiceMutedColor(context);
    return Column(
      children: [
        const InvoiceIconTile(AppIcons.stopwatch),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: WorkTimerDigits(bill.worked, style: AppTextStyles.workTimer),
        ),
        const SizedBox(height: 14),
        Row(
          textDirection: TextDirection.rtl,
          children: [
            Expanded(
              flex: 3,
              child: _Moment(
                label: WorkTimerStrings.startTime,
                time: bill.timer.startedAt,
                alignment: Alignment.centerRight,
              ),
            ),
            Expanded(
              flex: 2,
              child: Row(
                textDirection: TextDirection.rtl,
                spacing: 6,
                children: [
                  const SizedBox(width: 2),
                  const Expanded(child: InvoiceDashedDivider()),
                  AppIcon(AppIcons.back, size: 16, color: muted),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: _Moment(
                label: WorkTimerStrings.endTime,
                time: bill.timer.changedAt,
                alignment: Alignment.centerLeft,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Moment extends StatelessWidget {
  const _Moment({
    required this.label,
    required this.time,
    required this.alignment,
  });

  final String label;
  final DateTime time;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final muted = AppTextStyles.badgeLabel.copyWith(
      color: invoiceMutedColor(context),
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Text(label, textDirection: TextDirection.rtl, style: muted),
          Text(
            WorkTimerStrings.timeOfDay(time),
            textDirection: TextDirection.ltr,
            style: AppTextStyles.pageTitleBold,
          ),
          Text(
            MaterialLocalizations.of(context).formatMediumDate(time.toLocal()),
            textDirection: TextDirection.ltr,
            style: muted.merge(AppTextStyles.latinDigits),
          ),
        ],
      ),
    );
  }
}
