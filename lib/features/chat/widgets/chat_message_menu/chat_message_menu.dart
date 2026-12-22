import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_quote.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

enum ChatMessageAction {
  retry(ChatStrings.retrySend, AppIcons.refresh),
  reply(ChatStrings.reply, AppIcons.reply),
  copy(ChatStrings.copy, AppIcons.copy),
  forward(ChatStrings.forward, AppIcons.forward),
  download(ChatStrings.download, AppIcons.download),
  report(ChatStrings.report, AppIcons.report, isDestructive: true),
  delete(AppStrings.delete, AppIcons.trash, isDestructive: true);

  const ChatMessageAction(this.label, this.icon, {this.isDestructive = false});

  final String label, icon;
  final bool isDestructive;
}

/// What was chosen: an action, or the emoji to react with.
class ChatMessageChoice {
  const ChatMessageChoice.action(this.action) : emoji = null;
  const ChatMessageChoice.reaction(this.emoji) : action = null;

  final ChatMessageAction? action;
  final String? emoji;
}

/// Lifts the held message over the blurred chat, between the reactions and
/// the actions for it. [anchor] is where the message is on the screen.
Future<ChatMessageChoice?> showChatMessageMenu(
  BuildContext context, {
  required Rect anchor,
  required bool isMine,
  required Widget message,
  required List<ChatMessageAction> actions,
  required bool canReact,
  String? currentReaction,
}) {
  HapticFeedback.mediumImpact();
  return showGeneralDialog<ChatMessageChoice>(
    context: context,
    barrierDismissible: true,
    barrierLabel: AppStrings.cancel,
    barrierColor: AppColors.transparent,
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (_, _, _) => _ChatMessageMenu(
      anchor: anchor,
      isMine: isMine,
      message: message,
      actions: actions,
      canReact: canReact,
      currentReaction: currentReaction,
    ),
    transitionBuilder: (_, animation, _, child) {
      final progress = Curves.easeOutCubic.transform(animation.value);
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14 * progress, sigmaY: 14 * progress),
        child: Opacity(opacity: progress, child: child),
      );
    },
  );
}

class _ChatMessageMenu extends StatelessWidget {
  const _ChatMessageMenu({
    required this.anchor,
    required this.isMine,
    required this.message,
    required this.actions,
    required this.canReact,
    required this.currentReaction,
  });

  static const _gap = 8.0;
  static const _margin = 12.0;
  static const _reactionsHeight = 54.0;
  static const _actionHeight = 46.0;

  final Rect anchor;
  final bool isMine;
  final Widget message;
  final List<ChatMessageAction> actions;
  final bool canReact;
  final String? currentReaction;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final colors = Theme.of(context).colorScheme;
    final above = canReact ? _reactionsHeight + _gap : 0.0;
    final below = actions.length * _actionHeight + _gap;
    final first = media.padding.top + _gap;
    final last = media.size.height - media.padding.bottom - _gap;
    final messageHeight = math.min(
      anchor.height,
      math.max(60.0, last - first - above - below),
    );
    final top = math.max(
      first,
      math.min(anchor.top - above, last - above - messageHeight - below),
    );
    return Material(
      color: colors.surface.withValues(alpha: .55),
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
          Positioned(
            top: top,
            left: isMine ? _margin : math.max(_margin, anchor.left),
            right: isMine
                ? math.max(_margin, media.size.width - anchor.right)
                : _margin,
            child: Column(
              crossAxisAlignment: isMine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (canReact) ...[
                  _ReactionPicker(
                    height: _reactionsHeight,
                    selected: currentReaction,
                  ),
                  const SizedBox(height: _gap),
                ],
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: messageHeight),
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: IgnorePointer(child: message),
                  ),
                ),
                const SizedBox(height: _gap),
                _ActionList(actions: actions, rowHeight: _actionHeight),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReactionPicker extends StatelessWidget {
  const _ReactionPicker({required this.height, required this.selected});

  final double height;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, emoji) in ChatQuote.reactions.indexed)
              TweenAnimationBuilder(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 200 + 45 * index),
                curve: Curves.easeOutBack,
                builder: (_, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: _emoji(context, emoji),
              ),
          ],
        ),
      ),
    );
  }

  Widget _emoji(BuildContext context, String emoji) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: emoji == selected,
      child: InkResponse(
        radius: 24,
        onTap: () =>
            Navigator.of(context).pop(ChatMessageChoice.reaction(emoji)),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: emoji == selected
              ? BoxDecoration(
                  color: colors.onSurface.withValues(alpha: .16),
                  shape: BoxShape.circle,
                )
              : null,
          child: Text(
            emoji,
            style: AppTextStyles.reactionPicker,
            textScaler: TextScaler.noScaling,
          ),
        ),
      ),
    );
  }
}

class _ActionList extends StatelessWidget {
  const _ActionList({required this.actions, required this.rowHeight});

  final List<ChatMessageAction> actions;
  final double rowHeight;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 220,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [for (final action in actions) _row(context, action)],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, ChatMessageAction action) {
    final color = action.isDestructive
        ? AppColors.destructive
        : Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: () => Navigator.of(context).pop(ChatMessageChoice.action(action)),
      child: SizedBox(
        height: rowHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              AppIcon(action.icon, size: 21, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.bodyText.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
