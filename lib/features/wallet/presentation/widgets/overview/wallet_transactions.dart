import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import '../../cubit/wallet_history_cubit.dart';
import '../transactions/wallet_list_states.dart';
import 'wallet_transaction_tile.dart';

/// The newest transactions on the wallet page, with a way to all of them.
class WalletTransactions extends StatelessWidget {
  const WalletTransactions({super.key, required this.onSeeAll});

  final VoidCallback onSeeAll;

  static const _shown = 5;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            const Expanded(
              child: Text(
                WalletStrings.transactions,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.sectionTitle,
              ),
            ),
            InkWell(
              onTap: onSeeAll,
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 8, 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: TextDirection.rtl,
                  children: [
                    Text(
                      WalletStrings.seeAll,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.label.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    AppIcon(
                      AppIcons.back,
                      size: 16,
                      color: Theme.of(context).hintColor,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      BlocBuilder<WalletHistoryCubit, WalletHistoryState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            if (state.loading) return const WalletTransactionsSkeleton();
            return state.error
                ? WalletTransactionsMessage(
                    title: WalletStrings.transactionsFailed,
                    onRetry: context.read<WalletHistoryCubit>().load,
                  )
                : const WalletTransactionsMessage(
                    title: WalletStrings.noTransactions,
                    hint: WalletStrings.noTransactionsHint,
                  );
          }
          return Column(
            children: [
              for (final transaction in state.items.take(_shown))
                WalletTransactionTile(
                  key: ValueKey(transaction.orderId),
                  transaction: transaction,
                ),
            ],
          );
        },
      ),
    ],
  );
}
