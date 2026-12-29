import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/home_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/posts/presentation/widgets/media/post_media_view.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';
import 'package:hywork/shared/widgets/map_tiles/map_surface.dart';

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final address = post.details.address?.address.trim() ?? '';
    final rating = post.metadata['rating'];
    final category = post.isService
        ? AppStrings.services
        : HomeStrings.postCategory(post.category);
    final price = post.price.trim();

    Widget line(String text, TextStyle style, {int maxLines = 1}) => Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
      textDirection: typingDirectionOf(text),
      style: style.copyWith(height: 1.35),
    );
    final quiet = AppTextStyles.badgeLabel.copyWith(color: theme.hintColor);

    return MapSurface(
      radius: SearchLocationCardSkeleton.cardRadius,
      selected: selected,
      onTap: onTap,
      child: SizedBox(
        height: SearchLocationCardSkeleton.heightOf(context),
        child: Padding(
          padding: const EdgeInsets.all(SearchLocationCardSkeleton.cardPadding),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  SearchLocationCardSkeleton.imageRadius,
                ),
                child: SizedBox(
                  width: SearchLocationCardSkeleton.imageWidth,
                  height: double.infinity,
                  child: post.media.isNotEmpty
                      ? PostMediaView(
                          media: post.media.first,
                          preferThumbnail: true,
                        )
                      : ColoredBox(
                          color: colors.surfaceContainerHighest,
                          child: Center(
                            child: AppIcon(
                              AppIcons.image,
                              size: 26,
                              color: theme.hintColor,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        Expanded(child: line(category, quiet)),
                        if (rating is num && rating.isFinite && rating > 0)
                          _Rating(rating),
                      ],
                    ),
                    const SizedBox(height: 3),
                    line(
                      post.title,
                      AppTextStyles.postCardHeading.copyWith(
                        color: colors.onSurface,
                      ),
                      maxLines: 2,
                    ),
                    if (address.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          AppIcon(
                            AppIcons.location,
                            size: 15,
                            color: theme.hintColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(child: line(address, quiet)),
                        ],
                      ),
                    ],
                    const Spacer(),
                    if (price.isNotEmpty) _Price(price),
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

class _Price extends StatelessWidget {
  const _Price(this.price);

  final String price;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        text: AppStrings.groupedAmount(price),
        children: [
          TextSpan(
            text: ' ${AppStrings.toman}',
            style: AppTextStyles.badgeLabel.copyWith(
              color: theme.hintColor,
              fontWeight: AppTextStyles.regular,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      style: AppTextStyles.compactBodyBold.copyWith(
        color: theme.colorScheme.onSurface,
        height: 1.35,
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating(this.rating);

  final num rating;

  @override
  Widget build(BuildContext context) {
    final foreground = Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.persianDigits(
            rating.toStringAsFixed(rating % 1 == 0 ? 0 : 1),
          ),
          style: AppTextStyles.badgeLabel.copyWith(color: foreground),
        ),
        const SizedBox(width: 3),
        AppIcon(AppIcons.starFilled, size: 14, color: foreground),
      ],
    );
  }
}
