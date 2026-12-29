import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/lazy_load_more/lazy_load_more.dart';

import '../../domain/wallet_transaction.dart';
import '../cubit/wallet_history_cubit.dart';
import '../utils/wallet_dates.dart';
import '../widgets/overview/wallet_chips.dart';
import '../widgets/overview/wallet_page.dart';
import '../widgets/overview/wallet_transaction_tile.dart';
import '../widgets/transactions/wallet_list_states.dart';

/// Every sale and purchase, grouped by day. More load while scrolling.
class WalletHistoryScreen extends StatelessWidget {
  const WalletHistoryScreen({super.key});

  static const _filters = {
    WalletFilter.all: WalletStrings.all,
    WalletFilter.received: WalletStrings.received,
    WalletFilter.paid: WalletStrings.paid,
    WalletFilter.pending: WalletStrings.pending,
  };

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WalletHistoryCubit, WalletHistoryState>(
        builder: (context, state) {
          final cubit = context.read<WalletHistoryCubit>();
          return WalletPage(
            title: WalletStrings.transactions,
            onRefresh: cubit.load,
            panel: WalletChips(
              options: _filters,
              selected: state.filter,
              onSelected: cubit.select,
            ),
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              if (state.items.isEmpty)
                SliverToBoxAdapter(
                  child: state.loading
                      ? const WalletTransactionsSkeleton(count: 8)
                      : state.error
                      ? WalletTransactionsMessage(
                          title: WalletStrings.transactionsFailed,
                          onRetry: cubit.load,
                        )
                      : state.filter == WalletFilter.all
                      ? const WalletTransactionsMessage(
                          title: WalletStrings.noTransactions,
                          hint: WalletStrings.noTransactionsHint,
                        )
                      : const WalletTransactionsMessage(
                          title: WalletStrings.nothingInFilter,
                        ),
                )
              else
                _Days(items: state.items),
              if (state.loadMoreError)
                SliverToBoxAdapter(
                  child: WalletTransactionsMessage(
                    title: WalletStrings.transactionsFailed,
                    onRetry: cubit.loadMore,
                  ),
                )
              else if (state.hasMore && state.items.isNotEmpty)
                SliverLazyLoadMore(
                  loading: state.loading || state.loadingMore,
                  onLoadMore: cubit.loadMore,
                ),
            ],
          );
        },
      );
}

class _Days extends StatelessWidget {
  const _Days({required this.items});

  final List<WalletTransaction> items;

  @override
  Widget build(BuildContext context) => SliverList.builder(
    itemCount: items.length,
    itemBuilder: (context, index) {
      final transaction = items[index];
      final day = walletDay(transaction.date);
      final tile = WalletTransactionTile(
        transaction: transaction,
        showDay: false,
      );
      if (index > 0 && walletDay(items[index - 1].date).text == day.text) {
        return tile;
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 14, bottom: 10),
            child: Text(
              day.text,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: day.isDate
                  ? AppTextStyles.labelEmphasis.merge(AppTextStyles.latinDigits)
                  : AppTextStyles.labelEmphasis,
            ),
          ),
          tile,
        ],
      );
    },
  );
}
