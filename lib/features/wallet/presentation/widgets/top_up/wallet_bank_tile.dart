import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import 'wallet_bank_logo.dart';

class WalletBankTile extends StatelessWidget {
  const WalletBankTile({
    super.key,
    required this.bank,
    required this.selected,
    required this.onTap,
  });
  final String bank;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: colors.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: AppTheme.fieldBorderRadius,
            side: selected
                ? BorderSide(color: colors.onSurface, width: 1.5)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  ExcludeSemantics(child: WalletBankLogo(bank: bank, size: 38)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      WalletStrings.bankName(bank),
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.labelEmphasis,
                    ),
                  ),
                  AppIcon(
                    selected ? AppIcons.radioSelected : AppIcons.radio,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
