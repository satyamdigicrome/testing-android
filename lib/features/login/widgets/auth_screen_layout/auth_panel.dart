import 'package:flutter/material.dart';
import 'package:hywork/core/animations/staggered_animation/staggered_animation.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';

/// The rounded panel of the login pages, in the colour and with the corners of
/// the app's bottom sheets. It is as tall as its content and scrolls when
/// there is less room.
class AuthPanel extends StatelessWidget {
  const AuthPanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.beside = false,
  });

  final String title, subtitle;
  final List<Widget> children;

  /// Whether the panel stands at the right of the illustration, on a screen
  /// that is wider than it is tall, and not below it.
  final bool beside;

  static const _maxWidth = 460.0;

  @override
  Widget build(BuildContext context) {
    const corner = Radius.circular(AppTheme.sheetRadius);
    final radius = beside
        ? const BorderRadius.horizontal(left: corner)
        : AppTheme.sheetBorderRadius;
    final inset = MediaQuery.paddingOf(context);
    final body = SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        20,
        beside ? inset.top + 28 : 28,
        20 + (beside ? inset.right : 0),
        inset.bottom + 20,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StaggeredEntrance(
                index: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.authTitle,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.notificationBody.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
              for (final (index, child) in children.indexed)
                StaggeredEntrance(index: index + 2, child: child),
            ],
          ),
        ),
      ),
    );
    return StaggeredEntrance(
      distance: 56,
      child: CustomPaint(
        foregroundPainter: _EdgePainter(radius),
        child: ClipRRect(
          borderRadius: radius,
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: beside
                ? SizedBox.expand(child: Center(child: body))
                : SizedBox(width: double.infinity, child: body),
          ),
        ),
      ),
    );
  }
}

/// A thin light along the panel's upper edge that fades out down its sides.
class _EdgePainter extends CustomPainter {
  const _EdgePainter(this.radius);

  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRRect(
      radius.toRRect(area).deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.white.withValues(alpha: .22),
            AppColors.white.withValues(alpha: 0),
          ],
          stops: [0, (72 / size.height).clamp(0.0, 1.0)],
        ).createShader(area),
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) => old.radius != radius;
}
