import 'package:flutter/material.dart';
import 'package:hywork/shared/widgets/skeleton/app_shimmer.dart';

Color _bone(BuildContext context, double opacity) {
  final colors = Theme.of(context).colorScheme;
  return Color.alphaBlend(
    colors.onInverseSurface.withValues(alpha: opacity),
    colors.inverseSurface,
  );
}

/// Bottom carousel card skeleton matching the location result card layout.
class SearchLocationCardSkeleton extends StatelessWidget {
  const SearchLocationCardSkeleton({super.key});

  static const double cardHeight = 132;
  static const double imageWidth = 96;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppShimmer(
      child: Container(
        height: cardHeight,
        decoration: BoxDecoration(
          color: colors.inverseSurface,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Container(
              width: imageWidth,
              decoration: BoxDecoration(
                color: _bone(context, .18),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 14,
                    margin: const EdgeInsets.only(left: 24),
                    decoration: BoxDecoration(
                      color: _bone(context, .22),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      height: 10,
                      width: 88,
                      decoration: BoxDecoration(
                        color: _bone(context, .16),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      height: 10,
                      width: 64,
                      decoration: BoxDecoration(
                        color: _bone(context, .14),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Container(
                        height: 18,
                        width: 52,
                        decoration: BoxDecoration(
                          color: _bone(context, .14),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        height: 18,
                        width: 40,
                        decoration: BoxDecoration(
                          color: _bone(context, .14),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Neutral placeholder covering the map area while tiles initialize.
class SearchLocationMapSkeleton extends StatelessWidget {
  const SearchLocationMapSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppShimmer(
      child: ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                colors.onSurface.withValues(alpha: .08),
                colors.surfaceContainerHighest,
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
