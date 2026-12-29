import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';

/// The timer's round face, dark in both themes. The ring near its edge fills
/// with [laps]: one is the time that was ordered, and what goes over it starts
/// a second lap in another colour.
class WorkTimerDial extends StatelessWidget {
  const WorkTimerDial({
    super.key,
    required this.size,
    required this.laps,
    required this.active,
    required this.child,
    this.repeats = false,
  });

  final double size, laps;

  /// Whether the time is counting now.
  final bool active;

  /// Whether each lap is like the first: a minute, when no time was ordered.
  final bool repeats;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.walletPanelEdge),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.walletPanelTop, AppColors.walletPanelBottom],
      ),
    ),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: laps),
      duration: Duration(milliseconds: active ? 950 : 300),
      builder: (context, laps, child) => CustomPaint(
        painter: _DialPainter(
          lap: repeats ? laps % 1 : math.min(laps, 1),
          extra: repeats ? 0 : (laps - 1).clamp(0, 1),
          active: active,
        ),
        child: child,
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 42),
          child: child,
        ),
      ),
    ),
  );
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.lap,
    required this.extra,
    required this.active,
  });

  final double lap, extra;
  final bool active;

  static const _marks = 60;
  static const _stroke = 9.0;
  static const _top = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 16;
    final marks = radius - 13;
    final over = extra > 0;

    for (var i = 0; i < _marks; i++) {
      final long = i % 5 == 0;
      final angle = _top + 2 * math.pi * i / _marks;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * marks,
        center + direction * (marks - (long ? 7 : 4)),
        Paint()
          ..color = AppColors.white.withValues(alpha: long ? .45 : .18)
          ..strokeWidth = long ? 2 : 1.4
          ..strokeCap = StrokeCap.round,
      );
    }

    void arc(double turns, Color color) {
      if (turns <= 0) return;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        _top,
        2 * math.pi * turns,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _stroke
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke
        ..color = AppColors.workTimerTrack,
    );
    arc(lap, AppColors.white.withValues(alpha: over || !active ? .5 : 1));
    arc(extra, AppColors.workTimerExtra);

    final turns = over ? extra : lap;
    if (turns <= 0) return;
    final angle = _top + 2 * math.pi * turns;
    final head = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    final color = over ? AppColors.workTimerExtra : AppColors.white;
    if (active) {
      canvas.drawCircle(
        head,
        _stroke,
        Paint()
          ..color = color.withValues(alpha: .35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    canvas
      ..drawCircle(head, _stroke * .85, Paint()..color = color)
      ..drawCircle(
        head,
        _stroke * .35,
        Paint()..color = AppColors.walletPanelBottom,
      );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.lap != lap || old.extra != extra || old.active != active;
}
