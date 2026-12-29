import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/animations/screen_entrance/screen_entrance.dart';
import 'package:hywork/core/animations/staggered_animation/staggered_animation.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/profile_screen_strings.dart';
import 'package:hywork/core/responsiveness/app_responsiveness/app_responsiveness.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_back_button/app_back_button.dart';
import 'package:hywork/shared/widgets/app_header_title/app_header_title.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';
import 'package:hywork/shared/widgets/calendar/app_calendar.dart';

import '../cubit/seller_profile_cubit.dart';
import '../widgets/account/profile_avatar.dart';
import '../widgets/account/profile_stats.dart';

/// Who another user is: their photo, numbers, whole bio and city. Opens from
/// the photo on their profile, where the bio is cut short.
class SellerAboutScreen extends StatelessWidget {
  const SellerAboutScreen({super.key});

  static Object avatarTag(String userId) => ('seller-avatar', userId);

  static Future<void> open(BuildContext context, SellerProfileCubit profile) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: profile,
            child: const SellerAboutScreen(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => ScreenEntrance(
    child: Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: AppHeaderTitle.spacing,
        title: const AppHeaderTitle(
          buttons: [],
          title: Text(
            ProfileScreenStrings.aboutAccount,
            style: AppTextStyles.pageTitle,
            textDirection: TextDirection.rtl,
          ),
        ),
        actions: const [AppBackButton()],
      ),
      body: SafeArea(
        child: BlocBuilder<SellerProfileCubit, SellerProfileState>(
          builder: (context, state) => _content(context, state),
        ),
      ),
    ),
  );

  Widget _content(BuildContext context, SellerProfileState state) {
    final profile = state.profile;
    if (profile == null) return const SizedBox.shrink();
    final seller = profile.seller;
    final muted = Theme.of(context).hintColor;
    final joined = profile.joinedAt;
    final details = [
      if (seller.location.isNotEmpty)
        (AppIcons.location, ProfileScreenStrings.city, seller.location),
      if (joined != null)
        (
          AppIcons.calendar,
          ProfileScreenStrings.memberSince,
          AppStrings.persianDigits(formatSolarDate(joined.toLocal())),
        ),
    ];
    return AppResponsiveBuilder(
      builder: (context, responsive) => SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.horizontalPadding,
          vertical: 16,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Hero(
                    tag: avatarTag(seller.id),
                    child: ProfileAvatar(size: 144, asset: seller.avatarAsset),
                  ),
                ),
                const SizedBox(height: 16),
                if (seller.name.isNotEmpty) ...[
                  Text(
                    seller.name,
                    textDirection: typingDirectionOf(seller.name),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.heading.copyWith(
                      fontWeight: AppTextStyles.bold,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  '@${seller.username}',
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(color: muted),
                ),
                const SizedBox(height: 20),
                StaggeredEntrance(
                  child: _Panel(
                    child: ProfileStats(
                      postCount:
                          (state.categories?.allCount ?? profile.postsCount)
                              ?.toString() ??
                          '—',
                      salesCount: state.salesCount?.toString() ?? '—',
                      customerCount: state.customersCount?.toString() ?? '—',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                StaggeredEntrance(
                  index: 1,
                  child: _Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          ProfileScreenStrings.bio,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: AppTextStyles.body.copyWith(
                            fontSize: 14,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (seller.bio.trim().isEmpty)
                          const Text(
                            ProfileScreenStrings.noBio,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: AppTextStyles.bio,
                          )
                        else
                          Text(
                            seller.bio.trim(),
                            textDirection: typingDirectionOf(seller.bio),
                            textAlign: TextAlign.right,
                            style: AppTextStyles.bio.copyWith(height: 1.8),
                          ),
                      ],
                    ),
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  StaggeredEntrance(
                    index: 2,
                    child: _Panel(
                      child: Column(
                        children: [
                          for (final (index, detail) in details.indexed) ...[
                            if (index > 0) const SizedBox(height: 16),
                            _Detail(
                              icon: detail.$1,
                              label: detail.$2,
                              value: detail.$3,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.label, required this.value});

  final String icon, label, value;

  @override
  Widget build(BuildContext context) => Row(
    textDirection: TextDirection.rtl,
    children: [
      AppIcon(icon, size: 22),
      const SizedBox(width: 10),
      Text(
        label,
        textDirection: TextDirection.rtl,
        style: AppTextStyles.body.copyWith(color: Theme.of(context).hintColor),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Text(
          value,
          textDirection: typingDirectionOf(value),
          textAlign: TextAlign.left,
          style: AppTextStyles.body,
        ),
      ),
    ],
  );
}
