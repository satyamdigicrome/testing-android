import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

/// The wide round button at the bottom of a wallet page or sheet.
class WalletBottomButton extends StatelessWidget {
  const WalletBottomButton({
    super.key,
    this.label = WalletStrings.done,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: double.infinity,
            minHeight: 54,
          ),
          child: FilledButton(
            onPressed: onPressed,
            style: const ButtonStyle(
              shape: WidgetStatePropertyAll(StadiumBorder()),
            ),
            child: Text(
              label,
              style: AppTextStyles.button,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
          ),
        ),
      ),
    ),
  );
}
