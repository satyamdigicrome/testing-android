import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/posts/domain/models/profile_category.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// One category as a card: its icon, name and number of posts on the right,
/// then edit, delete and the drag handle on the left.
class ProfileCategoryRow extends StatelessWidget {
  const ProfileCategoryRow({
    super.key,
    required this.category,
    required this.index,
    required this.selected,
    required this.enabled,
    required this.canReorder,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  static const radius = 18.0;

  final ProfileCategory category;
  final int index;
  final bool selected, enabled, canReorder;
  final VoidCallback onSelect, onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final name = ProfilePostStrings.categoryName(category.id, category.name);
    final posts = category.postsCount;
    return Semantics(
      selected: selected,
      child: Material(
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(
            color: selected ? colors.onSurface : AppColors.transparent,
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onSelect : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 12, 12, 12),
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                if (canReorder)
                  ReorderableDragStartListener(
                    index: index,
                    enabled: enabled,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 12,
                      ),
                      child: AppIcon(
                        AppIcons.dragHandle,
                        size: 20,
                        color: colors.onSurface.withValues(alpha: .4),
                        semanticLabel: ProfilePostStrings.moveTab,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 4),
                _action(
                  icon: AppIcons.trash,
                  label: ProfilePostStrings.deleteTab,
                  onPressed: onDelete,
                  color: AppColors.destructive,
                ),
                _action(
                  icon: AppIcons.edit,
                  label: ProfilePostStrings.editTab,
                  onPressed: onEdit,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        textDirection: typingDirectionOf(name),
                        style: AppTextStyles.bodyEmphasis.copyWith(
                          height: 1.35,
                        ),
                      ),
                      if (posts != null)
                        Text(
                          ProfilePostStrings.tabPosts(posts),
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: AppTextStyles.badgeLabel.copyWith(
                            height: 1.5,
                            color: colors.onSurface.withValues(alpha: .55),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.primary
                        : colors.onSurface.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: AppIcon(
                    selected ? AppIcons.check : AppIcons.folder,
                    size: 21,
                    color: selected ? colors.onPrimary : colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _action({
    required String icon,
    required String label,
    required VoidCallback onPressed,
    Color? color,
  }) => IconButton(
    tooltip: label,
    onPressed: enabled ? onPressed : null,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 38, height: 44),
    style: IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: AppIcon(icon, size: 20, color: color),
  );
}
