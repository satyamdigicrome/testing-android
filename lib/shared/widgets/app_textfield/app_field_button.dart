import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// A square button exactly as tall as an [AppTextField]'s box, to sit beside
/// one. Line it up with the box, not the field's title or error, by aligning
/// the row's children to the end or by placing it in a row with the box only.
class AppFieldButton extends StatelessWidget {
  const AppFieldButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconSize = 22,
  });

  final String icon;
  final String label;
  final VoidCallback? onPressed;
  final double iconSize;

  /// The height of a one-line [AppTextField] box: its text line plus the
  /// padding the theme gives every field, and never under the 48 points
  /// Flutter gives a text field at the least. Read from the theme, so the
  /// button follows when the fields change.
  static double fieldHeight(BuildContext context) {
    final padding = Theme.of(context).inputDecorationTheme.contentPadding;
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: Theme.of(context).textTheme.bodyMedium),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final height = math.max(
      kMinInteractiveDimension,
      painter.height + (padding?.vertical ?? 24),
    );
    painter.dispose();
    return height;
  }

  @override
  Widget build(BuildContext context) {
    // The same border and corners as the field beside it.
    final border = Theme.of(context).inputDecorationTheme.enabledBorder;
    return SizedBox.square(
      dimension: fieldHeight(context),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          side:
              border?.borderSide ??
              BorderSide(color: Theme.of(context).colorScheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: border is OutlineInputBorder
                ? border.borderRadius
                : AppTheme.fieldBorderRadius,
          ),
        ),
        child: AppIcon(icon, size: iconSize, semanticLabel: label),
      ),
    );
  }
}
