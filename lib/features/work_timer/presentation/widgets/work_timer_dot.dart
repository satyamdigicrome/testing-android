import 'package:flutter/material.dart';

/// A dot that beats while the timer runs.
class WorkTimerDot extends StatefulWidget {
  const WorkTimerDot({super.key, required this.color, required this.pulsing});

  final Color color;
  final bool pulsing;

  @override
  State<WorkTimerDot> createState() => _WorkTimerDotState();
}

class _WorkTimerDotState extends State<WorkTimerDot>
    with SingleTickerProviderStateMixin {
  late final _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void didUpdateWidget(WorkTimerDot old) {
    super.didUpdateWidget(old);
    if (old.pulsing != widget.pulsing) _run();
  }

  void _run() {
    if (widget.pulsing) {
      _beat.repeat(reverse: true);
    } else {
      _beat.value = 0;
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _beat,
    builder: (context, _) => Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: widget.color,
        shape: BoxShape.circle,
        boxShadow: [
          if (widget.pulsing)
            BoxShadow(
              color: widget.color.withValues(alpha: .5 * _beat.value),
              blurRadius: 6,
              spreadRadius: 3 * _beat.value,
            ),
        ],
      ),
    ),
  );
}
