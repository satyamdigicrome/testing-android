import 'package:flutter/material.dart';

import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/profile_screen_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

class ProfileStats extends StatelessWidget {
  const ProfileStats({
    super.key,
    this.postCount = '—',
    this.salesCount = '—',
    this.customerCount = '—',
  });

  /// Space to leave between the numbers and the avatar beside them.
  static const avatarGap = 20.0;

  final String postCount, salesCount, customerCount;

  /// Spreads the items evenly over the width. When they do not fit, all three
  /// shrink together so their text stays the same size.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => FittedBox(
      fit: BoxFit.scaleDown,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: constraints.maxWidth),
        child: Row(
          textDirection: TextDirection.ltr,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final (value, label) in [
              (postCount, ProfileScreenStrings.posts),
              (salesCount, ProfileScreenStrings.sales),
              (customerCount, ProfileScreenStrings.customers),
            ])
              _StatisticItem(value: value, label: label),
          ],
        ),
      ),
    ),
  );
}

class _StatisticItem extends StatelessWidget {
  const _StatisticItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.persianDigits(value),
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: AppTextStyles.statNumber.copyWith(height: 1.2),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: AppTextStyles.statLabel,
          ),
        ],
      ),
    );
  }
}
