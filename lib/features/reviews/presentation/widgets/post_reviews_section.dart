import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/review_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/reviews/data/api_reviews_repository.dart';
import 'package:hywork/features/reviews/domain/review.dart';
import 'package:hywork/features/reviews/presentation/pages/reviews_screen.dart';
import 'package:hywork/features/reviews/presentation/widgets/review_stars.dart';
import 'package:hywork/features/reviews/presentation/widgets/review_tile.dart';

class PostReviewsSection extends StatefulWidget {
  const PostReviewsSection({super.key, required this.postId});

  final String postId;

  @override
  State<PostReviewsSection> createState() => _PostReviewsSectionState();
}

class _PostReviewsSectionState extends State<PostReviewsSection> {
  ReviewsPage? _page;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final orders = context.read<ApiOrdersRepository?>();
    if (orders == null) return;
    try {
      final page = await ApiReviewsRepository.from(orders)
          .forPost(widget.postId);
      if (mounted) setState(() => _page = page);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    final summary = page?.summary;
    if (page == null || summary == null || summary.count == 0) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              TextButton(
                onPressed: () => ReviewsScreen.open(
                  context,
                  ReviewsScreen.post(postId: widget.postId),
                ),
                child: const Text(ReviewStrings.seeAll),
              ),
              const Spacer(),
              Text(
                ReviewStrings.count(summary.count),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.outline,
                ),
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(width: 8),
              ReviewStars(rating: summary.average, size: 14),
              const SizedBox(width: 6),
              Text(ReviewStrings.average(summary.average)),
              const SizedBox(width: 10),
              const Text(
                ReviewStrings.reviews,
                style: AppTextStyles.bodyEmphasis,
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
        ),
        for (final review in page.items.take(3)) ReviewTile(review: review),
      ],
    );
  }
}
