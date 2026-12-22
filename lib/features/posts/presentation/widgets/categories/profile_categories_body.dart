import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/posts/domain/models/profile_category.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/skeleton/app_shimmer.dart';

import '../../cubit/profile_categories_cubit.dart';
import 'profile_category_row.dart';

class ProfileCategoriesBody extends StatelessWidget {
  const ProfileCategoriesBody({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
    required this.onReorder,
  });

  static const _padding = EdgeInsets.fromLTRB(16, 4, 16, 24);

  final ProfileCategoriesState state;
  final VoidCallback onRetry;
  final ValueChanged<ProfileCategory> onSelect, onEdit, onDelete;
  final ReorderCallback onReorder;

  @override
  Widget build(BuildContext context) {
    if (state.loading && state.categories.isEmpty) {
      return AppShimmer(
        child: ListView.separated(
          padding: _padding,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 5,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, _) => const AppSkeletonBox(
            height: 70,
            width: double.infinity,
            radius: ProfileCategoryRow.radius,
          ),
        ),
      );
    }
    if (state.loadFailed) {
      return _CategoriesMessage(
        icon: AppIcons.folder,
        title: state.error ?? ProfilePostStrings.loadFailed,
        action: AppButton(
          label: ProfilePostStrings.retry,
          variant: AppButtonVariant.outlined,
          isExpanded: false,
          onPressed: onRetry,
        ),
      );
    }
    if (state.categories.isEmpty) {
      return const _CategoriesMessage(
        icon: AppIcons.folder,
        title: ProfilePostStrings.noTabsTitle,
        message: ProfilePostStrings.noTabsHelp,
      );
    }
    final canReorder = state.categories.length > 1;
    final enabled = !state.loading && !state.saving;
    return ReorderableListView.builder(
      padding: _padding,
      buildDefaultDragHandles: false,
      header: _header(context, canReorder),
      itemCount: state.categories.length,
      onReorderItem: onReorder,
      // The card itself lifts; Flutter's square shadow would show around it.
      proxyDecorator: (child, _, animation) => ScaleTransition(
        scale: Tween(
          begin: 1.0,
          end: 1.03,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: Material(
          color: AppColors.transparent,
          child: Stack(
            children: [
              child,
              // Sets it apart from the cards it passes over.
              Positioned.fill(
                bottom: 10,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        ProfileCategoryRow.radius,
                      ),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: .35),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      itemBuilder: (context, index) {
        final category = state.categories[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey(category.id),
          index: index,
          enabled: enabled && canReorder,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ProfileCategoryRow(
              category: category,
              index: index,
              selected: state.selectedId == category.id,
              enabled: !state.saving,
              canReorder: canReorder,
              onSelect: () => onSelect(category),
              onEdit: () => onEdit(category),
              onDelete: () => onDelete(category),
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, bool canReorder) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: .6);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            ProfilePostStrings.tabCount(state.categories.length),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.bodyBold,
          ),
          const SizedBox(height: 4),
          Text(
            canReorder
                ? ProfilePostStrings.tabsHelpReorder
                : ProfilePostStrings.tabsHelp,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.badgeLabel.copyWith(height: 1.6, color: muted),
          ),
        ],
      ),
    );
  }
}

class _CategoriesMessage extends StatelessWidget {
  const _CategoriesMessage({
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final String icon, title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 64),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surfaceContainerLow,
              ),
              child: AppIcon(icon, size: 34),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.bodyBold.copyWith(height: 1.6),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.label.copyWith(
                  height: 1.7,
                  color: colors.onSurface.withValues(alpha: .6),
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}
