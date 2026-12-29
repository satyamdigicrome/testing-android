import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/login/widgets/auth_screen_layout/auth_field_fill.dart';
import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';
import 'package:hywork/core/localization/strings/auth_strings.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/app_field_error.dart';

class LoginPhoneField extends StatelessWidget {
  const LoginPhoneField({
    super.key,
    required this.controller,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) => AppTitledField(
    title: AuthStrings.mobile,
    direction: TextDirection.ltr,
    child: TextFormField(
      controller: controller,
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.telephoneNumberNational],
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩]')),
      ],
      validator: (value) => value == null || value.trim().isEmpty
          ? AuthStrings.phoneRequired
          : null,
      errorBuilder: (_, message) => AppFieldError(message),
      onFieldSubmitted: (_) => onSubmitted(),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      decoration: InputDecoration(
        hintText: AuthStrings.mobileHint,
        hintTextDirection: TextDirection.rtl,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        filled: true,
        fillColor: AuthFieldFill.color,
        suffixIcon: const Center(
          widthFactor: 1,
          heightFactor: 1,
          child: AppIcon(AppIcons.phone, size: 20),
        ),
        prefixIcon: const _CountryCode(),
      ),
    ),
  );
}

/// Iran's country code, with a line between it and the number.
class _CountryCode extends StatelessWidget {
  const _CountryCode();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(left: 18, right: 12),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      children: [
        Text(
          '+98',
          textDirection: TextDirection.ltr,
          style: AppTextStyles.bodyEmphasis,
        ),
        SizedBox(width: 14),
        SizedBox(
          width: 1,
          height: 24,
          child: ColoredBox(color: AppColors.walletPanelEdge),
        ),
      ],
    ),
  );
}
