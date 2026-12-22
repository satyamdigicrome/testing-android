import 'package:hywork/core/localization/strings/team_strings.dart';
import 'package:hywork/shared/widgets/calendar/app_calendar.dart';
import 'package:flutter/material.dart';

import 'package:hywork/features/create_post/models/post_options.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/create_post/widgets/schedule_post_dialog/schedule_post_dialog.dart';
import 'package:hywork/features/create_post/widgets/post_form_option_tile/post_form_option_tile.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class TeamTimeFrameField extends StatelessWidget {
  const TeamTimeFrameField({
    super.key,
    required this.timeFrame,
    required this.onChanged,
  });

  final PostSchedule? timeFrame;
  final ValueChanged<PostSchedule?> onChanged;

  Future<void> _selectTimeFrame(BuildContext context) async {
    final result = await showPostDialog<ScheduleSelection>(
      context,
      SchedulePostDialog(initial: timeFrame),
    );

    if (!context.mounted || result == null) return;

    onChanged(result.schedule);
  }

  @override
  Widget build(BuildContext context) {
    String? label;

    if (timeFrame != null) {
      final start = formatSolarDate(timeFrame!.startsAt);
      final end = formatSolarDate(timeFrame!.endsAt);

      label = '$start - $end';
    }

    return PostFormOptionTile(
      title: TeamStrings.projectTimeFrame,
      label: TeamStrings.projectTimeFrameHint,
      value: label,
      trailing: const AppIcon(AppIcons.calendar),
      onTap: () => _selectTimeFrame(context),
    );
  }
}
