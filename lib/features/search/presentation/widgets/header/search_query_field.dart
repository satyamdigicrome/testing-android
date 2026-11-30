import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/search_strings.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/app_text_field.dart';

class SearchQueryField extends StatelessWidget {
  const SearchQueryField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSearch,
    required this.onTap,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSearch, onTap, onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
        color: theme.colorScheme.onSurface.withValues(alpha: .65),
        width: .7,
      ),
    );

    return Theme(
      data: theme.copyWith(
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          border: border,
          enabledBorder: border,
          focusedBorder: border,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
      child: AppTextField(
        controller: controller,
        focusNode: focusNode,
        hint: SearchStrings.hint,
        textAlign: TextAlign.right,
        textInputAction: TextInputAction.search,
        onTap: onTap,
        onChanged: onChanged,
        onSubmitted: (_) => onSearch(),
        prefixIcon: IconButton(
          tooltip: AppStrings.search,
          onPressed: onSearch,
          icon: const AppIcon(AppIcons.search, size: 19),
        ),
        // Always reserve the suffix slot; toggling null↔button mid-keystroke
        // rebuilds EditableText and freezes the IME.
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            final hasText = value.text.trim().isNotEmpty;
            return IgnorePointer(
              ignoring: !hasText,
              child: Opacity(
                opacity: hasText ? 1 : 0,
                child: IconButton(
                  tooltip: SearchStrings.clearQuery,
                  onPressed: onClear,
                  icon: const AppIcon(AppIcons.close, size: 16),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
