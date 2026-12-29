import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

import '../../data/work_timer_repository.dart';
import 'work_timer_digits.dart';
import 'work_timer_dot.dart';
import 'work_timer_ticker.dart';

/// The time of a job this provider is working on, for its card in the list of
/// orders. Nothing for all other orders.
class WorkTimerBadge extends StatelessWidget {
  const WorkTimerBadge({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final repository = context.read<WorkTimerRepository>();
    return ValueListenableBuilder(
      valueListenable: repository.jobs,
      builder: (context, jobs, _) {
        final timer = jobs[orderId]?.timer;
        if (timer == null || timer.finished) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: DecoratedBox(
            decoration: const ShapeDecoration(
              color: AppColors.walletPanelTop,
              shape: StadiumBorder(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.rtl,
                spacing: 6,
                children: [
                  WorkTimerDot(
                    color: timer.running
                        ? AppColors.walletCredit
                        : AppColors.walletPending,
                    pulsing: timer.running,
                  ),
                  WorkTimerTicker(
                    timer: timer,
                    now: repository.now,
                    builder: (context, now) => WorkTimerDigits(
                      timer.worked(now),
                      style: AppTextStyles.badgeLabel.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
