import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/post_detail_strings.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';

import 'post_owner_action_tile.dart';

enum PostOwnerAction { edit, delete, resubmit }

Future<PostOwnerAction?> showPostOwnerActions(
  BuildContext context, {
  bool allowEdit = true,
  bool allowResubmit = false,
  VoidCallback? onAnalytics,
}) => showAppBottomSheet<PostOwnerAction>(
  context,
  showDragHandle: true,
  builder: (_) => PostOwnerActionsSheet(
    allowEdit: allowEdit,
    allowResubmit: allowResubmit,
    onAnalytics: onAnalytics,
  ),
);

class PostOwnerActionsSheet extends StatelessWidget {
  const PostOwnerActionsSheet({
    super.key,
    this.allowEdit = true,
    this.allowResubmit = false,
    this.onAnalytics,
  });
  final bool allowEdit, allowResubmit;

  /// Opens the post's statistics; the row is hidden without it.
  final VoidCallback? onAnalytics;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (allowEdit)
            PostOwnerActionTile(
              label: ProfilePostStrings.editPost,
              icon: AppIcons.edit,
              onTap: () => Navigator.of(context).pop(PostOwnerAction.edit),
            ),
          if (onAnalytics != null)
            PostOwnerActionTile(
              label: PostDetailStrings.viewAnalytics,
              icon: AppIcons.analytics,
              onTap: () {
                Navigator.of(context).pop();
                onAnalytics!();
              },
            ),
          PostOwnerActionTile(
            label: ProfilePostStrings.deletePost,
            icon: AppIcons.trash,
            destructive: true,
            onTap: () => Navigator.of(context).pop(PostOwnerAction.delete),
          ),
          if (allowResubmit)
            PostOwnerActionTile(
              label: 'ارسال دوباره',
              icon: AppIcons.send,
              onTap: () => Navigator.of(context).pop(PostOwnerAction.resubmit),
            ),
        ],
      ),
    ),
  );
}
