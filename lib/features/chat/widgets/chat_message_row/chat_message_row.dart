import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/models/chat_message.dart';
import 'package:hywork/features/chat/models/chat_thread.dart';
import 'package:hywork/features/chat/utils/chat_time_labels.dart';
import 'package:hywork/features/chat/widgets/chat_avatar/chat_avatar.dart';
import 'package:hywork/features/chat/widgets/chat_message_bubble/chat_message_bubble.dart';
import 'package:hywork/features/chat/widgets/chat_message_bubble/chat_photo.dart';
import 'package:hywork/features/chat/widgets/chat_message_row/chat_quoted_message.dart';
import 'package:hywork/features/chat/widgets/chat_message_row/chat_reaction_badge.dart';
import 'package:hywork/features/chat/widgets/chat_message_row/chat_swipe_to_reply.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// What can be done with a message in the list.
class ChatMessageHandlers {
  const ChatMessageHandlers({
    required this.onMenu,
    required this.onReply,
    required this.onLike,
    required this.onReactions,
    required this.onQuote,
    required this.onRetry,
    required this.onSelect,
    required this.onOpen,
    required this.onAvatar,
  });

  /// Receives where the message is on the screen.
  final void Function(ChatThreadEntry entry, Rect anchor) onMenu;
  final ValueChanged<ChatThreadEntry> onReply, onLike, onReactions, onQuote;
  final ValueChanged<String> onRetry, onSelect;

  /// A message is about to open another screen or app.
  final VoidCallback onOpen;
  final VoidCallback? onAvatar;
}

/// One message across the width of the chat.
class ChatMessageRow extends StatelessWidget {
  const ChatMessageRow({
    super.key,
    required this.entry,
    required this.conversation,
    required this.times,
    required this.handlers,
    required this.canReply,
    this.status,
    this.highlighted = false,
    this.selected = false,
    this.selectionMode = false,
  });

  static const timesWidth = 56.0;

  final ChatThreadEntry entry;
  final ChatConversation conversation;

  /// How far the list is dragged aside to show the times.
  final AnimationController times;
  final ChatMessageHandlers handlers;
  final bool canReply;

  /// Written under the newest message, such as that it was seen.
  final String? status;
  final bool highlighted, selected, selectionMode;

  @override
  Widget build(BuildContext context) {
    final message = entry.message;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (entry.showsTime)
          _TimeHeading(message.sentAt)
        else
          SizedBox(height: entry.startsGroup ? 10 : 2),
        if (entry.isSystem)
          _SystemMessage(entry.body)
        else
          Semantics(
            selected: selected,
            child: GestureDetector(
              behavior: selectionMode ? HitTestBehavior.opaque : null,
              onTap: selectionMode ? () => handlers.onSelect(message.id) : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                color: AppColors.chatOwnBubble.withValues(
                  alpha: highlighted || selected ? .24 : 0,
                ),
                child: AbsorbPointer(
                  absorbing: selectionMode,
                  child: _WithTime(
                    times: times,
                    time: message.sentAt,
                    child: selectionMode
                        ? _selectable(context)
                        : _message(context),
                  ),
                ),
              ),
            ),
          ),
        if (status != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: Text(
              status!,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.chatNote.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
      ],
    );
  }

  Widget _selectable(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(2, 0, 8, 6),
        child: AppIcon(selected ? AppIcons.success : AppIcons.radio, size: 22),
      ),
      Expanded(child: _message(context)),
    ],
  );

  Widget _message(BuildContext context) {
    final message = entry.message;
    final mine = message.isMine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (entry.reply != null)
          Padding(
            padding: EdgeInsets.only(
              left: mine ? 48 : _avatarSlot,
              right: mine ? 0 : 48,
            ),
            child: ChatQuotedMessage(
              entry: entry,
              peerName: conversation.name,
              onTap: () => handlers.onQuote(entry),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!mine) SizedBox(width: _avatarSlot, child: _avatar()),
            Expanded(
              child: Align(
                alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                child: ChatSwipeToReply(
                  isMine: mine,
                  onReply: canReply ? () => handlers.onReply(entry) : null,
                  onDragTimes: (delta) => times.value -= delta,
                  onReleaseTimes: () =>
                      times.animateBack(0, curve: Curves.easeOut),
                  child: _HoldableBubble(entry: entry, handlers: handlers),
                ),
              ),
            ),
            if (message.deliveryStatus == ChatDeliveryStatus.failed)
              IconButton(
                tooltip: ChatStrings.retrySend,
                onPressed: () => handlers.onRetry(message.id),
                constraints: const BoxConstraints.tightFor(
                  width: 36,
                  height: 36,
                ),
                padding: EdgeInsets.zero,
                icon: const AppIcon(
                  AppIcons.error,
                  size: 22,
                  color: AppColors.destructive,
                ),
              ),
          ],
        ),
      ],
    );
  }

  static const _avatarSlot = 36.0;

  Widget? _avatar() => entry.endsGroup
      ? Align(
          alignment: Alignment.bottomLeft,
          child: Semantics(
            button: handlers.onAvatar != null,
            label: conversation.name,
            child: GestureDetector(
              onTap: handlers.onAvatar,
              child: ChatAvatar(image: conversation.avatarAsset, size: 28),
            ),
          ),
        )
      : null;
}

