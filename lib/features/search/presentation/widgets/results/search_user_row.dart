import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';
import 'package:hywork/features/posts/presentation/widgets/common/seller_avatar.dart';

/// Accounts row matching the RTL reference:
/// [name + businessType] then circular avatar on the far right.
///
/// Subtitle is the backend `businessType` from profile creation — never the
/// username, and never a fabricated value when missing.
class SearchUserRow extends StatelessWidget {
  const SearchUserRow({super.key, required this.user, required this.onTap});

  final SearchUserHit user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final businessType = user.businessType?.trim() ?? '';
    final colors = Theme.of(context).colorScheme;
    final nameStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      fontSize: AppTextStyles.sellerName.fontSize,
      fontWeight: FontWeight.w600,
      height: 1.25,
    );
    final typeStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: colors.onSurface.withValues(alpha: .55),
      fontSize: (AppTextStyles.sellerName.fontSize ?? 16) * 0.7,
      height: 1.3,
    );

    return Material(
      color: colors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            textDirection: TextDirection.rtl,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SellerAvatar(
                asset: user.avatarUrl ?? '',
                name: user.name,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      user.name,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: nameStyle,
                    ),
                    if (businessType.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        businessType,
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: typeStyle,
                      ),
                    ],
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
