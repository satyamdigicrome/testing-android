import 'dart:async';

import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/animations/screen_entrance/screen_entrance.dart';
import 'package:hywork/core/animations/staggered_animation/staggered_animation.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/post_detail_strings.dart';
import 'package:hywork/features/post_analytics/presentation/pages/post_analytics_screen.dart';
import 'package:hywork/features/post_analytics/presentation/widgets/metrics/post_activity_tracking.dart';
import 'package:hywork/features/post_detail/presentation/cubit/post_detail_cubit.dart';
import 'package:hywork/features/post_detail/presentation/helpers/show_post_detail_menu.dart';
import 'package:hywork/features/post_detail/presentation/widgets/common/post_author_header.dart';
import 'package:hywork/features/post_detail/presentation/widgets/common/post_detail_bottom_bar.dart';
import 'package:hywork/features/post_detail/presentation/widgets/content/post_detail_body.dart';
import 'package:hywork/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:hywork/features/posts/presentation/cubit/post_likes_cubit.dart';
import 'package:hywork/features/saved_posts/presentation/cubit/saved_posts_cubit.dart';
import 'package:hywork/features/profile_settings/presentation/cubit/user_profile_cubit.dart';
import 'package:hywork/features/posts/presentation/helpers/manage_post_actions.dart';
import 'package:hywork/features/posts/presentation/widgets/interactions/comments_sheet.dart';
import 'package:hywork/features/posts/presentation/widgets/interactions/share_sheet.dart';
import 'package:hywork/features/profile/presentation/helpers/open_account_profile.dart';
import 'package:hywork/features/home/data/home_post_data.dart';
import 'package:hywork/features/home/utils/home_post_navigation.dart';
import 'package:hywork/features/chat/utils/open_seller_conversation.dart';
import 'package:hywork/shared/models/post/post_attributes.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/widgets/app_header_title/app_header_title.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';
import 'package:hywork/features/search/data/search_catalog.dart';
import 'package:hywork/shared/widgets/skeleton/detail_skeleton.dart';

class PostDetailScreen extends StatelessWidget {
  const PostDetailScreen({
    super.key,
    required this.post,
    this.galleryImages,
    this.seller,
    this.onSellerPressed,
    this.onCommentsPressed,
    this.onSharePressed,
    this.onMorePressed,
    this.onEditPressed,
    this.allowOwnerActions = false,
    this.purchaseTrailing,
  });

  final PostItem post;
  final PostSeller? seller;
  final VoidCallback? onSellerPressed;
  final List<String>? galleryImages;

  final FutureOr<void> Function()? onCommentsPressed;
  final FutureOr<void> Function()? onSharePressed;
  final VoidCallback? onMorePressed;

  final ValueChanged<PostItem>? onEditPressed;

  final bool allowOwnerActions;
  final Widget? purchaseTrailing;