/// Slides the message aside with the rest of the list to show its time.
class _WithTime extends StatelessWidget {
  const _WithTime({
    required this.times,
    required this.time,
    required this.child,
  });

  final Animation<double> times;
  final DateTime time;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: times,
    child: child,
    builder: (context, child) => Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.translate(offset: Offset(-times.value, 0), child: child),
        if (times.value > 0)
          Positioned(
            top: 0,
            bottom: 0,
            right: times.value - ChatMessageRow.timesWidth,
            width: ChatMessageRow.timesWidth,
            child: Center(
              child: Text(
                chatClock(time),
                style: AppTextStyles.chatNote.copyWith(
                  color: Theme.of(context).hintColor,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// The bubble with its gestures and reactions.
class _HoldableBubble extends StatelessWidget {
  const _HoldableBubble({required this.entry, required this.handlers});

  final ChatThreadEntry entry;
  final ChatMessageHandlers handlers;

  void _openMenu(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    handlers.onMenu(entry, box.localToGlobal(Offset.zero) & box.size);
  }

  void _openPhoto(BuildContext context, String photo) {
    handlers.onOpen();
    openChatPhoto(context, photo);
  }

  @override
  Widget build(BuildContext context) {
    final message = entry.message;
    final mine = message.isMine;
    final photo = chatPhotoSource(message);
    final failed = message.deliveryStatus == ChatDeliveryStatus.failed;
    final bubble = Builder(
      builder: (context) => GestureDetector(
        onLongPress: () => _openMenu(context),
        onDoubleTap: message.isOnServer ? () => handlers.onLike(entry) : null,
        onTap: failed
            ? () => handlers.onRetry(message.id)
            : photo == null
            ? null
            : () => _openPhoto(context, photo),
        child: ChatMessageBubble(entry: entry, onOpen: handlers.onOpen),
      ),
    );
    if (entry.reactions.isEmpty) return bubble;
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: ChatReactionBadge.overhang),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 64),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
              child: bubble,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: mine ? null : 10,
          right: mine ? 10 : null,
          child: ChatReactionBadge(
            reactions: entry.reactions,
            onTap: () => handlers.onReactions(entry),
          ),
        ),
      ],
    );
  }
}

class _TimeHeading extends StatelessWidget {
  const _TimeHeading(this.time);

  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final heading = chatTimeHeading(time);
    final style = AppTextStyles.chatNoteMedium.copyWith(
      color: Theme.of(context).hintColor,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Text(
        heading.text,
        textAlign: TextAlign.center,
        textDirection: heading.isDate ? TextDirection.ltr : TextDirection.rtl,
        style: heading.isDate ? style.merge(AppTextStyles.latinDigits) : style,
      ),
    );
  }
}

class _SystemMessage extends StatelessWidget {
  const _SystemMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    child: Text(
      text,
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: AppTextStyles.chatNote.copyWith(
        color: Theme.of(context).hintColor,
      ),
    ),
  );
}
