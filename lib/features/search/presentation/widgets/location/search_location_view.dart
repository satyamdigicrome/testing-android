import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/search_strings.dart';
import 'package:hywork/features/search/presentation/cubit/search_cubit.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

import 'search_location_map.dart';
import 'search_location_result_carousel.dart';
import 'search_location_skeleton.dart';

class SearchLocationView extends StatelessWidget {
  const SearchLocationView({
    super.key,
    required this.onOpenPost,
    this.onRetry,
    this.onLoadMore,
  });

  final ValueChanged<PostItem> onOpenPost;
  final VoidCallback? onRetry;
  final VoidCallback? onLoadMore;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchState>(
      buildWhen: (previous, current) =>
          previous.locationPosts != current.locationPosts ||
          previous.locationLoading != current.locationLoading ||
          previous.locationError != current.locationError ||
          previous.locationSelectedId != current.locationSelectedId ||
          previous.locationHasMore != current.locationHasMore ||
          previous.locationWithoutCoords != current.locationWithoutCoords ||
          previous.query != current.query,
      builder: (context, state) {
        final cubit = context.read<SearchCubit>();
        final posts = state.locationPosts;
        final loading = state.locationLoading;
        final bottomPad = MediaQuery.paddingOf(context).bottom;
        final showCarousel = loading || posts.isNotEmpty;
        final carouselHeight = showCarousel
            ? SearchLocationCardSkeleton.cardHeight + 24 + bottomPad
            : 12 + bottomPad;

        return Stack(
          children: [
            Positioned.fill(
              child: loading && posts.isEmpty
                  ? const SearchLocationMapSkeleton()
                  : SearchLocationMap(
                      posts: posts,
                      selectedId: state.locationSelectedId,
                      bottomInset: carouselHeight,
                      onMarkerTap: cubit.selectLocationPost,
                    ),
            ),
            if (state.locationError && posts.isEmpty)
              Positioned.fill(
                child: Center(
                  child: TextButton(
                    onPressed: onRetry,
                    child: const Text(SearchStrings.loadLocationFailed),
                  ),
                ),
              )
            else if (!loading &&
                posts.isEmpty &&
                state.locationWithoutCoords > 0)
              Positioned(
                left: 24,
                right: 24,
                top: 24,
                child: _Banner(message: SearchStrings.locationNoCoordinates),
              )
            else if (!loading && posts.isEmpty)
              Positioned(
                left: 24,
                right: 24,
                top: 24,
                child: _Banner(
                  message: state.query.trim().isEmpty
                      ? SearchStrings.locationEmptyPrompt
                      : SearchStrings.locationNoMatches,
                ),
              ),
            if (showCarousel)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (loading && posts.isNotEmpty)
                          const LinearProgressIndicator(minHeight: 2),
                        SearchLocationResultCarousel(
                          posts: posts,
                          selectedId: state.locationSelectedId,
                          loading: loading && posts.isEmpty,
                          onSelected: cubit.selectLocationPost,
                          onOpen: onOpenPost,
                          onNearEnd: state.locationHasMore ? onLoadMore : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface.withValues(alpha: .94),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.onSurface.withValues(alpha: .7),
            height: 1.35,
          ),
          textDirection: typingDirectionOf(message),
        ),
      ),
    );
  }
}
