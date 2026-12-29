import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/dashboard_strings.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

import '../../utils/wallet_amount_formatter.dart';
import '../overview/wallet_chips.dart';

/// The panel of the top-up and withdrawal pages: a large amount to type, the
/// balance, and quick amounts.
class WalletAmountPanel extends StatelessWidget {
  const WalletAmountPanel({
    super.key,
    required this.label,
    required this.controller,
    required this.presets,
    required this.balance,
    required this.hidden,
    this.limitToBalance = false,
  });

  final String label;
  final TextEditingController controller;

  /// Quick amounts in toman, with their names.
  final Map<int, String> presets;

  /// In rial; null until it has loaded.
  final int? balance;
  final bool hidden;

  /// Warns when the amount is more than the balance.
  final bool limitToBalance;

  void _choose(int toman) {
    final text = WalletAmountFormatter.format(toman);
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppTextStyles.label.copyWith(
      color: AppColors.walletPanelMuted,
    );
    final balance = this.balance;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final toman = WalletAmountFormatter.parse(value.text);
        final tooMuch =
            limitToBalance && balance != null && toman > balance ~/ 10;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: muted,
            ),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: const [WalletAmountFormatter()],
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              cursorColor: AppColors.white,
              style: AppTextStyles.walletBalance.copyWith(
                color: AppColors.white,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                hintText: DashboardStrings.toman(0),
                hintTextDirection: TextDirection.ltr,
                hintStyle: AppTextStyles.walletBalance.copyWith(
                  color: AppColors.walletPanelMuted,
                ),
              ),
            ),
            Text(
              AppStrings.tomanPersian,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: muted,
            ),
            const SizedBox(height: 10),
            Text(
              tooMuch
                  ? WalletStrings.notEnough
                  : '${WalletStrings.balance}: ${hidden
                        ? '••••••'
                        : balance == null
                        ? '—'
                        : DashboardStrings.money(balance)}',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: muted.copyWith(
                color: tooMuch ? AppColors.walletPending : null,
              ),
            ),
            const SizedBox(height: 20),
            WalletChips(
              options: presets,
              selected: toman == 0 ? null : toman,
              onSelected: _choose,
            ),
          ],
        );
      },
    );
  }
}
