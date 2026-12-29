import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';

import '../../domain/wallet_transaction.dart';

/// How a transaction's amount is shown: green when it came in, red when it
/// went out, amber while it is on its way and gray when it was cancelled.
({Color color, String sign}) walletTransactionLook(
  BuildContext context,
  WalletTransaction transaction,
) {
  final theme = Theme.of(context);
  // The bright green and amber are too faint on a white page.
  Color readable(Color color) => theme.brightness == Brightness.dark
      ? color
      : Color.lerp(color, AppColors.black, .4)!;
  final sign = transaction.incoming ? '+' : '-';
  return switch (transaction.state) {
    WalletTransactionState.done => (
      color: transaction.incoming
          ? readable(AppColors.walletCredit)
          : AppColors.destructive,
      sign: sign,
    ),
    WalletTransactionState.pending => (
      color: readable(AppColors.walletPending),
      sign: sign,
    ),
    WalletTransactionState.cancelled => (color: theme.hintColor, sign: ''),
  };
}
