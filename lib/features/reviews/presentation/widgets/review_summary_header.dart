import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/review_strings.dart';
import 'package:hywork/features/reviews/domain/review.dart';
import 'package:hywork/features/reviews/presentation/widgets/review_stars.dart';

class ReviewSummaryHeader extends StatelessWidget {
  const ReviewSummaryHeader({super.key, required this.summary});

  final ReviewSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = summary.count == 0 ? 1 : summary.count;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              children: [
                for (var star = 5; star >= 1; star--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text(
                            AppStrings.persianDigits(
                              summary.distribution[star] ?? 0,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurface.withValues(alpha: .6),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (summary.distribution[star] ?? 0) / total,
                              minHeight: 6,
                              color: const Color(0xFFFFB400),
                              backgroundColor: scheme.surfaceContainerHighest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppStrings.persianDigits(star),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Column(
            children: [
              Text(
                ReviewStrings.average(summary.average),
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ReviewStars(rating: summary.average, size: 16),
              const SizedBox(height: 4),
              Text(
                ReviewStrings.count(summary.count),
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurface.withValues(alpha: .6),
                ),
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
