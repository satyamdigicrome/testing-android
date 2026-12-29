import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// A field that shows what was chosen and opens the choices in a bottom sheet.
class PostSheetField<T> extends FormField<T> {
  PostSheetField({
    super.key,
    super.initialValue,
    super.enabled,
    required String hint,
    required String Function(T value) label,
    required Future<T?> Function(BuildContext context, T? value) choose,
    required ValueChanged<T> onChanged,
    bool hasError = false,
  }) : super(
         builder: (state) {
           final theme = Theme.of(state.context);
           final error = theme.colorScheme.error;
           final value = state.value;
           final text = value == null ? null : label(value);
           Future<void> open() async {
             final chosen = await choose(state.context, state.value);
             if (chosen == null || !state.mounted) return;
             state.didChange(chosen);
             onChanged(chosen);
           }

           return Semantics(
             button: true,
             enabled: enabled,
             child: InkWell(
               borderRadius: AppTheme.fieldBorderRadius,
               onTap: enabled ? open : null,
               child: Directionality(
                 textDirection: TextDirection.rtl,
                 child: InputDecorator(
                   baseStyle: theme.textTheme.bodyMedium,
                   isEmpty: text == null,
                   decoration: InputDecoration(
                     hintText: hint,
                     hintTextDirection: typingDirectionOf(hint),
                     enabledBorder: hasError
                         ? AppTheme.fieldBorder(error)
                         : null,
                     suffixIcon: const Center(
                       widthFactor: 1,
                       heightFactor: 1,
                       child: AppIcon(AppIcons.back, size: 18),
                     ),
                   ),
                   child: text == null
                       ? null
                       : Text(
                           text,
                           maxLines: 1,
                           overflow: TextOverflow.ellipsis,
                           textAlign: TextAlign.right,
                           textDirection: typingDirectionOf(text),
                           style: theme.textTheme.bodyMedium,
                         ),
                 ),
               ),
             ),
           );
         },
       );

  /// Opens [values] as a list with a tick at the chosen one.
  static Future<T?> Function(BuildContext context, T? value) list<T>({
    required String title,
    required List<T> values,
    required String Function(T value) label,
  }) =>
      (context, value) => showPostDialog<T>(
        context,
        PostChoiceDialog<T>(
          title: title,
          values: values,
          label: label,
          selected: value,
        ),
      );
}
