import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_thread.dart';

/// The reactions to a message, on the lower edge of its bubble.
class ChatReactionBadge extends StatelessWidget {
  const ChatReactionBadge({
    super.key,
    required this.reactions,
    required this.onTap,
  });

  /// How far the badge reaches below the bubble.
  static const overhang = 16.0;

  final ChatReactions reactions;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final emojis = reactions.emojis;
    return Semantics(
      button: true,
      label: ChatStrings.reactions,
      child: GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder(
          key: ValueKey(emojis.join()),
          tween: Tween(begin: .3, end: 1.0),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.surface, width: 2),
            ),
            child: Text(
              emojis.join(' '),
              textDirection: TextDirection.ltr,
              style: AppTextStyles.reactionEmoji,
            ),
          ),
        ),
      ),
    );
  }
}
