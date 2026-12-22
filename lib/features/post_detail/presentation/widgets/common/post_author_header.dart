import 'package:hywork/features/posts/presentation/widgets/common/seller_avatar.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/post_detail_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// The post's author in the page's app bar: ⋮ at the far left, the name and
/// place on the right, then the avatar beside the back button.
class PostAuthorHeader extends StatelessWidget {
  const PostAuthorHeader({
    super.key,
    this.name = PostDetailStrings.authorName,
    this.location = PostDetailStrings.authorLocation,
    this.avatarAsset = '',
    this.onMorePressed,
    this.onProfilePressed,
  });

  /// The app bar's height with this header in it.
  static const height = 68.0;

  final String name;
  final String location;
  final String avatarAsset;
  final VoidCallback? onMorePressed, onProfilePressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        if (onMorePressed != null)
          IconButton(
            onPressed: onMorePressed,
            tooltip: PostDetailStrings.morePostOptions,
            icon: const AppIcon(AppIcons.more, size: 22),
          ),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Semantics(
              button: onProfilePressed != null,
              label: onProfilePressed == null
                  ? null
                  : PostDetailStrings.viewSellerProfile(name),
              child: InkWell(
                onTap: onProfilePressed,
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      name,
                      textDirection: typingDirectionOf(name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.authorName.copyWith(
                        fontWeight: AppTextStyles.bold,
                        height: 1.3,
                        color: colors.onSurface,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    if (location.isNotEmpty)
                      Text(
                        location,
                        textDirection: typingDirectionOf(location),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.badgeLabel.copyWith(
                          height: 1.4,
                          color: colors.onSurface.withValues(alpha: .45),
                        ),
                        textAlign: TextAlign.right,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 42,
          height: 42,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.authorOnline, width: 2),
          ),
          child: SellerAvatar(
            asset: avatarAsset,
            name: name,
            onPressed: onProfilePressed,
          ),
        ),
      ],
    );
  }
}
