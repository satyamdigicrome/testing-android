import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/posts/presentation/widgets/media/post_media_view.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import 'search_location_skeleton.dart';

class SearchLocationResultCard extends StatelessWidget {
  const SearchLocationResultCard({
    super.key,
    required this.post,
    required this.selected,
    required this.onTap,
  });

  final PostItem post;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final address = post.details.address?.address.trim() ?? '';
    final rating = post.metadata['rating'];
    final ratingText = rating is num && rating.isFinite
        ? rating.toStringAsFixed(rating % 1 == 0 ? 0 : 1)
        : null;
    final category = post.isService
        ? AppStrings.services
        : AppStrings.postCategory(post.category);
    final price = post.price.trim();

    return Material(
      color: colors.inverseSurface,
      elevation: selected ? 4 : 0,
      shadowColor: colors.shadow.withValues(alpha: .35),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: SearchLocationCardSkeleton.cardHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: selected
                ? Border.all(color: colors.primary, width: 1.5)
                : null,
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: SearchLocationCardSkeleton.imageWidth,
                  height: double.infinity,
                  child: post.media.isNotEmpty
                      ? PostMediaView(
                          media: post.media.first,
                          preferThumbnail: true,
                        )
                      : ColoredBox(
                          color: colors.onInverseSurface.withValues(alpha: .12),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      post.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.sellerName.copyWith(
                        color: colors.onInverseSurface,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.helper.copyWith(
                        color: colors.onInverseSurface.withValues(alpha: .65),
                      ),
                    ),
                    if (address.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: AppTextStyles.metadata.copyWith(
                          color: colors.onInverseSurface.withValues(alpha: .55),
                        ),
                      ),
                    ],
                    const Spacer(),
                    Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        if (price.isNotEmpty)
                          Flexible(
                            child: Text(
                              '$price ${AppStrings.toman}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: AppTextStyles.badgeSmall.copyWith(
                                color: colors.onInverseSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        if (ratingText != null) ...[
                          const SizedBox(width: 8),
                          AppIcon(
                            AppIcons.starFilled,
                            size: 14,
                            color: colors.onInverseSurface.withValues(
                              alpha: .75,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            ratingText,
                            style: AppTextStyles.metadata.copyWith(
                              color: colors.onInverseSurface.withValues(
                                alpha: .75,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
