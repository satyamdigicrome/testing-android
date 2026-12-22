import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        suffixIcon: const AppIcon(AppIcons.phone, size: 20),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 100,
          maxWidth: 120,
        ),
        prefixIcon: const Center(
          widthFactor: 1,
          child: Text(
            '+98',
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
          ),
        ),
      ),
    ),
  );
}
