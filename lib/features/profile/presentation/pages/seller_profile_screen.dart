import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/animations/screen_entrance/screen_entrance.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/core/localization/strings/profile_screen_strings.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/features/profile_settings/presentation/cubit/user_profile_cubit.dart';
import 'package:hywork/features/profile_settings/presentation/widgets/common/settings_empty_state.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/widgets/app_header_title/app_header_title.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/skeleton/profile_skeleton.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/features/home/utils/home_post_navigation.dart';

import '../../data/api_public_profile_repository.dart';
import '../../domain/public_user_profile.dart';
import '../cubit/seller_profile_cubit.dart';
import '../helpers/show_seller_moderation_actions.dart';
import '../widgets/seller/seller_profile_content.dart';
import 'seller_about_screen.dart';

class SellerProfileScreen extends StatelessWidget {
  const SellerProfileScreen({
    super.key,
    required this.username,
    this.expectedUserId,
    this.onOwnProfilePressed,
    this.onPostSelected,
  });
  final String username;
  final String? expectedUserId;
  final VoidCallback? onOwnProfilePressed;

  /// Opens a post in place of the usual page, as when picking team members.
  final void Function(PostItem post, PostSeller seller)? onPostSelected;

  bool _isOwn(BuildContext context, PublicUserProfile profile) {
    final session = context.read<SessionCubit?>()?.state;
    final id = session == null
        ? context.read<UserProfileCubit?>()?.state.profile.id
        : session.status == SessionStatus.authenticated
        ? session.userId
        : null;
    return profile.isMe == true ||
        (id != null && id.isNotEmpty && id == profile.seller.id);
  }

  Widget _screen(
    BuildContext context,
    SellerProfileState state, {
    VoidCallback? retry,
    VoidCallback? follow,
    SellerProfileCubit? cubit,
  }) {
    final profile = state.profile;
    return ScreenEntrance(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: AppHeaderTitle.spacing,
          title: AppHeaderTitle(
            buttons: [
              if (profile != null &&
                  !_isOwn(context, profile) &&
                  context.read<SessionCubit?>()?.state.status ==
                      SessionStatus.authenticated)
                IconButton(
                  tooltip: ProfileScreenStrings.moreOptions,
                  onPressed: state.blocking
                      ? null
                      : () => showSellerModerationActions(context),
                  icon: const AppIcon(AppIcons.more, size: 24),
                ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: ProfileScreenStrings.back,
              onPressed: () => Navigator.of(context).pop(),
              icon: const AppIcon(AppIcons.backRight, size: AppIcons.backSize),
            ),
          ],
          centerTitle: false,
        ),
        body: SafeArea(
          child: state.loading && profile == null
              ? const SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: ProfileSkeleton(seller: true),
                  ),
                )
              : profile == null
              ? SettingsEmptyState(
                  title: ProfilePostStrings.publicProfile,
                  message: state.error ?? ProfilePostStrings.publicUnavailable,
                  icon: AppIcons.profile,
                  onRetry: state.canRetry ? retry : null,
                )
              : NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification.metrics.axis == Axis.vertical &&
                        (notification is ScrollUpdateNotification ||
                            notification is OverscrollNotification) &&
                        notification.metrics.extentAfter < 200 &&
                        !state.posts.error) {
                      cubit?.loadPosts(next: true);
                    }
                    return false;
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SellerProfileContent(
                      profile: profile,
                      salesCount: state.salesCount,
                      customersCount: state.customersCount,
                      onAboutTap: cubit == null
                          ? null
                          : () => SellerAboutScreen.open(context, cubit),
                      onFollow: state.blocking ? null : follow,
                      following: state.following || state.blocking,
                      posts: state.posts,
                      selectedCategoryId: state.selectedCategoryId,
                      onCategorySelected: cubit?.selectCategory,
                      onPostTap: (post) => onPostSelected == null
                          ? openHomePost(context, post, profile.seller)
                          : onPostSelected!(post, profile.seller),
                      onRetryPosts: () => cubit?.loadPosts(
                        next:
                            state.posts.page > 0 && !state.posts.failedRefresh,
                      ),
                      categories: state.categories,
                      categoryMessage: state.categoriesLoading
                          ? ProfilePostStrings.publicCategoriesLoading
                          : state.categoriesError,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (PublicUserProfile.normalizeUsername(username) == null) {
      return _screen(
        context,
        const SellerProfileState(
          error: ProfilePostStrings.publicIdentityMissing,
          canRetry: false,
        ),
      );
    }
    return BlocProvider(
      key: ValueKey((username, expectedUserId)),
      create: (context) =>
          SellerProfileCubit(context.read<ApiPublicProfileRepository>())
            ..load(username, expectedUserId: expectedUserId),
      child: Builder(
        builder: (context) {
          final cubit = context.read<SellerProfileCubit>();
          Widget view = BlocConsumer<SellerProfileCubit, SellerProfileState>(
            listenWhen: (previous, current) =>
                previous.profile != current.profile ||
                previous.followError != current.followError,
            listener: (context, state) {
              if (state.followError != null) {
                AppToast.error(context, state.followError!);
              }
              final profile = state.profile;
              if (profile != null && _isOwn(context, profile)) {
                onOwnProfilePressed?.call();
              }
            },
            builder: (context, state) => _screen(
              context,
              state,
              retry: () => cubit.load(username, expectedUserId: expectedUserId),
              follow: () {
                final session = context.read<SessionCubit?>();
                final initial = session?.state;
                bool current() =>
                    session != null &&
                    !session.isClosed &&
                    session.state.status == SessionStatus.authenticated &&
                    !session.state.isLoggingOut &&
                    !session.state.logoutCleanupRequired &&
                    session.state.userId == initial?.userId &&
                    session.state.accountRevision == initial?.accountRevision;
                if (cubit.state.profile?.isFollowing == true) {
                  cubit.unfollow(
                    accountId: initial?.userId,
                    isCurrentAccount: current,
                  );
                } else {
                  cubit.follow(
                    accountId: initial?.userId,
                    isCurrentAccount: current,
                  );
                }
              },
              cubit: cubit,
            ),
          );
          final session = context.read<SessionCubit?>();
          if (session != null) {
            view = BlocListener<SessionCubit, SessionState>(
              bloc: session,
              listenWhen: (previous, current) =>
                  previous.userId != current.userId ||
                  previous.accountRevision != current.accountRevision,
              listener: (_, _) => cubit.invalidate(),
              child: view,
            );
          }
          return view;
        },
      ),
    );
  }
}
