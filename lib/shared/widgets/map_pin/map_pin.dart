import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';

/// A map pin whose tip is the exact bottom centre of its box. Place it with
/// `Alignment.topCenter` so the tip sits on the marked point.
class MapPin extends StatelessWidget {
  const MapPin({
    super.key,
    this.color = AppColors.mapPin,
    this.dotColor = AppColors.white,
    this.borderColor = AppColors.white,
  });

  static const width = 34.0;
  static const height = 44.0;

  final Color color, dotColor, borderColor;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(width, height),
    painter: _MapPinPainter(color, dotColor, borderColor),
  );
}

class _MapPinPainter extends CustomPainter {
  const _MapPinPainter(this.color, this.dotColor, this.borderColor);

  final Color color, dotColor, borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    const border = 2.0;
    final center = size.width / 2;
    final radius = center - border / 2;
    final head = radius + border / 2;
    final path = Path()
      ..moveTo(center, size.height)
      ..cubicTo(
        center - radius * .35,
        size.height - radius * .7,
        center - radius,
        head + radius * .95,
        center - radius,
        head,
      )
      ..arcToPoint(
        Offset(center + radius, head),
        radius: Radius.circular(radius),
      )
      ..cubicTo(
        center + radius,
        head + radius * .95,
        center + radius * .35,
        size.height - radius * .7,
        center,
        size.height,
      )
      ..close();
    canvas
      ..drawShadow(path, AppColors.black, 3, true)
      ..drawPath(path, Paint()..color = color)
      ..drawPath(
        path,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = border,
      )
      ..drawCircle(
        Offset(center, head),
        radius * .36,
        Paint()..color = dotColor,
      );
  }

  @override
  bool shouldRepaint(_MapPinPainter old) =>
      old.color != color ||
      old.dotColor != dotColor ||
      old.borderColor != borderColor;
}
