import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/widgets/chat_avatar/chat_avatar.dart';
import 'package:hywork/shared/widgets/app_header_title/app_header_title.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

enum ConversationAction { select, clear, block, copy }

class ConversationHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const ConversationHeader({
    super.key,
    required this.conversation,
    this.subtitle,
    required this.selectionMode,
    required this.selectedCount,
    required this.blocked,
    required this.hasMessages,
    required this.busy,
    required this.onBack,
    required this.onDelete,
    required this.onSelectAll,
    required this.onAction,
    required this.onVoiceCall,
    required this.onVideoCall,
    this.canCopy = false,
    this.toolbarHeight = 70,
    this.titleContent,
    this.onViewProfile,
    this.bottom,
    this.allowBlocking = true,
  });
  final ChatConversation conversation;
  final String? subtitle;
  final Widget? titleContent;
  final VoidCallback? onViewProfile;
  final PreferredSizeWidget? bottom;
  final bool allowBlocking;
  final bool selectionMode, blocked, hasMessages, busy, canCopy;
  final int selectedCount;
  final double toolbarHeight;
  final VoidCallback onBack, onDelete, onSelectAll, onVoiceCall, onVideoCall;
  final ValueChanged<ConversationAction> onAction;
  @override
  Size get preferredSize => Size.fromHeight(
    toolbarHeight + (selectionMode ? 0 : bottom?.preferredSize.height ?? 0),
  );
  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: toolbarHeight,
      bottom: selectionMode ? null : bottom,
      centerTitle: false,
      titleSpacing: AppHeaderTitle.spacing,
      title: AppHeaderTitle(
        buttons: [
          PopupMenuButton<ConversationAction>(
            tooltip: AppStrings.chatOptions,
            onSelected: onAction,
            icon: const AppIcon(AppIcons.more, size: 23),
            itemBuilder: (context) => [
              if (canCopy)
                const PopupMenuItem(
                  value: ConversationAction.copy,
                  child: Text(
                    AppStrings.copyMessage,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.ltr,
                  ),
                ),
              if (!selectionMode)
                PopupMenuItem(
                  value: ConversationAction.select,
                  enabled: hasMessages && !busy,
                  child: const Text(
                    AppStrings.deleteMessages,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.ltr,
                  ),
                ),
              PopupMenuItem(
                value: ConversationAction.clear,
                enabled: hasMessages && !busy,
                child: const Text(
                  AppStrings.clearConversation,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.ltr,
                ),
              ),
              if (allowBlocking)
                PopupMenuItem(
                  value: ConversationAction.block,
                  child: Text(
                    blocked ? AppStrings.unblockPerson : AppStrings.blockPerson,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.ltr,
                  ),
                ),
            ],
          ),
          if (selectionMode) ...[
            IconButton(
              tooltip: AppStrings.deleteSelectedMessages,
              onPressed: selectedCount > 0 ? onDelete : null,
              icon: const AppIcon(AppIcons.trash),
            ),
            IconButton(
              tooltip: AppStrings.selectAllMessages,
              onPressed: onSelectAll,
              icon: const AppIcon(AppIcons.selectAll),
            ),
          ] else ...[
            IconButton(
              tooltip: AppStrings.videoCall,
              onPressed: blocked || busy ? null : onVideoCall,
              icon: const AppIcon(AppIcons.video, size: 25),
            ),
            IconButton(
              tooltip: AppStrings.audioCall,
              onPressed: blocked || busy ? null : onVoiceCall,
              icon: const AppIcon(AppIcons.phone, size: 23),
            ),
          ],
        ],
        title: selectionMode
            ? Text(
                AppStrings.selectedMessages(selectedCount),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.comfortableBody,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              )
            : titleContent ?? _peer(context),
      ),
      actions: [
        IconButton(
          tooltip: selectionMode ? AppStrings.cancel : AppStrings.back,
          onPressed: onBack,
          icon: AppIcon(
            selectionMode ? AppIcons.close : AppIcons.backRight,
            size: AppIcons.backSize,
          ),
        ),
      ],
    );
  }

  /// The other person's name and photo, which open their profile.
  Widget _peer(BuildContext context) {
    final hasSubtitle = subtitle?.isNotEmpty == true;
    return InkWell(
      onTap: onViewProfile,
      borderRadius: BorderRadius.circular(20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  conversation.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyBold,
                  textAlign: TextAlign.right,
                  textDirection: typingDirectionOf(conversation.name),
                ),
                if (hasSubtitle)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.chatNote.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                    textAlign: TextAlign.right,
                    textDirection: typingDirectionOf(subtitle!),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ChatAvatar(image: conversation.avatarAsset, size: 38),
        ],
      ),
    );
  }
}
