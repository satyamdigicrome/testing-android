import 'package:flutter/material.dart';
import 'package:hywork/shared/widgets/skeleton/app_shimmer.dart';

/// Skeleton matching SearchUserRow / Accounts design (avatar right, text left).
class SearchAccountSkeleton extends StatelessWidget {
  const SearchAccountSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: const [
            AppSkeletonBox(width: 44, height: 44, isCircle: true),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: AppSkeletonBox(width: 120, height: 14),
                  ),
                  SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: AppSkeletonBox(width: 80, height: 10),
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

/// Skeleton matching SearchTagRow (`#` + name + count).
class SearchTagSkeleton extends StatelessWidget {
  const SearchTagSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: const [
            AppSkeletonBox(width: 14, height: 18),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: AppSkeletonBox(width: 100, height: 14),
                  ),
                  SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: AppSkeletonBox(width: 36, height: 10),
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

/// Skeleton matching SearchPostSuggestionRow.
class SearchSuggestionSkeleton extends StatelessWidget {
  const SearchSuggestionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          textDirection: TextDirection.rtl,
          children: const [
            AppSkeletonBox(width: 36, height: 36, isCircle: true),
            SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: AppSkeletonBox(width: 160, height: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchSkeletonList extends StatelessWidget {
  const SearchSkeletonList({
    super.key,
    required this.itemBuilder,
    this.count = 8,
  });

  final Widget Function(BuildContext context, int index) itemBuilder;
  final int count;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: count,
      itemBuilder: itemBuilder,
    );
  }
}
