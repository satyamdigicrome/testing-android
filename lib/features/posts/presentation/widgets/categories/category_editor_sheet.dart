import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/persian_feature/persian_feature.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/posts/domain/models/profile_category.dart';
import 'package:hywork/features/posts/domain/validation/profile_category_validator.dart';
import 'package:hywork/features/posts/presentation/cubit/profile_categories_cubit.dart';
import 'package:hywork/shared/widgets/app_textfield/app_field_error.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

import 'category_sheet_actions.dart';

Future<void> showCategoryEditor(
  BuildContext context, {
  ProfileCategory? category,
}) {
  final categories = context.read<ProfileCategoriesCubit>()..clearError();
  return showPostDialog<void>(
    context,
    BlocProvider.value(
      value: categories,
      child: PersianFeature(child: _CategoryEditorSheet(category: category)),
    ),
  );
}

class _CategoryEditorSheet extends StatefulWidget {
  const _CategoryEditorSheet({this.category});
  final ProfileCategory? category;
  @override
  State<_CategoryEditorSheet> createState() => _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends State<_CategoryEditorSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.category == null
        ? ''
        : ProfilePostStrings.categoryName(
            widget.category!.id,
            widget.category!.name,
          ),
  );
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<ProfileCategoriesCubit>();
    final saved = widget.category == null
        ? await cubit.create(_name.text)
        : await cubit.rename(widget.category!.id, _name.text);
    if (saved && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ProfileCategoriesCubit, ProfileCategoriesState>(
        builder: (context, state) => PopScope(
          canPop: !state.saving,
          child: PostDialog(
            title: widget.category == null
                ? ProfilePostStrings.addTab
                : ProfilePostStrings.editTab,
            textDirection: TextDirection.rtl,
            actions: CategorySheetActions(
              saving: state.saving,
              onSubmit: _save,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTitledField(
                      title: ProfilePostStrings.tabName,
                      direction: TextDirection.ltr,
                      child: TypingDirection(
                        controller: _name,
                        builder: (context, controller, direction) =>
                            TextFormField(
                              controller: controller,
                              autofocus: true,
                              enabled: !state.saving,
                              maxLength: ProfileCategoryValidator.maxLength,
                              textAlign: TextAlign.right,
                              decoration: InputDecoration(
                                hintText: ProfilePostStrings.tabNameHint,
                                hintTextDirection: TextDirection.rtl,
                              ),
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _save(),
                              errorBuilder: (_, message) =>
                                  AppFieldError(message),
                              validator: (value) {
                                return ProfileCategoryValidator.validateName(
                                  value ?? '',
                                  state.categories,
                                  excludingId: widget.category?.id,
                                );
                              },
                              textDirection: direction,
                            ),
                      ),
                    ),
                    if (state.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          state.error!,
                          style: AppTextStyles.inherit.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
