import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/report_strings.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/posts/presentation/widgets/actions/post_owner_action_tile.dart';
import 'package:hywork/features/reports/data/api_reports_repository.dart';
import 'package:hywork/features/reports/presentation/helpers/open_report_sheet.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';

Future<void> showPostReportMenu(
  BuildContext context, {
  required String postId,
}) async {
  final selected = await showAppBottomSheet<bool>(
    context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: PostOwnerActionTile(
          label: ReportStrings.reportPost,
          icon: AppIcons.report,
          onTap: () => Navigator.of(sheetContext).pop(true),
        ),
      ),
    ),
  );
  if (!context.mounted || selected != true) return;
  await openReportSheet(
    context,
    title: ReportStrings.reportPost,
    targetType: ReportTargetType.post,
    targetId: postId,
  );
}
