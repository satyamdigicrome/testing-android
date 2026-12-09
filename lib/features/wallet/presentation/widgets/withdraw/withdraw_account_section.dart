import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';
import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import '../top_up/wallet_bank_logo.dart';
import 'wallet_text_field.dart';

class WithdrawAccountSection extends StatelessWidget {
  const WithdrawAccountSection({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const AppFieldTitle(WalletStrings.accountNumber),
      WalletTextField(
        hint: WalletStrings.accountHint,
        prefixIcon: const Padding(
          padding: EdgeInsets.all(7),
          child: WalletBankLogo(bank: 'melli', size: 26),
        ),
        suffixIcon: const Padding(
          padding: EdgeInsets.all(10),
          child: AppIcon(AppIcons.bank, size: 20),
        ),
      ),
    ],
  );
}
