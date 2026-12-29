import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/core/localization/strings/profile_settings_strings.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';
import 'package:hywork/core/responsiveness/app_responsiveness/app_responsiveness.dart';
import 'package:hywork/features/profile/presentation/widgets/posts/post_status_label.dart';
import 'package:hywork/features/profile/presentation/widgets/posts/profile_post_card.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/features/posts/presentation/pages/edit_post_screen.dart';
import 'package:hywork/features/posts/presentation/widgets/actions/post_owner_actions_sheet.dart';
import 'package:hywork/features/posts/presentation/widgets/actions/post_delete_sheet.dart';
import 'package:hywork/features/posts/presentation/cubit/backend_posts_cubit.dart';
import 'package:hywork/features/create_post/cubit/post_operation_cubit.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/shared/widgets/lazy_load_more/lazy_load_more.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import 'dart:async';

import '../cubit/my_posts_cubit.dart';
import '../cubit/settings_query_cubit.dart';
import '../widgets/common/settings_page.dart';
import '../widgets/common/settings_posts_content.dart';
import '../widgets/common/settings_posts_grid.dart';
import '../widgets/common/settings_search_field.dart';
import '../widgets/posts/settings_posts_list.dart';

class PostsScreen extends StatelessWidget {
  const PostsScreen({super.key, this.initialQuery = '', this.tag});
  final String initialQuery;
  final String? tag;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SettingsQueryCubit(initialQuery),
    child: SettingsPage(
      title: ProfileSettingsStrings.posts,
      child: Column(
        children: [
          const SettingsSearchField(),
          if (tag == null)
            const Expanded(child: _ServerPosts())
          else
            Expanded(
              child: SettingsPostsContent(
                builder: (context, posts) =>
                    SettingsPostsList(posts: posts, tag: tag),
              ),
            ),
        ],
      ),
    ),
  );
}

class _ServerPosts extends StatefulWidget {
  const _ServerPosts();
  @override
  State<_ServerPosts> createState() => _ServerPostsState();
}

class _ServerPostsState extends State<_ServerPosts> {
  late final MyPostsCubit _posts;
  final _operation = PostOperationCubit();

  @override
  void dispose() {
    _posts.close();
    _operation.close();
    super.dispose();
  }

  Future<void> _manage(MyServerPost post, PostItem card) async {
    if (_operation.state.saving) return;
    final editable = const {
      'published',
      'pending_review',
      'changes_requested',
    }.contains(post.status);
    final action = await showPostOwnerActions(
      context,
      allowEdit: editable,
      allowResubmit: post.status == 'changes_requested',
    );
    if (!mounted || action == null) return;
    final repository = context.read<ApiPostsRepository>();
    switch (action) {
      case PostOwnerAction.edit:
        final updated = await Navigator.of(context).push<PostItem>(
          MaterialPageRoute(
            builder: (_) => BackendEditPostScreen(postId: post.id),
          ),
        );
        if (mounted && updated != null) unawaited(_posts.refresh());
      case PostOwnerAction.delete:
        final deleted = await showPostDeleteConfirmation(
          context,
          card,
          onBackendDelete: () => repository.deleteOwnedPost(post),
        );
        if (!mounted || !deleted) return;
        final feed = context.read<FeedCubit?>();
        final own = context.read<OwnPostsCubit?>();
        if (feed != null) unawaited(feed.refreshFromServer());
        if (own != null) unawaited(own.refresh());
        unawaited(_posts.refresh());
        AppToast.success(context, 'پست حذف شد.');
      case PostOwnerAction.resubmit:
        if (_operation.state.saving) return;
        _operation.beginSave();
        try {
          await repository.resubmitOwnedPost(post);
          if (!mounted) return;
          unawaited(_posts.refresh());
          AppToast.success(context, ProfilePostStrings.resubmitted);
        } catch (error) {
          if (mounted)
            AppToast.error(
              context,
              error is PostApiException
                  ? error.message
                  : 'ارسال دوباره پست ممکن نشد.',
            );
        } finally {
          if (!_operation.isClosed) _operation.retry();
        }
    }
  }

  String? _imageUrl(Object? value) {
    if (value is! String || value.trim() != value) return null;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !const ['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      return null;
    }
    return value;
  }

