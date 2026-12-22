import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// Drags a message towards the middle of the screen to reply to it. Dragging
/// someone else's message the other way shows the times, like the empty part
/// of the list does.
class ChatSwipeToReply extends StatefulWidget {
  const ChatSwipeToReply({
    super.key,
    required this.isMine,
    required this.onReply,
    required this.onDragTimes,
    required this.onReleaseTimes,
    required this.child,
  });

  final bool isMine;

  /// Null when the message cannot be replied to.
  final VoidCallback? onReply;
  final ValueChanged<double> onDragTimes;
  final VoidCallback onReleaseTimes;
  final Widget child;

  @override
  State<ChatSwipeToReply> createState() => _ChatSwipeToReplyState();
}

class _ChatSwipeToReplyState extends State<ChatSwipeToReply>
    with SingleTickerProviderStateMixin {
  static const _limit = 72.0;
  static const _trigger = 48.0;

  late final _offset = AnimationController(
    vsync: this,
    upperBound: _limit,
    duration: const Duration(milliseconds: 180),
  );
  bool _triggered = false;

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _update(DragUpdateDetails details) {
    final inward = widget.isMine ? -details.delta.dx : details.delta.dx;
    if (_offset.value == 0 && inward < 0) {
      if (!widget.isMine) widget.onDragTimes(details.delta.dx);
      return;
    }
    if (widget.onReply == null) return;
    _offset.value += inward;
    final triggered = _offset.value >= _trigger;
    if (triggered && !_triggered) HapticFeedback.lightImpact();
    _triggered = triggered;
  }

  void _release() {
    if (_triggered) widget.onReply?.call();
    _triggered = false;
    _offset.animateBack(0, curve: Curves.easeOut);
    widget.onReleaseTimes();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onHorizontalDragUpdate: _update,
    onHorizontalDragEnd: (_) => _release(),
    onHorizontalDragCancel: _release,
    child: AnimatedBuilder(
      animation: _offset,
      child: widget.child,
      builder: (context, child) {
        final progress = (_offset.value / _trigger).clamp(0.0, 1.0);
        return Stack(
          clipBehavior: Clip.none,
          alignment: widget.isMine
              ? Alignment.centerRight
              : Alignment.centerLeft,
          children: [
            if (progress > 0)
              Positioned(
                left: widget.isMine ? null : 8,
                right: widget.isMine ? 8 : null,
                child: Opacity(
                  opacity: progress,
                  child: Transform.scale(
                    scale: .6 + .4 * progress,
                    child: const AppIcon(AppIcons.reply, size: 22),
                  ),
                ),
              ),
            Transform.translate(
              offset: Offset(widget.isMine ? -_offset.value : _offset.value, 0),
              child: child,
            ),
          ],
        );
      },
    ),
  );
}
