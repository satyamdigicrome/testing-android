import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';

import '../overview/wallet_bottom_button.dart';
import '../transactions/wallet_detail_row.dart';
import 'wallet_notice.dart';

/// Goes over a top-up or withdrawal. The server can carry out neither yet, so
/// this is the last step: [notice] says so and nothing is sent.
Future<void> showWalletReviewSheet(
  BuildContext context, {
  required List<WalletDetailRow> rows,
  required String notice,
}) => showAppBottomSheet<void>(
  context,
  isScrollControlled: true,
  builder: (_) => _ReviewSheet(rows: rows, notice: notice),
);

class _ReviewSheet extends StatelessWidget {
  const _ReviewSheet({required this.rows, required this.notice});

  final List<WalletDetailRow> rows;
  final String notice;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .9,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppSheetHeader(title: WalletStrings.review),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: AppTheme.fieldBorderRadius,
                  ),
                  child: Column(children: rows),
                ),
                const SizedBox(height: 12),
                WalletNotice(notice),
              ],
            ),
          ),
        ),
        WalletBottomButton(
          label: WalletStrings.understood,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}
