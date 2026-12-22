import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

class CategorySheetActions extends StatelessWidget {
  const CategorySheetActions({
    super.key,
    required this.saving,
    required this.onSubmit,
    this.destructive = false,
    this.submitLabel = ProfilePostStrings.done,
  });
  final bool saving, destructive;
  final String submitLabel;
  final VoidCallback onSubmit;
  @override
  Widget build(BuildContext context) => Row(
    textDirection: TextDirection.ltr,
    children: [
      Expanded(
        child: AppButton(
          label: ProfilePostStrings.cancel,
          variant: AppButtonVariant.outlined,
          onPressed: saving ? null : () => Navigator.pop(context),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: AppButton(
          label: submitLabel,
          destructive: destructive,
          isLoading: saving,
          onPressed: onSubmit,
        ),
      ),
    ],
  );
}
