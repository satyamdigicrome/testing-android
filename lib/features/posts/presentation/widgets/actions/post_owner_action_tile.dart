import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class PostOwnerActionTile extends StatelessWidget {
  const PostOwnerActionTile({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.destructive = false,
  });
  final String label;
  final String icon;
  final VoidCallback onTap;
  final bool destructive;
  @override
  Widget build(BuildContext context) => ListTile(
    leading: AppIcon(icon, color: destructive ? AppColors.red : null),
    title: Text(
      label,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
      style: destructive
          ? AppTextStyles.inherit.copyWith(color: AppColors.red)
          : null,
    ),
    onTap: onTap,
  );
}
