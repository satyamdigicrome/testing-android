import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/features/search/data/search_catalog.dart';
import 'package:hywork/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:hywork/features/home/utils/home_post_navigation.dart';
import 'package:hywork/features/home/utils/published_home_navigation.dart';
import 'package:hywork/core/localization/strings/search_strings.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/shared/widgets/lazy_load_more/lazy_load_more.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/features/home/data/home_post_data.dart';
import 'package:hywork/features/profile_settings/presentation/cubit/user_profile_cubit.dart';
import 'package:hywork/features/search/presentation/cubit/search_state.dart';
import 'package:hywork/features/posts/presentation/cubit/backend_posts_cubit.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';

import 'package:hywork/features/search/presentation/helpers/open_search_user.dart';
import 'package:hywork/features/search/presentation/widgets/results/search_empty_state.dart';
import 'package:hywork/features/search/presentation/widgets/common/search_city_list.dart';
import 'package:hywork/features/search/presentation/widgets/results/search_list_skeletons.dart';
import 'package:hywork/features/search/presentation/widgets/results/search_post_suggestion_row.dart';
import 'package:hywork/features/search/presentation/widgets/results/search_results_grid.dart';
import 'package:hywork/features/search/presentation/widgets/location/search_location_view.dart';
import 'package:hywork/features/search/presentation/widgets/results/search_tag_row.dart';
import 'package:hywork/features/search/presentation/widgets/results/search_user_row.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class _AccountsSearchPrompt extends StatelessWidget {
  const _AccountsSearchPrompt();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              SearchStrings.accountsSearchTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
            ),
            const SizedBox(height: 8),
            Text(
              SearchStrings.accountsSearchSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onSurface.withValues(alpha: .55),
                height: 1.4,
              ),
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }
}

class SearchContent extends StatelessWidget {
  const SearchContent({
    super.key,
    required this.state,
    required this.onCitySelected,
    required this.onQuerySelected,
    required this.onTagSelected,
    required this.fieldText,
    this.onLoadMoreUsers,
    this.onRetryUsers,
    this.onRetryLocation,
    this.onLoadMoreLocation,
    this.onPostSelected,
    this.emptyStateTextAlign = TextAlign.right,
  });

  final SearchState state;
  final String fieldText;
  final TextAlign emptyStateTextAlign;
  final ValueChanged<String> onCitySelected;
  final ValueChanged<String> onQuerySelected;
  final ValueChanged<String> onTagSelected;
  final VoidCallback? onLoadMoreUsers;
  final VoidCallback? onRetryUsers;
  final VoidCallback? onRetryLocation;
  final VoidCallback? onLoadMoreLocation;
  final void Function(PostItem post, PostSeller seller)? onPostSelected;

  void _openPost(BuildContext context, PostItem post) {
    if (onPostSelected != null) {
      final isLocalPost =
          context.read<PostsCubit?>()?.state.find(post.id) != null;
      final seller = isLocalPost
          ? context.read<UserProfileCubit?>()?.seller ?? localPostSeller
          : SearchCatalog.sellerFor(post);
      if (seller == null) {
        AppToast.warning(context, SearchStrings.providerUnavailable);
        return;
      }
      if (!isLocalPost) _logClick(context, post);
      onPostSelected!(post, seller);
      return;
    }
    if (context.read<PostsCubit?>()?.state.find(post.id) != null) {
      openPublishedHomePost(context, post);
      return;
    }
    final seller = SearchCatalog.sellerFor(post);
    if (seller == null) {
      AppToast.warning(context, SearchStrings.providerUnavailable);
      return;
    }
    _logClick(context, post);
    openHomePost(context, post, seller);
  }

  void _logClick(BuildContext context, PostItem post) {
    final result = context.read<BackendPostsCubit?>()?.state;
    final repository = context.read<ApiPostsRepository?>();
    final id = result?.searchId;
    final position = result?.searchPositions[post.id];
    if (id == null || position == null || repository == null) return;
    unawaited(
      repository
          .logSearchClick(searchId: id, postId: post.id, position: position)
          .catchError((_) {}),
    );
  }

