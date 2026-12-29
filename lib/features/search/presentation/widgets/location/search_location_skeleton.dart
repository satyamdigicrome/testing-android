import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/map_tiles/map_surface.dart';
import 'package:hywork/shared/widgets/skeleton/app_shimmer.dart';

class SearchLocationCardSkeleton extends StatelessWidget {
  const SearchLocationCardSkeleton({super.key});

  static const cardRadius = 20.0;
  static const cardPadding = 10.0;
  static const imageWidth = 104.0;
  static const imageRadius = cardRadius - cardPadding + 2;

  /// The height of a card: its lines of text grow with the chosen text size.
  static double heightOf(BuildContext context) =>
      cardPadding * 2 + 14 + MediaQuery.textScalerOf(context).scale(98);

  @override
  Widget build(BuildContext context) {
    // The sheet's theme, so that the shimmer shows on the card's colour too.
    final theme = AppTheme.sheet(Theme.of(context).brightness);
    final bone = Color.alphaBlend(
      theme.colorScheme.onSurface.withValues(alpha: .1),
      theme.colorScheme.surface,
    );
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: bone,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    return MapSurface(
      radius: cardRadius,
      child: SizedBox(
        height: heightOf(context),
        child: Padding(
          padding: const EdgeInsets.all(cardPadding),
          child: Theme(
            data: theme,
            child: AppShimmer(
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  Container(
                    width: imageWidth,
                    decoration: BoxDecoration(
                      color: bone,
                      borderRadius: BorderRadius.circular(imageRadius),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const SizedBox(height: 4),
                        bar(56, 10),
                        const SizedBox(height: 11),
                        bar(130, 14),
                        const SizedBox(height: 11),
                        bar(96, 10),
                        const Spacer(),
                        bar(84, 14),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
