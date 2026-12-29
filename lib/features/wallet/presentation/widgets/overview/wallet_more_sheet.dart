import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/profile/presentation/widgets/settings/profile_settings_tile.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';

import 'wallet_bottom_button.dart';

enum WalletMore { transactions, report, privacy, help }

/// The wallet's other actions. Returns the chosen one.
Future<WalletMore?> showWalletMoreSheet(
  BuildContext context, {
  required bool hidden,
}) => showAppBottomSheet<WalletMore>(
  context,
  isScrollControlled: true,
  builder: (context) {
    Widget option(WalletMore choice, String label, String icon) =>
        ProfileSettingsTile(
          label: label,
          trailingIcon: icon,
          onTap: () => Navigator.of(context).pop(choice),
        );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppSheetHeader(title: WalletStrings.wallet),
            option(
              WalletMore.transactions,
              WalletStrings.transactions,
              AppIcons.swap,
            ),
            option(
              WalletMore.report,
              WalletStrings.incomeReport,
              AppIcons.analytics,
            ),
            option(
              WalletMore.privacy,
              hidden ? WalletStrings.showAmounts : WalletStrings.hideAmounts,
              hidden ? AppIcons.show : AppIcons.hide,
            ),
            option(WalletMore.help, WalletStrings.howItWorks, AppIcons.info),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  },
);

/// Explains where the balance comes from.
Future<void> showWalletHelpSheet(BuildContext context) =>
    showAppBottomSheet<void>(
      context,
      isScrollControlled: true,
      builder: (context) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppSheetHeader(title: WalletStrings.howItWorks),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                WalletStrings.howItWorksBody,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.checkoutHelp,
              ),
            ),
            const SizedBox(height: 8),
            WalletBottomButton(
              label: WalletStrings.understood,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
