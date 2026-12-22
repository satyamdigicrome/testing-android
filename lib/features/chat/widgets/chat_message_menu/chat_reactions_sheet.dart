import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/models/chat_thread.dart';
import 'package:hywork/features/chat/widgets/chat_avatar/chat_avatar.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';

/// Lists who reacted. Completes with true when the account's own reaction is
/// to be taken back.
Future<bool> showChatReactionsSheet(
  BuildContext context, {
  required ChatReactions reactions,
  required ChatConversation conversation,
}) async {
  final removed = await showAppBottomSheet<bool>(
    context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              ChatStrings.reactions,
              style: AppTextStyles.sheetTitle,
            ),
          ),
          if (reactions.mine case final emoji?)
            _ReactionRow(
              name: AppStrings.you,
              note: ChatStrings.tapToRemove,
              emoji: emoji,
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
          if (reactions.theirs case final emoji?)
            _ReactionRow(
              name: conversation.name,
              avatar: conversation.avatarAsset,
              emoji: emoji,
            ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );
  return removed ?? false;
}

class _ReactionRow extends StatelessWidget {
  const _ReactionRow({
    required this.name,
    required this.emoji,
    this.avatar,
    this.note,
    this.onTap,
  });

  final String name, emoji;
  final String? avatar, note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: Text(emoji, style: AppTextStyles.reactionPicker),
    title: Text(
      name,
      textAlign: TextAlign.right,
      style: AppTextStyles.bodyText,
    ),
    subtitle: note == null
        ? null
        : Text(
            note!,
            textAlign: TextAlign.right,
            style: AppTextStyles.label.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
    trailing: ChatAvatar(image: avatar, size: 40),
  );
}
