import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';

/// What floats over a map: buttons, notices and cards. Dark over the dark map
/// and white over the light one, with a thin edge and a soft shadow.
class MapSurface extends StatelessWidget {
  const MapSurface({
    super.key,
    required this.child,
    this.radius = 14,
    this.selected = false,
    this.onTap,
  });

  final Widget child;
  final double radius;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: dark ? .45 : .14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: AppTheme.sheetColor(theme.brightness),
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            // Drawn over the edge of the content, so that choosing a card
            // moves nothing in it.
            foregroundDecoration: BoxDecoration(
              borderRadius: shape,
              border: Border.all(
                color: selected
                    ? theme.colorScheme.onSurface
                    : dark
                    ? AppColors.mapEdgeDark
                    : AppColors.mapEdgeLight,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
