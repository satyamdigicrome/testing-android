import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_card.dart';

import '../cubit/work_timer_cubit.dart';
import '../cubit/work_timer_state.dart';
import '../utils/work_money.dart';
import 'work_timer_circle.dart';
import 'work_timer_digits.dart';
import 'work_timer_dot.dart';
import 'work_timer_ticker.dart';

/// The live timer of an order: the circle, and under it what the time costs.
/// The provider starts it here; the customer's follows along.
///
/// Belongs on the page while [WorkTimerState.visible].
class WorkTimerView extends StatelessWidget {
  const WorkTimerView({super.key, this.onStart, this.maxSize = 290});

  /// Only the provider's order needs this.
  final VoidCallback? onStart;
  final double maxSize;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WorkTimerCubit, WorkTimerState>(
        builder: (context, state) {
          final cubit = context.read<WorkTimerCubit>();
          final timer = state.timer;
          return WorkTimerTicker(
            timer: state.stoppedAt == null ? timer : null,
            now: cubit.now,
            builder: (context, now) {
              final worked = timer?.worked(now) ?? Duration.zero;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) => Center(
                      child: WorkTimerCircle(
                        state: state,
                        worked: worked,
                        size: math.min(constraints.maxWidth * .82, maxSize),
                        onTap: !state.canControl
                            ? null
                            : timer == null
                            ? (state.loading ? null : onStart)
                            : timer.paused
                            ? cubit.resume
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _Costs(state: state, worked: worked),
                  const SizedBox(height: 14),
                  _Note(state: state),
                ],
              );
            },
          );
        },
      );
}

/// The cost so far, and the time that is left or that went over.
class _Costs extends StatelessWidget {
  const _Costs({required this.state, required this.worked});

  final WorkTimerState state;
  final Duration worked;

  @override
  Widget build(BuildContext context) {
    final billing = state.billing!;
    final rate = billing.rate;
    final left = billing.ordered - worked;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        textDirection: TextDirection.rtl,
        spacing: 10,
        children: [
          Expanded(
            child: _Tile(
              label: rate == null
                  ? WorkTimerStrings.fixedPrice
                  : WorkTimerStrings.costSoFar,
              amount: workMoney(rate?.cost(worked) ?? billing.totalRial),
            ),
          ),
          if (rate != null)
            Expanded(
              child: left.isNegative
                  ? _Tile(
                      label: WorkTimerStrings.extraTime,
                      time: worked - billing.ordered,
                      dot: AppColors.workTimerExtra,
                    )
                  : _Tile(
                      label: WorkTimerStrings.remainingOf(
                        billing.units,
                        rate.unit,
                      ),
                      time: left,
                    ),
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, this.amount, this.time, this.dot});

  final String label;
  final String? amount;
  final Duration? time;

  /// Marks the label, in the colour of the ring's second lap.
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final muted = AppTextStyles.badgeLabel.copyWith(
      color: invoiceMutedColor(context),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 6,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            textDirection: TextDirection.rtl,
            spacing: 6,
            children: [
              if (dot case final dot?) WorkTimerDot(color: dot, pulsing: false),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: muted,
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              textDirection: TextDirection.rtl,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 5,
              children: [
                if (time case final time?)
                  WorkTimerDigits(time, style: AppTextStyles.pageTitleBold)
                else ...[
                  Text(
                    amount!,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.pageTitleBold,
                  ),
                  Text(
                    AppStrings.toman,
                    textDirection: TextDirection.rtl,
                    style: muted,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How to begin, and later whether the other phone shows the same timer.
class _Note extends StatelessWidget {
  const _Note({required this.state});

  final WorkTimerState state;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.helper.copyWith(
      color: invoiceMutedColor(context),
      height: 1.6,
    );
    if (state.timer == null) {
      return Text(
        state.isProvider
            ? WorkTimerStrings.providerHint
            : WorkTimerStrings.customerHint,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: style,
      );
    }
    if (state.stoppedAt != null) return const SizedBox.shrink();
    final (label, color) = !state.isProvider
        ? (WorkTimerStrings.live, AppColors.walletCredit)
        : switch (state.reach) {
            WorkTimerReach.live => (
              WorkTimerStrings.seenLive,
              AppColors.walletCredit,
            ),
            WorkTimerReach.waiting => (
              WorkTimerStrings.waitingToSend,
              AppColors.walletPending,
            ),
            WorkTimerReach.unreachable => (
              WorkTimerStrings.notReachable,
              AppColors.walletPending,
            ),
          };
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      textDirection: TextDirection.rtl,
      spacing: 7,
      children: [
        WorkTimerDot(color: color, pulsing: false),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: style,
          ),
        ),
      ],
    );
  }
}