  Widget _tabPrompt(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: .55),
            height: 1.4,
          ),
          textDirection: typingDirectionOf(message),
        ),
      ),
    );
  }

  Widget _userRow(BuildContext context, SearchUserHit user) => SearchUserRow(
    user: user,
    onTap: () => openSearchUser(context, user, onPostSelected: onPostSelected),
  );

  Widget _postsGrid(
    BuildContext context,
    BackendPostsCubit backend,
    BackendPostsState result, {
    bool orAccounts = false,
  }) {
    if (result.loading && result.posts.isEmpty) {
      return const SearchResultsGrid(posts: [], isLoading: true);
    }
    if (result.error && result.posts.isEmpty) {
      return Center(
        child: TextButton(
          onPressed: backend.loadMore,
          child: const Text('بارگذاری نتایج ممکن نشد. تلاش دوباره'),
        ),
      );
    }
    if (result.posts.isEmpty) {
      return orAccounts && (state.usersLoading || state.users.isNotEmpty)
          ? _accountsBody(context)
          : SearchEmptyState(
              onReset: () => onQuerySelected(''),
              textAlign: emptyStateTextAlign,
            );
    }
    return Column(
      children: [
        if (result.error)
          TextButton(
            onPressed: backend.loadMore,
            child: const Text('بارگذاری بیشتر ممکن نشد. تلاش دوباره'),
          ),
        Expanded(
          child: SearchResultsGrid(
            posts: result.posts,
            onLoadMore: result.error ? null : backend.loadMore,
            onPostSelected: (post) => _openPost(context, post),
          ),
        ),
      ],
    );
  }

  Widget _accountsBody(BuildContext context) {
    final emptyQuery = fieldText.trim().isEmpty;
    if (state.usersLoading && state.users.isEmpty) {
      return SearchSkeletonList(
        itemBuilder: (_, _) => const SearchAccountSkeleton(),
      );
    }
    if (state.usersError && state.users.isEmpty) {
      return Center(
        child: TextButton(
          onPressed: onRetryUsers,
          child: const Text(SearchStrings.loadAccountsFailed),
        ),
      );
    }
    if (state.users.isEmpty) {
      return emptyQuery
          ? const _AccountsSearchPrompt()
          : SearchEmptyState(
              onReset: () => onQuerySelected(''),
              textAlign: emptyStateTextAlign,
              message: SearchStrings.noAccounts,
            );
    }
    final heading = emptyQuery ? 1 : 0;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount:
          heading +
          state.users.length +
          (state.usersHasMore || state.usersError ? 1 : 0),
      itemBuilder: (context, position) {
        final index = position - heading;
        if (index < 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Text(
              SearchStrings.suggestedAccounts,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          );
        }
        if (index >= state.users.length) {
          return state.usersError
              ? TextButton(
                  onPressed: onRetryUsers,
                  child: const Text(SearchStrings.loadAccountsFailed),
                )
              : LazyLoadMore(
                  loading: state.usersLoading,
                  onLoadMore: () => onLoadMoreUsers?.call(),
                );
        }
        return _userRow(context, state.users[index]);
      },
    );
  }

  Widget _postsTab(BuildContext context, BackendPostsCubit? backend) {
    final emptyQuery = fieldText.trim().isEmpty;
    if (emptyQuery || !state.showPostResults) {
      final users = state.suggestionUsers;
      final terms = state.suggestionItems;
      if (state.suggestionsLoading && users.isEmpty && terms.isEmpty) {
        return SearchSkeletonList(
          itemBuilder: (_, _) => const SearchSuggestionSkeleton(),
        );
      }
      if (users.isEmpty && terms.isEmpty) {
        return _tabPrompt(
          context,
          emptyQuery ? SearchStrings.postsPrompt : SearchStrings.noSuggestions,
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: users.length + terms.length,
        itemBuilder: (context, index) {
          if (index < users.length) return _userRow(context, users[index]);
          final item = terms[index - users.length];
          return SearchPostSuggestionRow(
            text: item.text,
            onTap: () => onQuerySelected(item.text),
          );
        },
      );
    }
    if (backend == null) return const SizedBox.shrink();
    return BlocBuilder<BackendPostsCubit, BackendPostsState>(
      builder: (context, result) =>
          _postsGrid(context, backend, result, orAccounts: true),
    );
  }

  Widget _tagsTab(BuildContext context, BackendPostsCubit? backend) {
    final emptyQuery = fieldText.trim().isEmpty;
    if (state.showPostResults && state.selectedTag != null) {
      if (backend == null) return const SizedBox.shrink();
      return BlocBuilder<BackendPostsCubit, BackendPostsState>(
        builder: (context, result) => _postsGrid(context, backend, result),
      );
    }
    if (state.tagsLoading && state.tagSuggestions.isEmpty) {
      return SearchSkeletonList(
        itemBuilder: (_, _) => const SearchTagSkeleton(),
      );
    }
    if (state.tagsError && state.tagSuggestions.isEmpty) {
      return _tabPrompt(
        context,
        emptyQuery ? SearchStrings.tagsPrompt : SearchStrings.noTags,
      );
    }
    final rows = state.tagSuggestions;
    if (rows.isEmpty) {
      return emptyQuery
          ? _tabPrompt(context, SearchStrings.tagsPrompt)
          : SearchEmptyState(
              onReset: () => onQuerySelected(''),
              textAlign: emptyStateTextAlign,
              message: SearchStrings.noTags,
            );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final hit = rows[index];
        return SearchTagRow(hit: hit, onTap: () => onTagSelected(hit.tag));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final postsState = context.watch<PostsCubit?>()?.state;
    final publishedPosts = postsState?.posts ?? const <PostItem>[];
    if (state.panel == SearchPanel.cities) {
      return SearchCityList(
        selectedCity: state.city,
        onSelected: onCitySelected,
      );
    }

    final backend = context.read<BackendPostsCubit?>();

    if (state.isBrowsing) {
      if (backend != null) {
        return BlocBuilder<BackendPostsCubit, BackendPostsState>(
          builder: (context, result) => _postsGrid(context, backend, result),
        );
      }
      if (postsState?.isLoading == true && publishedPosts.isEmpty) {
        return const SearchResultsGrid(posts: [], isLoading: true);
      }
      final posts = SearchCatalog.resultsFor(
        state.city,
        state.submittedQuery,
        publishedPosts: publishedPosts,
      );
      if (posts.isEmpty) {
        return SearchEmptyState(
          onReset: () => onQuerySelected(''),
          textAlign: emptyStateTextAlign,
        );
      }
      return SearchResultsGrid(
        posts: posts,
        onPostSelected: (post) => _openPost(context, post),
      );
    }

    switch (state.tab) {
      case SearchTab.location:
        return SearchLocationView(
          onOpenPost: (post) => _openPost(context, post),
          onRetry: onRetryLocation,
          onLoadMore: onLoadMoreLocation,
        );
      case SearchTab.tags:
        return _tagsTab(context, backend);
      case SearchTab.accounts:
        return _accountsBody(context);
      case SearchTab.posts:
        return _postsTab(context, backend);
    }
  }
}
