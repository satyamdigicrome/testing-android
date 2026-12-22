import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/localization/strings/location_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/widgets/address_dialog/map_lookup_error.dart';
import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class LocationLabelCard extends StatelessWidget {
  const LocationLabelCard({
    super.key,
    required this.label,
    required this.labelFocus,
    required this.address,
    required this.findingAddress,
    required this.onAddressChanged,
    required this.onSave,
    this.error,
    this.onRetry,
  });

  final TextEditingController label, address;
  final FocusNode labelFocus;
  final bool findingAddress;
  final String? error;
  final VoidCallback? onRetry;
  final VoidCallback onAddressChanged, onSave;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: Theme.of(context).colorScheme.outline),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: AppFieldTitle(LocationStrings.label),
        ),
        _CardField(
          controller: label,
          focusNode: labelFocus,
          hint: LocationStrings.labelHint,
          onSubmitted: onSave,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Divider(height: 1, thickness: .5),
        ),
        Row(
          children: [
            IconButton(
              tooltip: LocationStrings.add,
              onPressed: findingAddress ? null : onSave,
              icon: const AppIcon(AppIcons.add, size: 22),
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            ),
            Expanded(
              child: _CardField(
                controller: address,
                hint: findingAddress
                    ? CreatePostStrings.findingAddress
                    : LocationStrings.addressHint,
                maxLines: 3,
                onChanged: onAddressChanged,
              ),
            ),
            const AppIcon(AppIcons.location, size: 20),
            const SizedBox(width: 6),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 8, 8),
            child: MapLookupError(message: error!, onRetry: onRetry),
          ),
      ],
    ),
  );
}

class _CardField extends StatelessWidget {
  const _CardField({
    required this.controller,
    required this.hint,
    this.focusNode,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final int maxLines;
  final VoidCallback? onChanged, onSubmitted;

  @override
  Widget build(BuildContext context) => TypingDirection(
    controller: controller,
    builder: (context, controller, direction) => TextField(
      controller: controller,
      focusNode: focusNode,
      textAlign: TextAlign.right,
      textDirection: direction,
      style: AppTextStyles.label,
      minLines: 1,
      maxLines: maxLines,
      textInputAction: TextInputAction.done,
      onChanged: onChanged == null ? null : (_) => onChanged!(),
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      decoration: InputDecoration(
        hintText: hint,
        hintTextDirection: TextDirection.rtl,
        hintStyle: AppTextStyles.label.copyWith(
          color: Theme.of(context).hintColor,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      ),
    ),
  );
}
