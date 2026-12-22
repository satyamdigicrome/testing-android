import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';
import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/features/create_post/models/post_draft.dart';
import 'package:hywork/features/create_post/cubit/create_post_cubit.dart';
import 'package:hywork/features/create_post/widgets/caption_editor/caption_editor.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';

import '../../helpers/post_editor_validation.dart';

class PostEditorBasicFields extends StatelessWidget {
  const PostEditorBasicFields({
    super.key,
    required this.captionController,
    this.backend = false,
  });
  final quill.QuillController captionController;
  final bool backend;
  @override
  Widget build(BuildContext context) {
    final editor = context.read<CreatePostCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IgnorePointer(
          ignoring: backend,
          child: AppTitledField(
            title: ProfilePostStrings.type,
            direction: TextDirection.rtl,
            child: DropdownButtonFormField<CreatePostType>(
              icon: const AppIcon(AppIcons.chevronDown, size: 18),
              initialValue: editor.state.postType,
              decoration: const InputDecoration(
                hintText: ProfilePostStrings.typeHint,
              ),
              items: const [
                DropdownMenuItem(
                  value: CreatePostType.product,
                  child: Text(
                    ProfilePostStrings.product,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                  ),
                ),
                DropdownMenuItem(
                  value: CreatePostType.services,
                  child: Text(
                    ProfilePostStrings.service,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null && !backend) editor.selectPostType(value);
              },
              alignment: Alignment.centerRight,
            ),
          ),
        ),
        const SizedBox(height: 16),
        AppTitledField(
          title: ProfilePostStrings.title,
          direction: TextDirection.rtl,
          child: TypingDirection(
            initialText: editor.state.title,
            builder: (context, controller, direction) => TextFormField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: ProfilePostStrings.titleHint,
              ),
              validator: PostEditorValidation.requiredText,
              onChanged: editor.updateTitle,
              textAlign: TextAlign.right,
              textDirection: direction,
            ),
          ),
        ),
        const SizedBox(height: 16),
        FormField<String>(
          validator: (_) => PostEditorValidation.requiredText(
            captionController.document.toPlainText(),
          ),
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppFieldTitle(ProfilePostStrings.caption),
              CaptionEditor(controller: captionController),
              if (field.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    field.errorText!,
                    style: AppTextStyles.inherit.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textDirection: typingDirectionOf(field.errorText!),
                    textAlign: TextAlign.right,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
