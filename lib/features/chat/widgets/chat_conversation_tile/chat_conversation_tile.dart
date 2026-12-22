import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/utils/chat_time_labels.dart';
import 'package:hywork/features/chat/widgets/chat_avatar/chat_avatar.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class ChatConversationTile extends StatelessWidget {
  const ChatConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
    this.onLongPress,
    this.typing = false,
    this.selected = false,
    this.selecting = false,
  });

  final ChatConversation conversation;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool typing;
  final bool selected;
  final bool selecting;

  String get _preview {
    if (conversation.isBlocked) return AppStrings.blocked;
    if (typing) return ChatStrings.typing;
    return conversation.unreadCount > 1
        ? ChatStrings.newMessages(conversation.unreadCount)
        : conversation.lastMessage;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hint = Theme.of(context).hintColor;
    final unread = conversation.unreadCount > 0;
    // A chat nobody has written in yet has no time.
    final hasTime = conversation.lastMessageAt.millisecondsSinceEpoch > 0;

    return Semantics(
      button: true,
      selected: selected,
      label:
          '${conversation.name}, ${AppStrings.unreadMessageCount(conversation.unreadCount)}',
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: ColoredBox(
          color: selected
              ? colors.primary.withValues(alpha: .12)
              : AppColors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: selecting
                      ? AppIcon(
                          selected ? AppIcons.success : AppIcons.radio,
                          size: 22,
                        )
                      : unread
                      ? const Align(
                          alignment: Alignment.centerLeft,
                          child: _UnreadDot(),
                        )
                      : null,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 3,
                    children: [
                      Text(
                        conversation.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: typingDirectionOf(conversation.name),
                        style: unread
                            ? AppTextStyles.bodyBold
                            : AppTextStyles.bodyText,
                      ),
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Flexible(
                            child: Text(
                              _preview.replaceAll('\n', ' '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.rtl,
                              style: unread
                                  ? AppTextStyles.labelBold
                                  : AppTextStyles.label.copyWith(color: hint),
                            ),
                          ),
                          if (hasTime)
                            Text(
                              '  ·  ${chatAge(conversation.lastMessageAt)}',
                              textDirection: TextDirection.rtl,
                              style: AppTextStyles.label.copyWith(color: hint),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ChatAvatar(image: conversation.avatarAsset, size: 56),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnreadDot extends StatelessWidget {
  const _UnreadDot();

  @override
  Widget build(BuildContext context) => Container(
    width: 9,
    height: 9,
    decoration: const BoxDecoration(
      color: AppColors.chatOwnBubble,
      shape: BoxShape.circle,
    ),
  );
}
