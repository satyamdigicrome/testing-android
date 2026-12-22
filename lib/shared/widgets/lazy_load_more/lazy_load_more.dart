import 'package:flutter/material.dart';
import 'package:hywork/shared/widgets/app_loader/app_loader.dart';

/// Last row of a lazily built list that still has more to load.
///
/// The list only builds this row once it is close to the screen, and building
/// it asks for the next page. Nothing has to be tapped, and a list too short
/// to scroll keeps loading until the screen is full.
///
/// Use it as the last item of a [ListView.builder], or [SliverLazyLoadMore]
/// after another sliver.
class LazyLoadMore extends StatelessWidget {
  const LazyLoadMore({
    super.key,
    required this.loading,
    required this.onLoadMore,
  });

  static const height = 76.0;

  final bool loading;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (!loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) onLoadMore();
      });
    }
    return const SizedBox(
      height: height,
      child: Center(child: AppLoader()),
    );
  }
}

/// [LazyLoadMore] as a sliver.
///
/// A sliver list builds its first child even when it is far off screen, so
/// this one checks that it is actually about to be seen.
class SliverLazyLoadMore extends StatelessWidget {
  const SliverLazyLoadMore({
    super.key,
    required this.loading,
    required this.onLoadMore,
  });

  final bool loading;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) => SliverToBoxAdapter(
      child: constraints.remainingCacheExtent > 0
          ? LazyLoadMore(loading: loading, onLoadMore: onLoadMore)
          : const SizedBox(height: LazyLoadMore.height),
    ),
  );
}
