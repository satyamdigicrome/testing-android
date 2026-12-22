import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The ring a button shows while its action runs: a faint full circle with a
/// bright head that fades into a tail as it turns.
class AppButtonLoader extends StatefulWidget {
  const AppButtonLoader({super.key, required this.color, this.size = 22});

  final Color color;
  final double size;

  @override
  State<AppButtonLoader> createState() => _AppButtonLoaderState();
}

class _AppButtonLoaderState extends State<AppButtonLoader>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  )..repeat();

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: RotationTransition(
      turns: _turn,
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(painter: _RingPainter(widget.color)),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.color);

  final Color color;

  static const _tail = math.pi * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * .115;
    final radius = (size.shortestSide - stroke) / 2;
    final center = size.center(Offset.zero);
    final ring = Rect.fromCircle(center: center, radius: radius);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..isAntiAlias = true;
    canvas.drawCircle(
      center,
      radius,
      line..color = color.withValues(alpha: .18),
    );
    canvas.drawArc(
      ring,
      0,
      _tail,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..shader = SweepGradient(
          endAngle: _tail,
          colors: [color.withValues(alpha: 0), color],
        ).createShader(ring),
    );
    // A round tip on the bright end only; a round cap would mark both ends.
    canvas.drawCircle(
      center + Offset.fromDirection(_tail, radius),
      stroke / 2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.color != color;
}