  @override
  Widget build(BuildContext context) {
    if (post.metadata['backend'] == true) {
      final repository = context.read<ApiPostsRepository>();
      return BlocProvider(
        create: (context) => PostDetailCubit(
          postId: post.id,
          post: post,
          repository: repository,
          likes: context.read<PostLikesCubit?>(),
          savedPosts: context.read<SavedPostsCubit?>(),
        )..loadDetail(repository, post.id),
        child: BlocBuilder<PostDetailCubit, PostDetailState>(
          builder: (context, state) {
            if (state.loadingDetail) {
              return Scaffold(
                appBar: _postDetailAppBar(
                  context,
                  header: _loadingHeader(post),
                ),
                body: DetailsSkeleton(post: post),
              );
            }
            if (state.detailError || state.backendPost == null) {
              return Scaffold(
                appBar: _postDetailAppBar(context),
                body: Center(
                  child: TextButton(
                    onPressed: () => context.read<PostDetailCubit>().loadDetail(
                      repository,
                      post.id,
                    ),
                    child: const Text(
                      PostDetailStrings.unavailable,
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ),
              );
            }
            return _buildDetail(
              context,
              state.backendPost!,
              useExistingCubit: true,
            );
          },
        ),
      );
    }
    final posts = context.read<PostsCubit?>();
    if (posts == null) return _buildDetail(context, post);
    return BlocBuilder<PostsCubit, PostsState>(
      bloc: posts,
      buildWhen: (previous, current) =>
          previous.posts != current.posts ||
          previous.isLoading != current.isLoading ||
          previous.loadFailed != current.loadFailed,
      builder: (context, state) {
        final current =
            state.posts.where((item) => item.id == post.id).firstOrNull ?? post;
        return _buildDetail(context, current);
      },
    );
  }

  Widget _buildDetail(
    BuildContext context,
    PostItem post, {
    bool useExistingCubit = false,
  }) {
    final posts = context.read<PostsCubit?>()?.state;
    final isOwnPost = posts?.find(post.id) != null;
    final actualSeller = SearchCatalog.sellerFor(post) ?? seller;
    final isOwnSeller = actualSeller == null
        ? isOwnPost
        : isAccountPostSeller(context, post, actualSeller);
    final author = post.metadata['backend'] == true
        ? actualSeller
        : isOwnSeller
        ? context.watch<UserProfileCubit?>()?.seller ?? localPostSeller
        : actualSeller;
    final canManage =
        allowOwnerActions &&
        (posts?.canManage(post) == true || post.metadata['backend'] == true);
    final canViewAnalytics = posts?.canViewAnalytics(post) == true;
    void openAnalytics() {
      if (context.read<PostsCubit?>()?.state.canViewAnalytics(post) != true) {
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PostAnalyticsScreen(post: post),
        ),
      );
    }

    final messageSeller = !isOwnSeller && author != null
        ? () => openSellerConversation(context, author)
        : null;
    final reportPostId = post.metadata['backend'] == true && !isOwnSeller
        ? post.id
        : null;
    // The message and statistics buttons sit in the ⋮ menu, so the header
    // keeps to the author.
    final openMenu = canManage
        ? () => managePostActions(
            context,
            post,
            onEdit: onEditPressed,
            onAnalytics: canViewAnalytics ? openAnalytics : null,
          )
        : onMorePressed ??
              (messageSeller != null || reportPostId != null || canViewAnalytics
                  ? () => showPostDetailMenu(
                      context,
                      onMessage: messageSeller,
                      onAnalytics: canViewAnalytics ? openAnalytics : null,
                      reportPostId: reportPostId,
                    )
                  : null);
    var openAuthorProfile = onSellerPressed;
    if (isOwnSeller && openAuthorProfile == null) {
      openAuthorProfile = allowOwnerActions
          ? () => Navigator.of(context).pop()
          : () => openAccountProfile(context);
    } else if (openAuthorProfile == null && author != null) {
      openAuthorProfile = () => openHomeSeller(context, post, author);
    }
    final images = galleryImages != null && galleryImages!.isNotEmpty
        ? galleryImages!
        : <String>[post.imageAsset];

    final content = PostDetailActivityTracker(
      post: post,
      child: ScreenEntrance(
        child: Scaffold(
          extendBody: true,
          appBar: _postDetailAppBar(
            context,
            header: StaggeredEntrance(
              distance: 8,
              child: PostAuthorHeader(
                onMorePressed: openMenu,
                onProfilePressed: openAuthorProfile,
                name: author == null
                    ? PostDetailStrings.profile
                    : author.name.isEmpty
                    ? author.username
                    : author.name,
                location: shortPlaceName(author?.location ?? ''),
                avatarAsset: author?.avatarAsset ?? '',
              ),
            ),
          ),
          bottomNavigationBar: PostDetailBottomBar(
            post: post,
            seller: author,
            trailing: post.isService ? purchaseTrailing : null,
          ),
          body: PostDetailBody(
            post: post,
            seller: author,
            images: images,
            onCommentsPressed:
                onCommentsPressed ??
                () => openPostCommentsSheet(
                  context,
                  postId: post.id,
                  backend: post.metadata['backend'] == true,
                ),
            onSharePressed:
                onSharePressed ??
                () => openPostShareSheet(
                  context,
                  postId: post.id,
                  postText: [
                    post.title,
                    post.caption,
                  ].where((text) => text.trim().isNotEmpty).join('\n\n'),
                ),
          ),
        ),
      ),
    );
    if (useExistingCubit) return content;
    return BlocProvider(
      create: (context) => PostDetailCubit(
        postId: post.id,
        likes: context.read<PostLikesCubit?>(),
        savedPosts: context.read<SavedPostsCubit?>(),
      ),
      child: content,
    );
  }

  /// The author as the feed already knows them, while the post loads.
  Widget _loadingHeader(PostItem post) {
    final author = SearchCatalog.sellerFor(post) ?? seller;
    return PostAuthorHeader(
      name: author == null
          ? ''
          : author.name.isEmpty
          ? author.username
          : author.name,
      location: shortPlaceName(author?.location ?? ''),
      avatarAsset: author?.avatarAsset ?? '',
    );
  }

  PreferredSizeWidget _postDetailAppBar(
    BuildContext context, {
    Widget? header,
  }) => AppBar(
    elevation: 0,
    toolbarHeight: PostAuthorHeader.height,
    automaticallyImplyLeading: false,
    titleSpacing: AppHeaderTitle.spacing,
    title: header,
    actions: [
      StaggeredEntrance(
        distance: 8,
        child: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const AppIcon(AppIcons.backRight, size: AppIcons.backSize),
          tooltip: PostDetailStrings.back,
        ),
      ),
    ],
  );
}
