import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';
import 'package:hywork/features/search/presentation/helpers/format_compact_count.dart';

/// Tags row: `#` on the far right, tag name + optional post count to its left.
class SearchTagRow extends StatelessWidget {
  const SearchTagRow({super.key, required this.hit, required this.onTap});

  final SearchTagHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = hit.tag.startsWith('#') ? hit.tag.substring(1) : hit.tag;
    final count = hit.postCount;
    final nameStyle = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w600, height: 1.25);
    final countStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: colors.onSurface.withValues(alpha: .55),
      fontSize: (AppTextStyles.sellerName.fontSize ?? 16) * 0.7,
      height: 1.3,
    );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '#',
              style: nameStyle?.copyWith(
                fontSize: (nameStyle.fontSize ?? 16) + 2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    label,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: nameStyle,
                  ),
                  if (count != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      formatCompactCount(count),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: countStyle,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
