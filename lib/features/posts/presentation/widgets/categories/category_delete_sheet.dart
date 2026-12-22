import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/persian_feature/persian_feature.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/posts/domain/models/profile_category.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import '../../cubit/profile_categories_cubit.dart';
import 'category_sheet_actions.dart';

Future<void> showCategoryDelete(
  BuildContext context,
  ProfileCategory category,
) {
  final categories = context.read<ProfileCategoriesCubit>()..clearError();
  return showPostDialog<void>(
    context,
    BlocProvider.value(
      value: categories,
      child: PersianFeature(child: _CategoryDeleteSheet(category: category)),
    ),
  );
}

class _CategoryDeleteSheet extends StatelessWidget {
  const _CategoryDeleteSheet({required this.category});
  final ProfileCategory category;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ProfileCategoriesCubit, ProfileCategoriesState>(
        builder: (context, state) => PopScope(
          canPop: !state.saving,
          child: PostDialog(
            title: ProfilePostStrings.deleteTab,
            textDirection: TextDirection.rtl,
            actions: CategorySheetActions(
              saving: state.saving,
              destructive: true,
              submitLabel: ProfilePostStrings.delete,
              onSubmit: () async {
                final deleted = await context
                    .read<ProfileCategoriesCubit>()
                    .delete(category.id);
                if (context.mounted && deleted) Navigator.pop(context);
              },
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.destructive.withValues(alpha: .14),
                  ),
                  child: const AppIcon(
                    AppIcons.trash,
                    size: 28,
                    color: AppColors.destructive,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  ProfilePostStrings.deleteQuestion(
                    ProfilePostStrings.categoryName(category.id, category.name),
                  ),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.bodyBold.copyWith(height: 1.6),
                ),
                const SizedBox(height: 6),
                Text(
                  ProfilePostStrings.deleteHelp,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.label.copyWith(
                    height: 1.7,
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: .6),
                  ),
                ),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      state.error!,
                      style: AppTextStyles.label.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}
