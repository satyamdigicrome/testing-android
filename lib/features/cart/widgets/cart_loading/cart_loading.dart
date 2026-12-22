// dart format width=100
import 'package:flutter/material.dart';
import 'package:hywork/shared/widgets/skeleton/app_shimmer.dart';

class CartLoading extends StatelessWidget {
  const CartLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const _CartLoadingCard(),
      ),
    );
  }
}

class _CartLoadingCard extends StatelessWidget {
  const _CartLoadingCard();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(12),
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(height: 8),
                  AppSkeletonBox(width: 150, height: 14, radius: 5),
                  SizedBox(height: 10),
                  AppSkeletonBox(width: 90, height: 11, radius: 5),
                ],
              ),
            ),
            SizedBox(width: 14),
            AppSkeletonBox(width: 88, height: 88, radius: 14),
          ],
        ),
        SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: AppSkeletonBox(width: 120, height: 40, radius: 20)),
            SizedBox(width: 12),
            Flexible(child: AppSkeletonBox(width: 100, height: 16, radius: 5)),
          ],
        ),
      ],
    ),
  );
}