  @override
  void initState() {
    super.initState();
    final repository = context.read<ApiPostsRepository>();
    _posts = MyPostsCubit(
      (page) => repository.loadMine(page: page),
      deletedPosts: repository.deletedPosts,
    )..loadMore();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<MyPostsCubit, MyPostsState>(
    bloc: _posts,
    builder: (context, state) => BlocBuilder<SettingsQueryCubit, String>(
      builder: (context, query) {
        if (state.items.isEmpty && state.page == 0) {
          return state.error
              ? Center(
                  child: TextButton(
                    onPressed: _posts.retry,
                    child: const Text(
                      'بارگذاری پست‌های من ممکن نشد. برای تلاش دوباره بزنید.',
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                )
              : const SettingsPostsGrid(
                  loading: true,
                  gridDirection: TextDirection.rtl,
                );
        }
        final repository = context.read<ApiPostsRepository>();
        final posts = state.items
            .where(
              (post) =>
                  !repository.isDeleted(post.id) &&
                  post.title.toLowerCase().contains(query),
            )
            .toList();
        if (posts.isEmpty && !state.hasMore && !state.error) {
          return Center(
            child: Text(
              query.isEmpty
                  ? ProfilePostStrings.noPublishedPosts
                  : ProfileSettingsStrings.noResults,
            ),
          );
        }
        return Column(
          children: [
            if (state.refreshing && posts.isNotEmpty)
              const LinearProgressIndicator(minHeight: 2),
            Expanded(child: _grid(posts, state)),
          ],
        );
      },
    ),
  );

  Widget _grid(List<MyServerPost> posts, MyPostsState state) =>
      AppResponsiveBuilder(
        builder: (context, responsive) {
          final textScale = (MediaQuery.textScalerOf(context).scale(14) / 14)
              .clamp(1.0, double.infinity);
          final columns = (responsive.width / (110 * textScale)).floor().clamp(
            1,
            responsive.gridColumns.clamp(1, 3),
          );
          final width = (responsive.width - (columns - 1) * 2) / columns;
          final scale = width / ProfilePostCard.referenceWidth;
          final detailsHeight = ProfilePostCard.detailsHeightFor(
            context,
            scale,
          );
          return Directionality(
            textDirection: TextDirection.rtl,
            child: CustomScrollView(
              slivers: [
                SliverGrid.builder(
                  itemCount: posts.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 2,
                    mainAxisExtent: width + detailsHeight,
                  ),
                  itemBuilder: (context, index) =>
                      _card(posts[index], scale, detailsHeight),
                ),
                if (state.error)
                  SliverToBoxAdapter(
                    child: TextButton(
                      onPressed: _posts.retry,
                      child: const Text('بارگذاری بیشتر ممکن نشد. تلاش دوباره'),
                    ),
                  )
                else if (state.hasMore)
                  SliverLazyLoadMore(
                    loading: state.loading,
                    onLoadMore: _posts.loadMore,
                  ),
              ],
            ),
          );
        },
      );

  Widget _card(MyServerPost post, double scale, double detailsHeight) {
    final thumbnail = _imageUrl(post.data['thumbnailUrl']);
    final original = _imageUrl(post.data['image']);
    final preview = thumbnail ?? original ?? _imageUrl(post.image);
    final price = post.data['finalPrice'] ?? post.data['price'];
    final toman = price is int
        ? (price % 10 == 0 ? '${price ~/ 10}' : '${price ~/ 10}.${price % 10}')
        : '';
    final category = post.data['category'];
    final label = category is Map && category['label'] is String
        ? category['label'] as String
        : '';
    final status = PostStatusLabel.of(
      post.status,
      scale: ProfilePostCard.textScaleFor(scale),
    );
    final card = PostItem(
      id: post.id,
      imageAsset: '',
      title: post.title,
      category: label,
      stockCount: 0,
      price: toman,
      originalPrice: '',
    );
    return ProfilePostCard(
      post: card,
      onTap: () => _manage(post, card),
      detailsHeight: detailsHeight,
      contentScale: scale,
      categoryLabel: label,
      showStock: false,
      imageOverride: preview != null
          ? Image.network(
              preview,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  thumbnail != null && original != null && thumbnail != original
                  ? Image.network(
                      original,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const AppIcon(AppIcons.image),
                    )
                  : const AppIcon(AppIcons.image),
            )
          : const AppIcon(AppIcons.image),
      statusLabel: status == null
          ? null
          : Tooltip(
              message: [
                status.text,
                if (post.reviewNote != null && post.reviewNote!.isNotEmpty)
                  post.reviewNote!,
                if (post.rejectionReason != null &&
                    post.rejectionReason!.isNotEmpty)
                  post.rejectionReason!.replaceAll('_', ' '),
              ].join(' · '),
              child: status,
            ),
    );
  }
}
