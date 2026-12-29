import 'package:flutter/painting.dart';

import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// A text on a photo. Sizes and places are parts of the photo's own size, so
/// the saved photo looks like the one on screen.
class PhotoText {
  const PhotoText({
    this.text = '',
    this.color = AppColors.white,
    this.boxed = false,
    this.size = .1,
    this.center = const Offset(.5, .5),
  });

  static const minSize = .045, maxSize = .26;

  final String text;
  final Color color;

  /// On a filled box, readable over any photo.
  final bool boxed;

  /// The letter height as a part of the photo's shorter side.
  final double size;
  final Offset center;

  bool get isEmpty => text.trim().isEmpty;

  PhotoText copyWith({
    String? text,
    Color? color,
    bool? boxed,
    double? size,
    Offset? center,
  }) => PhotoText(
    text: text ?? this.text,
    color: color ?? this.color,
    boxed: boxed ?? this.boxed,
    size: (size ?? this.size).clamp(minSize, maxSize),
    center: center == null
        ? this.center
        : Offset(center.dx.clamp(.04, .96), center.dy.clamp(.04, .96)),
  );

  void paint(Canvas canvas, Size photo) {
    if (isEmpty) return;
    final letters = photo.shortestSide * size;
    final ink = !boxed
        ? color
        : color.computeLuminance() > .5
        ? AppColors.black
        : AppColors.white;
    final painter = TextPainter(
      text: TextSpan(
        text: text.trim(),
        style: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontWeight: AppTextStyles.bold,
          fontSize: letters,
          height: 1.35,
          color: ink,
          shadows: boxed
              ? null
              : [
                  Shadow(
                    color: AppColors.photoScrim,
                    blurRadius: letters * .18,
                  ),
                ],
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: typingDirectionOf(text),
    )..layout(maxWidth: photo.width * .9);
    final middle = Offset(photo.width * center.dx, photo.height * center.dy);
    if (boxed) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: middle,
            width: painter.width + letters * .7,
            height: painter.height + letters * .3,
          ),
          Radius.circular(letters * .32),
        ),
        Paint()..color = color,
      );
    }
    painter
      ..paint(canvas, middle - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }
}
