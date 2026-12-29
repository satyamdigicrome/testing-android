import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/features/posts/domain/models/profile_category.dart';
import 'package:hywork/features/posts/presentation/cubit/profile_categories_cubit.dart';
import 'package:hywork/features/posts/presentation/pages/profile_categories_screen.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import 'profile_category_chip.dart';

/// The categories of a profile in one rounded bar, read from the right.
///
/// The bar fills the width inside [padding]. When the categories need more
/// room it runs off the left edge of the screen and can be swiped, so give it
/// the full width and leave the margins to [padding].
class ProfileCategoryChips extends StatelessWidget {
  const ProfileCategoryChips({
    super.key,
    this.padding = 0,
    this.onCategoryChanged,
    this.onAddPressed,
  }) : _publicCategories = null,
       _publicSelectedId = null,
       _onPublicSelect = null;

  /// Someone else's categories: without the button to manage them.
  const ProfileCategoryChips.readOnly({
    super.key,
    this.padding = 0,
    required ProfileCategoryList categories,
    String? selectedId,
    ValueChanged<String?>? onSelect,
  }) : _publicCategories = categories,
       _publicSelectedId = selectedId,
       _onPublicSelect = onSelect,
       onCategoryChanged = null,
       onAddPressed = null;

  final double padding;
  final ProfileCategoryList? _publicCategories;
  final String? _publicSelectedId;
  final ValueChanged<String?>? _onPublicSelect;
  final ValueChanged<String>? onCategoryChanged;
  final VoidCallback? onAddPressed;

  @override
  Widget build(BuildContext context) {
    final publicCategories = _publicCategories;
    if (publicCategories != null) {
      return _bar(
        context,
        publicCategories.items,
        publicCategories.allCount,
        selectedId: _publicSelectedId,
        onSelect: _onPublicSelect,
      );
    }
    return BlocBuilder<ProfileCategoriesCubit, ProfileCategoriesState>(
      builder: (context, state) => _bar(
        context,
        state.categories,
        state.allCount,
        selectedId: state.selectedId,
        onSelect: (id) {
          context.read<ProfileCategoriesCubit>().select(id);
          onCategoryChanged?.call(id ?? '');
        },
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    List<ProfileCategory> categories,
    int? allCount, {
    String? selectedId,
    ValueChanged<String?>? onSelect,
  }) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        shape: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: math.max(0, constraints.maxWidth - padding * 2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              textDirection: TextDirection.rtl,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_publicCategories == null)
                  IconButton(
                    tooltip: ProfilePostStrings.manageTabs,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed:
                        onAddPressed ??
                        () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ProfileCategoriesScreen(),
                          ),
                        ),
                    icon: const AppIcon(AppIcons.add, size: 24),
                  ),
                for (final category in [null, ...categories])
                  ProfileCategoryChip(
                    key: ValueKey(category?.id),
                    count: category == null ? allCount : category.postsCount,
                    label: category == null
                        ? ProfilePostStrings.all
                        : ProfilePostStrings.categoryName(
                            category.id,
                            category.name,
                          ),
                    isSelected: selectedId == category?.id,
                    onTap: onSelect == null
                        ? null
                        : () => onSelect(category?.id),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
