import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';

class ProfileEditField extends StatelessWidget {
  const ProfileEditField({
    super.key,
    required this.label,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.textStyle = AppTextStyles.caption,
    this.controller,
    this.validator,
    this.enabled = true,
  });
  final String label;

  /// Placeholder inside the field; the title above always shows [label].
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final TextStyle textStyle;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title above the field (it used to be only a placeholder inside).
        AppFieldTitle(label),
        _field(context),
      ],
    ),
  );

  Widget _field(BuildContext context) => TextFormField(
    controller: controller,
    validator: validator,
    enabled: enabled,
    keyboardType: keyboardType,
    maxLines: maxLines,
    inputFormatters: [
      if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
    ],
    textDirection: keyboardType == TextInputType.emailAddress
        ? TextDirection.ltr
        : TextDirection.ltr,
    textAlign: TextAlign.right,
    style: textStyle,
    decoration: InputDecoration(
      hintText: hint,
      hintTextDirection: TextDirection.ltr,
      // Lighter than typed text so a placeholder never looks like a value.
      hintStyle: AppTextStyles.caption.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .4),
      ),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
      ),
    ),
  );
}
