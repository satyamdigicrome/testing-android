import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// Something to know before going on, in an amber box.
class WalletNotice extends StatelessWidget {
  const WalletNotice(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.walletPending.withValues(alpha: .12),
      borderRadius: AppTheme.fieldBorderRadius,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      textDirection: TextDirection.rtl,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: AppIcon(
            AppIcons.info,
            size: 18,
            color: AppColors.walletPending,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.checkoutHelp,
          ),
        ),
      ],
    ),
  );
}
