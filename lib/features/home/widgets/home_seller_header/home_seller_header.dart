import 'package:hywork/shared/models/post/post_attributes.dart';
import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/posts/presentation/widgets/common/seller_avatar.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class HomeSellerHeader extends StatelessWidget {
  const HomeSellerHeader({
    super.key,
    required this.seller,
    required this.onPressed,
    this.onMorePressed,
  });

  final PostSeller seller;
  final VoidCallback onPressed;
  final VoidCallback? onMorePressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(onMorePressed == null ? 16 : 4, 12, 16, 12),
    child: Row(
      textDirection: TextDirection.ltr,
      children: [
        if (onMorePressed != null) ...[
          IconButton(
            tooltip: AppStrings.moreOptions,
            onPressed: onMorePressed,
            icon: const AppIcon(AppIcons.more, size: 24),
          ),
          const SizedBox(width: 4),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                seller.name,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: AppTextStyles.sellerName.fontSize,
                  fontWeight: AppTextStyles.sellerName.fontWeight,
                ),
              ),
              if (seller.location.isNotEmpty)
                Text(
                  shortPlaceName(seller.location),
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: AppTextStyles.labelMedium.fontSize,
                    fontWeight: AppTextStyles.labelMedium.fontWeight,
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: .35),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SellerAvatar(
          asset: seller.avatarAsset,
          name: seller.name,
          onPressed: onPressed,
        ),
      ],
    ),
  );
}
