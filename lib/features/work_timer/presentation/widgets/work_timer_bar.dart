import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/features/orders/domain/seller_order_acceptance.dart';
import 'package:hywork/shared/widgets/round_option_bar/round_option_bar.dart';

import '../cubit/work_timer_cubit.dart';
import '../cubit/work_timer_state.dart';

/// The provider's options for a job, in a round bar like Instagram's: accept or
/// reject it, then pause, go on, finish or cancel. Only starting the timer is
/// left to the circle.
class WorkTimerBar extends StatelessWidget {
  const WorkTimerBar({
    super.key,
    required this.orderId,
    required this.saving,
    required this.onAccept,
    required this.onFinish,
    required this.onCancel,
  });

  final String orderId;
  final bool saving;
  final VoidCallback onAccept, onFinish;

  /// Null when the order can no longer be cancelled.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: SellerOrderAcceptance.changes,
    builder: (context, _, _) => BlocBuilder<WorkTimerCubit, WorkTimerState>(
      builder: (context, state) {
        final cubit = context.read<WorkTimerCubit>();
        final timer = state.timer;
        final isNew = timer == null && !SellerOrderAcceptance.contains(orderId);
        return RoundOptionBar(
          options: [
            if (isNew)
              RoundOption(
                key: const ValueKey('work-order-accept'),
                label: ProviderOrderStrings.accept,
                icon: AppIcons.check,
                selected: true,
                onPressed: saving ? null : onAccept,
              )
            else if (timer != null)
              timer.running
                  ? RoundOption(
                      key: const ValueKey('work-timer-pause'),
                      label: WorkTimerStrings.pause,
                      icon: AppIcons.pauseFilled,
                      selected: true,
                      onPressed: saving ? null : cubit.pause,
                    )
                  : RoundOption(
                      key: const ValueKey('work-timer-resume'),
                      label: WorkTimerStrings.resume,
                      icon: AppIcons.play,
                      selected: true,
                      onPressed: saving ? null : cubit.resume,
                    ),
            if (!isNew)
              RoundOption(
                key: const ValueKey('work-timer-finish'),
                label: timer == null
                    ? ProviderOrderStrings.markWorkDone
                    : WorkTimerStrings.finish,
                icon: timer == null ? AppIcons.success : AppIcons.stopFilled,
                iconColor: timer == null ? null : AppColors.destructive,
                loading: saving,
                onPressed: saving || state.loading ? null : onFinish,
              ),
            RoundOption(
              key: const ValueKey('work-order-cancel'),
              label: isNew
                  ? ProviderOrderStrings.reject
                  : ProviderOrderStrings.cancellation,
              icon: AppIcons.close,
              onPressed: saving ? null : onCancel,
            ),
          ],
        );
      },
    ),
  );
}
