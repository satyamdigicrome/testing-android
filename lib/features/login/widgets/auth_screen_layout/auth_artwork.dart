import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';

/// The illustration above the panel of the login pages. It floats slowly in
/// front of two soft lights that drift behind it.
class AuthArtwork extends StatefulWidget {
  const AuthArtwork({
    super.key,
    required this.illustration,
    required this.glow,
    required this.secondGlow,
    this.scale = 1,
    this.padding = EdgeInsets.zero,
  });

  final String illustration;
  final Color glow, secondGlow;
  final double scale;

  /// Kept free around the illustration. The lights fill it too.
  final EdgeInsets padding;

  @override
  State<AuthArtwork> createState() => _AuthArtworkState();
}

class _AuthArtworkState extends State<AuthArtwork>
    with SingleTickerProviderStateMixin {
  late final _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  );

  static const _maxHeight = 380.0;

  /// Below this height, such as over an open keyboard on a small phone, the
  /// illustration would only be a smudge.
  static const _minHeight = 84.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: widget.glow),
          duration: const Duration(milliseconds: 500),
          builder: (context, glow, _) => CustomPaint(
            painter: _LightsPainter(
              drift: _drift,
              first: glow ?? widget.glow,
              second: widget.secondGlow,
            ),
          ),
        ),
      ),
      Padding(
        padding: widget.padding,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height =
                math.min(constraints.maxHeight, _maxHeight) * widget.scale;
            return Center(
              child: AnimatedOpacity(
                opacity: constraints.maxHeight < _minHeight ? 0 : 1,
                duration: const Duration(milliseconds: 150),
                child: AnimatedBuilder(
                  animation: _drift,
                  builder: (context, child) {
                    final wave = math.sin(_drift.value * math.pi * 4);
                    return Transform.translate(
                      offset: Offset(0, wave * math.min(7, height * .025)),
                      child: Transform.rotate(angle: wave * .012, child: child),
                    );
                  },
                  child: RepaintBoundary(
                    child: Image.asset(
                      widget.illustration,
                      height: height,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}

class _LightsPainter extends CustomPainter {
  _LightsPainter({
    required this.drift,
    required this.first,
    required this.second,
  }) : super(repaint: drift);

  final Animation<double> drift;
  final Color first, second;

  @override
  void paint(Canvas canvas, Size size) {
    final turn = drift.value * math.pi * 2;
    canvas.clipRect(Offset.zero & size);
    _light(
      canvas,
      Offset(
        size.width * (.46 + math.sin(turn) * .07),
        size.height * (.42 + math.cos(turn) * .05),
      ),
      math.min(size.width, size.height * 1.15) * .74,
      first,
      .42,
    );
    _light(
      canvas,
      Offset(
        size.width * (.78 - math.sin(turn) * .08),
        size.height * (.7 + math.sin(turn) * .05),
      ),
      math.min(size.width, size.height) * .5,
      second,
      .2,
    );
  }

  void _light(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double strength,
  ) {
    if (radius <= 0) return;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            for (final part in const [1.0, .72, .36, .1, 0.0])
              color.withValues(alpha: strength * part),
          ],
          stops: const [0, .25, .52, .8, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(_LightsPainter old) =>
      old.first != first || old.second != second;
}

/// The lights of each login page, taken from its illustration.
abstract final class AuthGlow {
  static const login = (AppColors.authCoral, AppColors.authLime);
  static const code = (AppColors.authAmber, AppColors.authCoral);
}
