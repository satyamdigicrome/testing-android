import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/features/chat/widgets/chat_avatar/chat_avatar.dart';

/// Shown in the place of the next message while the other person types.
class ChatTypingBubble extends StatefulWidget {
  const ChatTypingBubble({super.key, required this.avatar});

  final String? avatar;

  @override
  State<ChatTypingBubble> createState() => _ChatTypingBubbleState();
}

class _ChatTypingBubbleState extends State<ChatTypingBubble>
    with SingleTickerProviderStateMixin {
  late final _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: ChatStrings.typing,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 8,
          children: [
            ChatAvatar(image: widget.avatar, size: 28),
            Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: AnimatedBuilder(
                animation: _wave,
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    for (var dot = 0; dot < 3; dot++)
                      Transform.translate(
                        offset: Offset(0, -3 * _lift(dot)),
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.onSurface.withValues(
                              alpha: .4 + .4 * _lift(dot),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _lift(int dot) {
    final phase = (_wave.value - dot * .16) % 1;
    return phase < .5 ? math.sin(phase * 2 * math.pi) : 0;
  }
}
