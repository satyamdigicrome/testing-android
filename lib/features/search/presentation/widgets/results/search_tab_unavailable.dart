import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

/// Clean empty state for tabs without verified backend support.
class SearchTabUnavailable extends StatelessWidget {
  const SearchTabUnavailable({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            color: colors.onSurface.withValues(alpha: 0.55),
            height: 1.4,
          ),
        ),
      ),
    );
  }
}
