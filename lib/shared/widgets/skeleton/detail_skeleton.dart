import 'package:flutter/material.dart';
import 'package:hywork/core/responsiveness/app_responsiveness/app_responsiveness.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/post_detail/presentation/widgets/post_image_carousel/post_image_carousel.dart';
import 'package:hywork/shared/models/post/post_item.dart';

import 'app_shimmer.dart';

class DetailsSkeleton extends StatelessWidget {
  const DetailsSkeleton({super.key, required this.post});

  final PostItem post;

  @override
  Widget build(BuildContext context) => AppResponsiveBuilder(
    builder: (context, responsive) {
      final scale = MediaQuery.textScalerOf(context);
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive.adaptive<double>(
              compact: 600,
              medium: 640,
              expanded: 720,
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (post.media.isNotEmpty || post.imageAsset.isNotEmpty)
                  PostImageCarousel(
                    media: post.media,
                    images: [post.imageAsset],
                    mediaFit: BoxFit.cover,
                    indicatorOnImage: true,
                  )
                else
                  const AppShimmer(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: AppSkeletonBox(height: double.infinity, radius: 0),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 76, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        post.title,
                        textAlign: TextAlign.right,
                        style: AppTextStyles.postPageTitle,
                      ),
                      if (post.price.isNotEmpty)
                        Text(post.price, textAlign: TextAlign.right),
                      const SizedBox(height: 16),
                      AppShimmer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            AppSkeletonBox(
                              height: scale.scale(12),
                              width: double.infinity,
                              radius: 3,
                            ),
                            const SizedBox(height: 8),
                            AppSkeletonBox(
                              height: scale.scale(12),
                              width: 180,
                              radius: 3,
                            ),
                            const SizedBox(height: 24),
                            AppSkeletonBox(
                              height: scale.scale(12),
                              width: 110,
                              radius: 3,
                            ),
                            const SizedBox(height: 12),
                            AppSkeletonBox(
                              height: scale.scale(12),
                              width: double.infinity,
                              radius: 3,
                            ),
                            const SizedBox(height: 10),
                            AppSkeletonBox(
                              height: scale.scale(12),
                              width: double.infinity,
                              radius: 3,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
