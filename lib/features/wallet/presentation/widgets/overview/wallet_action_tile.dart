import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

import 'wallet_round_button.dart';

/// A round button on the wallet's panel with its name below it.
class WalletActionTile extends StatelessWidget {
  const WalletActionTile({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.highlighted = false,
  });

  final String label, icon;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 96,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WalletRoundButton(
          icon: icon,
          label: label,
          onPressed: onTap,
          highlighted: highlighted,
          dimension: 58,
        ),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: GestureDetector(
            onTap: onTap,
            child: Text(
              label,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.badgeLabel.copyWith(color: AppColors.white),
            ),
          ),
        ),
      ],
    ),
  );
}
