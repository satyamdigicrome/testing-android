import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/features/chat/cubit/conversation_cubit.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/models/chat_message.dart';
import 'package:hywork/features/chat/models/chat_thread.dart';
import 'package:hywork/features/chat/widgets/chat_message_row/chat_message_row.dart';
import 'package:hywork/features/chat/widgets/chat_typing_bubble/chat_typing_bubble.dart';
import 'package:hywork/features/chat/widgets/conversation_intro/conversation_intro.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

/// The messages, newest at the bottom.
class ConversationMessages extends StatefulWidget {
  const ConversationMessages({
    super.key,
    required this.peer,
    required this.conversation,
    required this.scrollController,
    required this.onMenu,
    required this.onReply,
    required this.onLike,
    required this.onReactions,
    required this.onRetry,
    required this.onSelect,
    required this.onOpen,
    required this.onScrollToNewest,
    this.onViewProfile,
  });

  final ChatConversation peer;
  final ConversationState conversation;
  final ScrollController scrollController;
  final void Function(ChatThreadEntry entry, Rect anchor) onMenu;
  final ValueChanged<ChatThreadEntry> onReply, onLike, onReactions;
  final ValueChanged<String> onRetry, onSelect;
  final VoidCallback onOpen, onScrollToNewest;
  final VoidCallback? onViewProfile;

  @override
  State<ConversationMessages> createState() => _ConversationMessagesState();
}

class _ConversationMessagesState extends State<ConversationMessages>
    with SingleTickerProviderStateMixin {
  late final _times = AnimationController(
    vsync: this,
    upperBound: ChatMessageRow.timesWidth,
    duration: const Duration(milliseconds: 200),
  );
  final _rowKeys = <String, GlobalKey>{};
  String? _highlighted;
  Timer? _highlightTimer;

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _times.dispose();
    super.dispose();
  }

  /// Scrolls up to the message a reply quotes. Rows far off the screen are
  /// not built, so it goes a screen at a time until the message appears.
  Future<void> _showQuoted(ChatThreadEntry entry) async {
    final id = entry.replyTarget?.id;
    if (id == null) {
      AppToast.warning(context, ChatStrings.quotedNotLoaded);
      return;
    }
    final scroll = widget.scrollController;
    while (mounted && scroll.hasClients) {
      final row = _rowKeys[id]?.currentContext;
      if (row != null && row.mounted) {
        await Scrollable.ensureVisible(
          row,
          alignment: .5,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
        break;
      }
      final position = scroll.position;
      if (position.pixels >= position.maxScrollExtent) return;
      await scroll.animateTo(
        math.min(
          position.pixels + position.viewportDimension * .9,
          position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 90),
        curve: Curves.linear,
      );
    }
    if (!mounted) return;
    setState(() => _highlighted = id);
    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _highlighted = null);
    });
  }

  static String? _statusOf(ChatMessage message) {
    if (!message.isMine) return null;
    return switch (message.deliveryStatus) {
      ChatDeliveryStatus.sending => ChatStrings.sending,
      ChatDeliveryStatus.failed => ChatStrings.notSent,
      ChatDeliveryStatus.sent => ChatStrings.sent,
      ChatDeliveryStatus.read => ChatStrings.seen,
    };
  }

  @override
  Widget build(BuildContext context) {
    final conversation = widget.conversation;
    final entries = buildChatThread(
      conversation.visibleMessages,
      pendingReactions: conversation.pendingReactions,
    );
    if (entries.isEmpty && !conversation.peerTyping) {
      return Center(
        child: SingleChildScrollView(
          child: ConversationIntro(
            conversation: widget.peer,
            onViewProfile: widget.onViewProfile,
            note: AppStrings.startChatting,
          ),
        ),
      );
    }
    _rowKeys.removeWhere(
      (id, _) => !entries.any((entry) => entry.message.id == id),
    );
    final handlers = ChatMessageHandlers(
      onMenu: widget.onMenu,
      onReply: widget.onReply,
      onLike: widget.onLike,
      onReactions: widget.onReactions,
      onQuote: _showQuoted,
      onRetry: widget.onRetry,
      onSelect: widget.onSelect,
      onOpen: widget.onOpen,
      onAvatar: widget.onViewProfile,
    );
    final typing = conversation.peerTyping ? 1 : 0;
    return Stack(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragUpdate: (details) => _times.value -= details.delta.dx,
          onHorizontalDragEnd: (_) =>
              _times.animateBack(0, curve: Curves.easeOut),
          onHorizontalDragCancel: () =>
              _times.animateBack(0, curve: Curves.easeOut),
          child: ListView.builder(
            controller: widget.scrollController,
            reverse: true,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: entries.length + typing + 1,
            itemBuilder: (context, index) {
              if (index < typing) {
                return ChatTypingBubble(avatar: widget.peer.avatarAsset);
              }
              final position = entries.length - 1 - (index - typing);
              return position < 0
                  ? _start()
                  : _row(entries[position], handlers, position, entries.length);
            },
          ),
        ),
        Positioned(
          right: 14,
          bottom: 12,
          child: _ScrollToNewest(
            controller: widget.scrollController,
            onPressed: widget.onScrollToNewest,
          ),
        ),
      ],
    );
  }

  Widget _row(
    ChatThreadEntry entry,
    ChatMessageHandlers handlers,
    int position,
    int count,
  ) {
    final conversation = widget.conversation;
    final message = entry.message;
    final failed = message.deliveryStatus == ChatDeliveryStatus.failed;
    return ChatMessageRow(
      key: _rowKeys[message.id] ??= GlobalKey(),
      entry: entry,
      conversation: widget.peer,
      times: _times,
      handlers: handlers,
      canReply: conversation.canSend && message.isOnServer,
      status: position == count - 1 || failed ? _statusOf(message) : null,
      highlighted: _highlighted == message.id,
      selected: conversation.selected.contains(message.id),
      selectionMode: conversation.selectionMode,
    );
  }

  /// Above the oldest message: more of them to come, or who the chat is with.
  Widget _start() => widget.conversation.hasMore
      ? SizedBox(
          height: 56,
          child: widget.conversation.loadingMore
              ? const Center(
                  child: SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                )
              : null,
        )
      : ConversationIntro(
          conversation: widget.peer,
          onViewProfile: widget.onViewProfile,
        );
}

class _ScrollToNewest extends StatelessWidget {
  const _ScrollToNewest({required this.controller, required this.onPressed});

  static const _minOffset = 320.0;

  final ScrollController controller;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final away =
            controller.positions.length == 1 && controller.offset > _minOffset;
        return IgnorePointer(
          ignoring: !away,
          child: AnimatedScale(
            scale: away ? 1 : 0,
            duration: const Duration(milliseconds: 160),
            child: child,
          ),
        );
      },
      child: Material(
        color: colors.surfaceContainerHighest,
        elevation: 3,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: ChatStrings.scrollToNewest,
          onPressed: onPressed,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          padding: EdgeInsets.zero,
          icon: const AppIcon(AppIcons.chevronDown, size: 24),
        ),
      ),
    );
  }
}
