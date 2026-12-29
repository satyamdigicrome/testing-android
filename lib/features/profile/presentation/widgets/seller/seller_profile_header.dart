import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/profile_screen_strings.dart';

import '../../../domain/public_user_profile.dart';
import '../../pages/seller_about_screen.dart';

import '../account/profile_avatar.dart';
import '../account/profile_identity.dart';
import '../account/profile_stats.dart';

class SellerProfileHeader extends StatelessWidget {
  const SellerProfileHeader({
    super.key,
    required this.profile,
    this.avatarSize = 104,
    this.postCount,
    this.salesCount,
    this.customersCount,
    this.onAboutTap,
  });

  final PublicUserProfile profile;
  final double avatarSize;
  final int? postCount, salesCount, customersCount;

  /// Opens the page with the whole bio.
  final VoidCallback? onAboutTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: ProfileStats(
              postCount: (postCount ?? profile.postsCount)?.toString() ?? '—',
              salesCount: (salesCount ?? profile.salesCount)?.toString() ?? '—',
              customerCount:
                  (customersCount ?? profile.customersCount)?.toString() ?? '—',
            ),
          ),
          const SizedBox(width: ProfileStats.avatarGap),
          Semantics(
            button: onAboutTap != null,
            label: ProfileScreenStrings.aboutAccount,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAboutTap,
              child: Hero(
                tag: SellerAboutScreen.avatarTag(profile.seller.id),
                child: ProfileAvatar(
                  size: avatarSize,
                  asset: profile.seller.avatarAsset,
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ProfileIdentity(
        name: profile.seller.name.isEmpty
            ? profile.seller.username
            : profile.seller.name,
        category: '@${profile.seller.username}',
        bio: profile.seller.bio,
        location: profile.seller.location,
        onBioTap: onAboutTap,
      ),
    ],
  );
}
