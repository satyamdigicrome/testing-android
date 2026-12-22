import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';

import 'app_field_error.dart';
import 'typing_direction.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.textStyle,
    this.focusNode,
    this.title,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.textAlign = TextAlign.right,
    this.textDirection,
    this.decorationDirection,
    this.maxLines = 1,
    this.maxLength,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.autovalidateMode,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onTap,
    this.onSubmitted,
    this.onSaved,
    this.hasError = false,
  }) : assert(maxLines == null || maxLines > 0);

  final TextEditingController? controller;
  final TextStyle? textStyle;
  final FocusNode? focusNode;

  final String? title;

  final String? label;
  final String? hint;

  final Widget? prefixIcon;
  final Widget? suffixIcon;

  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextAlign textAlign;

  /// Retained for callers that specify input conventions. The visible caret
  /// stays at the left edge for both Persian and Latin entry.
  final TextDirection? textDirection;
  final TextDirection? decorationDirection;

  final int? maxLines;
  final int? maxLength;

  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;

  final AutovalidateMode? autovalidateMode;
  final List<TextInputFormatter>? inputFormatters;

  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final ValueChanged<String>? onSubmitted;
  final FormFieldSetter<String>? onSaved;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final heading = title ?? label;
    final field = _field(context);
    if (heading == null || heading.isEmpty) return field;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [AppFieldTitle(heading), field],
    );
  }

  Widget _field(BuildContext context) => TypingDirection(
    controller: controller,
    builder: (context, controller, direction) => ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Directionality(
        textDirection: decorationDirection ?? TextDirection.ltr,
        child: TextFormField(
          contextMenuBuilder: (context, editableTextState) =>
              AdaptiveTextSelectionToolbar.editableText(
                editableTextState: editableTextState,
              ),
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textAlign: textAlign,
          textDirection: TextDirection.rtl,
          maxLines: obscureText ? 1 : maxLines,
          maxLength: maxLength,
          obscureText: obscureText,
          enabled: enabled,
          readOnly: readOnly,
          autofocus: autofocus,
          autovalidateMode: autovalidateMode,
          inputFormatters: inputFormatters,
          validator: validator,
          errorBuilder: (_, message) => AppFieldError(message),
          onChanged: onChanged,
          onTap: onTap,
          onFieldSubmitted: onSubmitted,
          onSaved: onSaved,
          style: textStyle ?? Theme.of(context).textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            hintTextDirection: TextDirection.rtl,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            enabledBorder: hasError
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  )
                : null,
            focusedBorder: hasError
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  )
                : null,
          ),
        ),
      ),
    ),
  );
}
