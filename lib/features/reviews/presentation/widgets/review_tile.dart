import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/review_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/reviews/domain/review.dart';
import 'package:hywork/features/reviews/presentation/widgets/review_stars.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.review,
    this.showPost = false,
    this.onReply,
    this.onEdit,
  });

  final Review review;
  final bool showPost;
  final VoidCallback? onReply;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(
      fontSize: 12,
      color: scheme.onSurface.withValues(alpha: .6),
    );
    final reply = review.sellerReply;
    final avatar = review.author.avatarUrl;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ReviewStars(rating: review.rating.toDouble(), size: 15),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      review.author.displayName,
                      style: AppTextStyles.bodyEmphasis,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: _date(review.createdAt),
                            style: AppTextStyles.latinDigits,
                          ),
                          if (review.editedAt != null)
                            const TextSpan(text: ' · ${ReviewStrings.edited}'),
                          if (review.verifiedPurchase)
                            const TextSpan(
                              text: ' · ${ReviewStrings.verifiedPurchase}',
                            ),
                        ],
                      ),
                      style: muted,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              CircleAvatar(
                radius: 18,
                backgroundColor: scheme.surfaceContainerHighest,
                backgroundImage: avatar == null ? null : NetworkImage(avatar),
                child: avatar == null
                    ? AppIcon(AppIcons.personOutline, color: scheme.outline)
                    : null,
              ),
            ],
          ),
          if (showPost && review.post != null) ...[
            const SizedBox(height: 8),
            Text(
              review.post!.title,
              style: muted.copyWith(fontSize: 13),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
          ],
          if (review.text != null) ...[
            const SizedBox(height: 8),
            Text(
              review.text!,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
          ],
          if (review.photos.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                reverse: true,
                itemCount: review.photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    review.photos[index],
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const SizedBox(width: 72, height: 72),
                  ),
                ),
              ),
            ),
          ],
          if (reply != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ReviewStrings.sellerReply,
                    style: AppTextStyles.bodyEmphasis.copyWith(fontSize: 13),
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reply.text,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
            ),
          ],
          if (onReply != null || onEdit != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onEdit != null)
                    TextButton(
                      onPressed: onEdit,
                      child: const Text(ReviewStrings.editReview),
                    ),
                  if (onReply != null)
                    TextButton(
                      onPressed: onReply,
                      child: Text(
                        reply == null
                            ? ReviewStrings.reply
                            : ReviewStrings.replyTitle,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _date(DateTime value) {
    final local = value.toLocal();
    return '${local.year}/${local.month.toString().padLeft(2, '0')}/${local.day.toString().padLeft(2, '0')}';
  }
}
