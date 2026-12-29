import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/search_strings.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';
import 'package:hywork/features/profile/domain/public_user_profile.dart';
import 'package:hywork/features/profile/presentation/helpers/open_account_profile.dart';
import 'package:hywork/features/profile/presentation/pages/seller_profile_screen.dart';
import 'package:hywork/features/profile_settings/presentation/cubit/user_profile_cubit.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

void openSearchUser(
  BuildContext context,
  SearchUserHit user, {
  void Function(PostItem post, PostSeller seller)? onPostSelected,
}) {
  final username = PublicUserProfile.normalizeUsername(user.username ?? '');
  if (username == null) {
    AppToast.warning(context, SearchStrings.profileUnavailable);
    return;
  }

  final session = context.read<SessionCubit?>()?.state;
  final accountId = session == null
      ? context.read<UserProfileCubit?>()?.state.profile.id
      : session.status == SessionStatus.authenticated
      ? session.userId
      : null;
  final openOwn = AccountProfileNavigation.maybeOf(context);
  final sourceRoute = ModalRoute.of(context);

  void goOwn() {
    if (!context.mounted) return;
    if (sourceRoute != null) {
      Navigator.of(context).popUntil((route) => route == sourceRoute);
    }
    if (openOwn != null) {
      openOwn();
    } else {
      openAccountProfile(context);
    }
  }

  if (accountId != null && accountId.isNotEmpty && accountId == user.id) {
    goOwn();
    return;
  }

  Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => SellerProfileScreen(
        username: username,
        expectedUserId: user.id,
        onOwnProfilePressed: goOwn,
        onPostSelected: onPostSelected,
      ),
    ),
  );
}
