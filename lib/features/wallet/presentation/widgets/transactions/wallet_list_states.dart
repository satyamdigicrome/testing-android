import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/skeleton/app_shimmer.dart';

/// Gray cards in the shape of the transactions, while they load.
class WalletTransactionsSkeleton extends StatelessWidget {
  const WalletTransactionsSkeleton({super.key, this.count = 5});

  final int count;

  @override
  Widget build(BuildContext context) => AppShimmer(
    child: Column(
      children: [
        for (var i = 0; i < count; i++)
          Container(
            height: 70,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: AppTheme.fieldBox(Theme.of(context).colorScheme),
            child: const Row(
              textDirection: TextDirection.rtl,
              children: [
                AppSkeletonBox(width: 44, height: 44, isCircle: true),
                SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AppSkeletonBox(width: 110, height: 12),
                    SizedBox(height: 8),
                    AppSkeletonBox(width: 76, height: 10),
                  ],
                ),
                Spacer(),
                AppSkeletonBox(width: 72, height: 14),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Shown instead of the transactions when there are none, or when they could
/// not be loaded and [onRetry] is given.
class WalletTransactionsMessage extends StatelessWidget {
  const WalletTransactionsMessage({
    super.key,
    required this.title,
    this.hint,
    this.onRetry,
  });

  final String title;
  final String? hint;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hint = this.hint;
    final onRetry = this.onRetry;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: AppIcon(
              onRetry == null ? AppIcons.walletWithdraw : AppIcons.refresh,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.bodyEmphasis,
          ),
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(
              hint,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.label.copyWith(color: theme.hintColor),
            ),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: onRetry,
              child: const Text(
                AppStrings.retry,
                textDirection: TextDirection.rtl,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
