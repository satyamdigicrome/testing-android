import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/profile_edit_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

/// Male / Female radios for the profile editor.
class ProfileGenderField extends StatelessWidget {
  const ProfileGenderField({super.key, this.controller, this.enabled = true});

  final TextEditingController? controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final selected = ProfileEditStrings.genderApi(controller.text);
        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ProfileEditStrings.gender,
                textAlign: TextAlign.right,
                textDirection: TextDirection.ltr,
                style: AppTextStyles.caption.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _GenderOption(
                      label: ProfileEditStrings.genderMale,
                      selected: selected == 'male',
                      enabled: enabled,
                      onTap: () => controller.text = 'male',
                    ),
                  ),
                  Expanded(
                    child: _GenderOption(
                      label: ProfileEditStrings.genderFemale,
                      selected: selected == 'female',
                      enabled: enabled,
                      onTap: () => controller.text = 'female',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: enabled ? 1 : .4);
    return InkWell(
      onTap: enabled ? onTap : null,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? color : Colors.transparent,
                border: Border.all(color: color, width: 1.6),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: AppTextStyles.caption.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
