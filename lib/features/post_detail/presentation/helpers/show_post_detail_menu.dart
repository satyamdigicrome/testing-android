import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/post_detail_strings.dart';
import 'package:hywork/core/localization/strings/report_strings.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/posts/presentation/widgets/actions/post_owner_action_tile.dart';
import 'package:hywork/features/reports/data/api_reports_repository.dart';
import 'package:hywork/features/reports/presentation/helpers/open_report_sheet.dart';

/// The ⋮ menu of the single post page. Only the rows that apply are shown:
/// a message to the seller, the post's statistics and reporting the post.
Future<void> showPostDetailMenu(
  BuildContext context, {
  VoidCallback? onMessage,
  VoidCallback? onAnalytics,
  String? reportPostId,
}) async {
  void report() => openReportSheet(
    context,
    title: ReportStrings.reportPost,
    targetType: ReportTargetType.post,
    targetId: reportPostId!,
  );
  final selected = await showAppBottomSheet<VoidCallback>(
    context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onMessage != null)
              PostOwnerActionTile(
                label: PostDetailStrings.messageSeller,
                icon: AppIcons.chat,
                onTap: () => Navigator.of(sheetContext).pop(onMessage),
              ),
            if (onAnalytics != null)
              PostOwnerActionTile(
                label: PostDetailStrings.viewAnalytics,
                icon: AppIcons.analytics,
                onTap: () => Navigator.of(sheetContext).pop(onAnalytics),
              ),
            if (reportPostId != null)
              PostOwnerActionTile(
                label: ReportStrings.reportPost,
                icon: AppIcons.report,
                onTap: () => Navigator.of(sheetContext).pop(report),
              ),
          ],
        ),
      ),
    ),
  );
  if (context.mounted) selected?.call();
}
