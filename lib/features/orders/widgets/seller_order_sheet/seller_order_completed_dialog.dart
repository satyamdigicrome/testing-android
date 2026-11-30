import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// Brief success dialog after the seller marks an order shipped.
///
/// Auto-dismisses so the sheet/page can close without a sticky overlay.
Future<void> showSellerOrderCompletedDialog(BuildContext context) {
  ContextMenuController.removeAny();
  FocusScope.of(context).unfocus();
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      final theme = popupSheetTheme(context);
      return Theme(data: theme, child: const _SellerOrderCompletedDialog());
    },
  );
}

class _SellerOrderCompletedDialog extends StatefulWidget {
  const _SellerOrderCompletedDialog();

  @override
  State<_SellerOrderCompletedDialog> createState() =>
      _SellerOrderCompletedDialogState();
}

class _SellerOrderCompletedDialogState
    extends State<_SellerOrderCompletedDialog> {
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _dismissTimer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.pop();
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dialog(
      backgroundColor: colors.surface,
      surfaceTintColor: AppColors.transparent,
      elevation: 12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.outlineVariant),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.walletCredit.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: AppIcon(
                  AppIcons.check,
                  color: AppColors.walletCredit,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              CartStrings.completed,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: AppTextStyles.pageTitleBold,
            ),
            const SizedBox(height: 8),
            Text(
              ProviderOrderStrings.shippedNotice,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: AppTextStyles.body.copyWith(
                color: colors.onSurface.withValues(alpha: .75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
