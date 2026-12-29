import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';

class WalletTextField extends StatelessWidget {
  const WalletTextField({
    super.key,
    this.controller,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.keyboardType = TextInputType.number,
  });
  final TextEditingController? controller;
  final String? hint;
  final Widget? prefixIcon, suffixIcon;
  final ValueChanged<String>? onChanged;
  final TextInputType keyboardType;
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      style: AppTextStyles.label,
      decoration: InputDecoration(
        hintText: hint == null ? null : AppStrings.persianDigits(hint!),
        hintTextDirection: TextDirection.rtl,
        hintStyle: AppTextStyles.helper.copyWith(
          color: Theme.of(context).hintColor,
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        prefixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 40,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 40,
        ),
      ),
    );
  }
}
