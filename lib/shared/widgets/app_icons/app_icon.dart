import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.asset, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.selected = false,
  });

  final String asset;
  final double? size;
  final Color? color;
  final String? semanticLabel;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final dimension = size ?? iconTheme.size ?? 24;
    final foreground =
        color ?? iconTheme.color ?? Theme.of(context).colorScheme.onSurface;

    final Widget child;
    if (asset.toLowerCase().endsWith('.svg')) {
      child = SvgPicture.asset(
        asset,
        width: dimension,
        height: dimension,
        fit: BoxFit.contain,
        colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
        semanticsLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      );
    } else {
      child = Image.asset(
        asset,
        width: dimension,
        height: dimension,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        color: foreground,
        colorBlendMode: BlendMode.srcIn,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected
            ? foreground.withValues(alpha: 0.14)
            : AppColors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: child,
    );
  }
}
