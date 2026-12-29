import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_notice.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';

import '../../domain/work_billing.dart';
import '../cubit/work_timer_cubit.dart';
import '../utils/work_money.dart';
import 'work_bill_rows.dart';
import 'work_report.dart';

/// Shows what the job comes to and finishes it if the provider agrees. The end
/// is the moment the sheet opened; until then the timer goes on.
///
/// Returns whether the work is finished, also when it already was.
Future<bool> finishWork(BuildContext context, WorkTimerCubit cubit) async {
  if (cubit.state.bill != null) return true;
  final end = cubit.now();
  final bill = cubit.billAt(end);
  if (bill == null) return false;
  final agreed = await showAppBottomSheet<bool>(
    context,
    isScrollControlled: true,
    builder: (_) => _FinishSheet(bill: bill),
  );
  if (agreed != true || cubit.isClosed) return false;
  cubit.finish(end);
  return cubit.state.bill != null;
}

class _FinishSheet extends StatelessWidget {
  const _FinishSheet({required this.bill});

  final WorkBill bill;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final settlement = workSettlement(bill, forProvider: true);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .92,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppSheetHeader(title: WorkTimerStrings.finish),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  WorkSpan(bill: bill),
                  Container(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: AppTheme.fieldBorderRadius,
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: WorkBillRows(bill: bill),
                        ),
                        const SizedBox(height: 8),
                        _Total(rial: bill.total),
                      ],
                    ),
                  ),
                  if (settlement != null)
                    InvoiceNotice(icon: AppIcons.bankNote, message: settlement),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                spacing: 10,
                children: [
                  AppButton(
                    key: const ValueKey('work-finish-confirm'),
                    label: WorkTimerStrings.finishAndInvoice,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                  AppButton(
                    label: WorkTimerStrings.keepWorking,
                    variant: AppButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.rial});

  final int rial;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          Expanded(
            child: Text(
              WorkTimerStrings.finalAmount,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.labelBold.copyWith(color: colors.onPrimary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${workMoney(rial)} ${AppStrings.toman}',
                textDirection: TextDirection.rtl,
                style: AppTextStyles.pageTitleBold.copyWith(
                  color: colors.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
