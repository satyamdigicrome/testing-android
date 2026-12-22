import 'package:hywork/shared/widgets/app_back_button/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/persian_feature/persian_feature.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/features/posts/domain/models/profile_category.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_header_title/app_header_title.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import '../cubit/profile_categories_cubit.dart';
import '../widgets/categories/category_delete_sheet.dart';
import '../widgets/categories/category_editor_sheet.dart';
import '../widgets/categories/profile_categories_body.dart';

class ProfileCategoriesScreen extends StatelessWidget {
  const ProfileCategoriesScreen({
    super.key,
    this.selectedCategoryId,
    this.onCategorySelected,
  });
  final String? selectedCategoryId;
  final ValueChanged<ProfileCategory>? onCategorySelected;

  Future<void> _reorder(
    BuildContext context,
    int oldIndex,
    int newIndex,
  ) async {
    final cubit = context.read<ProfileCategoriesCubit>();
    if (cubit.state.saving || cubit.state.loading) return;
    final ids = cubit.state.categories.map((category) => category.id).toList();
    ids.insert(newIndex, ids.removeAt(oldIndex));
    final saved = await cubit.reorder(ids);
    if (!context.mounted || cubit.isClosed || saved) return;
    final error = cubit.state.error;
    if (error != null) AppToast.error(context, error);
  }

  @override
  Widget build(BuildContext context) => PersianFeature(
    child: BlocBuilder<ProfileCategoriesCubit, ProfileCategoriesState>(
      builder: (context, state) {
        final categories = context.read<ProfileCategoriesCubit>();
        final colors = Theme.of(context).colorScheme;
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            titleSpacing: AppHeaderTitle.spacing,
            title: const AppHeaderTitle(
              buttons: [],
              title: Text(
                ProfilePostStrings.tabs,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
              ),
            ),
            actions: const [AppBackButton()],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ProfileCategoriesBody(
                state: onCategorySelected == null
                    ? state
                    : state.copyWith(
                        selectedId: selectedCategoryId,
                        clearSelection: selectedCategoryId == null,
                      ),
                onRetry: categories.load,
                onSelect:
                    onCategorySelected ??
                    (category) => categories.select(category.id),
                onEdit: (category) =>
                    showCategoryEditor(context, category: category),
                onDelete: (category) => showCategoryDelete(context, category),
                onReorder: (oldIndex, newIndex) =>
                    _reorder(context, oldIndex, newIndex),
              ),
            ),
          ),
          bottomNavigationBar: state.loadFailed
              ? null
              : SafeArea(
                  top: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: AppButton(
                          key: const ValueKey('add-category'),
                          label: ProfilePostStrings.addTab,
                          icon: AppIcon(
                            AppIcons.add,
                            size: 20,
                            color: colors.onPrimary,
                          ),
                          onPressed: state.loading || state.saving
                              ? null
                              : () => showCategoryEditor(context),
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    ),
  );
}
