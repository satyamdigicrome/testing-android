import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/cubit/chat_inbox_cubit.dart';
import 'package:hywork/features/chat/data/api_chats_repository.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/widgets/chat_avatar/chat_avatar.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

/// Offers the account's chats to send a message on to, any number of them.
Future<void> showChatForwardSheet(
  BuildContext context, {
  required ApiChatsRepository repository,
  required bool Function() isCurrentAccount,
  required Future<bool> Function(ChatConversation chat) onSend,
}) => showAppBottomSheet<void>(
  context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => BlocProvider(
    create: (_) =>
        ChatInboxCubit(repository, isCurrentAccount: isCurrentAccount),
    child: _ChatForwardSheet(onSend: onSend),
  ),
);

enum _SendState { sending, sent }

class _ChatForwardSheet extends StatefulWidget {
  const _ChatForwardSheet({required this.onSend});

  final Future<bool> Function(ChatConversation chat) onSend;

  @override
  State<_ChatForwardSheet> createState() => _ChatForwardSheetState();
}

class _ChatForwardSheetState extends State<_ChatForwardSheet> {
  final _states = <String, _SendState>{};

  Future<void> _send(ChatConversation chat) async {
    setState(() => _states[chat.id] = _SendState.sending);
    final sent = await widget.onSend(chat);
    if (!mounted) return;
    setState(() {
      if (sent) {
        _states[chat.id] = _SendState.sent;
      } else {
        _states.remove(chat.id);
      }
    });
    if (!sent) AppToast.error(context, ChatStrings.forwardFailed);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height;
    final inbox = context.read<ChatInboxCubit>();
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SizedBox(
        height: math.min(height * .65, math.max(220, height - keyboard - 120)),
        child: Column(
          children: [
            const Text(
              ChatStrings.forwardTo,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.sheetTitle,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TypingDirection(
                builder: (context, controller, direction) => TextField(
                  controller: controller,
                  textDirection: direction,
                  textAlign: TextAlign.right,
                  textInputAction: TextInputAction.search,
                  onChanged: inbox.search,
                  style: AppTextStyles.bodyText,
                  decoration: InputDecoration(
                    hintText: ChatStrings.searchChats,
                    hintStyle: AppTextStyles.bodyText.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: colors.surfaceContainerHighest,
                    suffixIcon: const Padding(
                      padding: EdgeInsets.all(12),
                      child: AppIcon(AppIcons.search, size: 20),
                    ),
                    border: border,
                    enabledBorder: border,
                    focusedBorder: border,
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<ChatInboxCubit, ChatInboxState>(
                builder: (context, state) => _chats(context, state, inbox),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chats(
    BuildContext context,
    ChatInboxState state,
    ChatInboxCubit inbox,
  ) {
    final chats = [
      for (final chat in state.conversations)
        if (chat.canSend && !chat.isBlocked) chat,
    ];
    if (chats.isEmpty) {
      return Center(
        child: state.loading
            ? const CircularProgressIndicator()
            : state.error != null
            ? TextButton(
                onPressed: inbox.retry,
                child: const Text(AppStrings.retry),
              )
            : Text(
                ChatStrings.noChatFound,
                style: AppTextStyles.label.copyWith(
                  color: Theme.of(context).hintColor,
                ),
                textDirection: TextDirection.rtl,
              ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 300) inbox.loadMore();
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: chats.length + (state.loadingMore ? 1 : 0),
        itemBuilder: (context, index) => index == chats.length
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              )
            : _ForwardRow(
                chat: chats[index],
                state: _states[chats[index].id],
                onSend: () => _send(chats[index]),
              ),
      ),
    );
  }
}

class _ForwardRow extends StatelessWidget {
  const _ForwardRow({
    required this.chat,
    required this.state,
    required this.onSend,
  });

  final ChatConversation chat;
  final _SendState? state;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final username = chat.username?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            height: 34,
            child: TextButton(
              onPressed: state == null ? onSend : null,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                backgroundColor: state == null
                    ? AppColors.chatOwnBubble
                    : colors.surfaceContainerHighest,
                foregroundColor: AppColors.white,
                disabledForegroundColor: colors.onSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: state == _SendState.sending
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      state == null ? ChatStrings.send : ChatStrings.forwarded,
                      style: AppTextStyles.labelEmphasis,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chat.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelEmphasis,
                ),
                if (username.isNotEmpty && username != chat.name)
                  Text(
                    username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.chatNote.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ChatAvatar(image: chat.avatarAsset, size: 46),
        ],
      ),
    );
  }
}
