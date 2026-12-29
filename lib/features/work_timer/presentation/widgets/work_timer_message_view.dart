import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import '../../domain/work_timer_message.dart';
import 'work_timer_digits.dart';

/// A timer's message in the chat: what happened, when, and the time worked.
class WorkTimerMessageView extends StatelessWidget {
  const WorkTimerMessageView({
    super.key,
    required this.message,
    required this.foreground,
  });

  final WorkTimerMessage message;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final timer = message.timer;
    final soft = foreground.withValues(alpha: .75);
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      spacing: 10,
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: foreground.withValues(alpha: .14),
            shape: BoxShape.circle,
          ),
          child: AppIcon(
            timer.finished
                ? AppIcons.check
                : timer.paused
                ? AppIcons.pauseFilled
                : AppIcons.play,
            size: 18,
            color: foreground,
          ),
        ),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 3,
            children: [
              Text(
                message.title,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.labelBold.copyWith(color: foreground),
              ),
              if (timer.spans.isNotEmpty)
                WorkTimerDigits(
                  timer.worked(timer.changedAt),
                  style: AppTextStyles.pageTitleBold.copyWith(
                    color: foreground,
                  ),
                ),
              Text(
                WorkTimerStrings.timeOfDay(timer.changedAt),
                textDirection: TextDirection.ltr,
                style: AppTextStyles.badgeLabel.copyWith(color: soft),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
