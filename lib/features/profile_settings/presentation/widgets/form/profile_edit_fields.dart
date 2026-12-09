import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/profile_edit_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/profile_settings/domain/profile_limits.dart';

import 'profile_birth_field.dart';
import 'profile_edit_field.dart';
import 'profile_gender_field.dart';

class ProfileEditFields extends StatelessWidget {
  const ProfileEditFields({
    super.key,
    this.controllers = const {},
    this.birthDate,
    this.onBirthDateChanged,
    this.enabled = true,
  });

  final Map<String, TextEditingController> controllers;
  final DateTime? birthDate;
  final ValueChanged<DateTime?>? onBirthDateChanged;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      ProfileEditField(
        label: ProfileEditStrings.name,
        hint: ProfileEditStrings.nameHint,
        keyboardType: TextInputType.name,
        maxLength: ProfileLimits.profileName,
        textStyle: AppTextStyles.profileName,
        controller: controllers['firstName'],
        enabled: enabled,
      ),
      ProfileEditField(
        label: ProfileEditStrings.lastName,
        hint: ProfileEditStrings.lastNameHint,
        keyboardType: TextInputType.name,
        controller: controllers['lastName'],
        enabled: enabled,
      ),
      ProfileEditField(
        label: ProfileEditStrings.businessType,
        hint: ProfileEditStrings.businessTypeHint,
        controller: controllers['businessType'],
        enabled: enabled,
      ),
      ProfileEditField(
        label: ProfileEditStrings.city,
        hint: ProfileEditStrings.cityHint,
        controller: controllers['city'],
        maxLength: ProfileLimits.city,
        enabled: enabled,
      ),
      ProfileEditField(
        label: ProfileEditStrings.username,
        hint: ProfileEditStrings.usernameHint,
        maxLength: ProfileLimits.username,
        textStyle: AppTextStyles.username,
        controller: controllers['username'],
        enabled: enabled,
      ),
      ProfileEditField(
        label: ProfileEditStrings.email,
        hint: ProfileEditStrings.emailHint,
        keyboardType: TextInputType.emailAddress,
        controller: controllers['email'],
        enabled: enabled,
      ),
      ProfileBirthField(
        initialDate: birthDate,
        onChanged: onBirthDateChanged,
        enabled: enabled,
      ),
      ProfileGenderField(controller: controllers['gender'], enabled: enabled),
      ProfileEditField(
        label: ProfileEditStrings.bio,
        hint: ProfileEditStrings.bioHint,
        maxLines: 5,
        keyboardType: TextInputType.multiline,
        maxLength: ProfileLimits.bio,
        textStyle: AppTextStyles.bio,
        controller: controllers['bio'],
        enabled: enabled,
      ),
    ],
  );
}
