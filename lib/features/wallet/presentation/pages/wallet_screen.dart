import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/profile_settings_strings.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/features/notifications/cubit/notifications_cubit.dart';
import 'package:hywork/features/notifications/utils/open_notifications.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/profile_settings/presentation/cubit/user_profile_cubit.dart';
import 'package:hywork/features/profile_settings/presentation/pages/insights_screen.dart';
import 'package:hywork/features/user_dashboard/data/api_dashboard_repository.dart';
import 'package:hywork/features/user_dashboard/presentation/cubit/dashboard_cubit.dart';

import '../../domain/wallet_transaction.dart';
import '../cubit/wallet_history_cubit.dart';
import '../cubit/wallet_privacy_cubit.dart';
import '../widgets/overview/wallet_balance_panel.dart';
import '../widgets/overview/wallet_more_sheet.dart';
import '../widgets/overview/wallet_page.dart';
import '../widgets/overview/wallet_round_button.dart';
import '../widgets/overview/wallet_transactions.dart';
import 'top_up_screen.dart';
import 'wallet_history_screen.dart';
import 'withdraw_screen.dart';

/// The balance, the money that came in and went out, and the newest
/// transactions, all from the account's own orders.
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => DashboardCubit(
          ApiDashboardRepository(context.read<ApiOrdersRepository>()),
        ),
      ),
      BlocProvider(
        create: (context) => WalletHistoryCubit(
          context.read<ApiOrdersRepository>(),
          pageSize: 10,
        ),
      ),
      BlocProvider(create: WalletPrivacyCubit.of),
    ],
    child: const _Wallet(),
  );
}

class _Wallet extends StatelessWidget {
  const _Wallet();

  /// Opens a page of the wallet, which shares the balance and whether the
  /// amounts are hidden.
  Future<void> _open(BuildContext context, Widget page) {
    final dashboard = context.read<DashboardCubit>();
    final privacy = context.read<WalletPrivacyCubit>();
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: dashboard),
            BlocProvider.value(value: privacy),
          ],
          child: page,
        ),
      ),
    );
  }

  void _openHistory(BuildContext context, WalletFilter filter) {
    final orders = context.read<ApiOrdersRepository>();
    _open(
      context,
      BlocProvider(
        create: (_) => WalletHistoryCubit(orders, filter: filter),
        child: const WalletHistoryScreen(),
      ),
    );
  }

  Future<void> _more(BuildContext context) async {
    final privacy = context.read<WalletPrivacyCubit>();
    final choice = await showWalletMoreSheet(context, hidden: privacy.state);
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case WalletMore.transactions:
        _openHistory(context, WalletFilter.all);
      case WalletMore.report:
        await Navigator.of(
          context,
        ).push<void>(MaterialPageRoute(builder: (_) => const InsightsScreen()));
      case WalletMore.privacy:
        await privacy.toggle();
      case WalletMore.help:
        await showWalletHelpSheet(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final seller = context.watch<UserProfileCubit?>()?.seller;
    final notifications = context.watch<NotificationsCubit?>();
    Future<void> refresh() => Future.wait([
      context.read<DashboardCubit>().load(),
      context.read<WalletHistoryCubit>().load(),
    ]);
    return WalletPage(
      title: WalletStrings.wallet,
      subtitle: seller?.name,
      leading: notifications == null
          ? null
          : WalletRoundButton(
              icon: AppIcons.notifications,
              label: ProfileSettingsStrings.notifications,
              badge: notifications.state.badgeCount > 0,
              onPressed: () => openNotifications(context),
            ),
      onRefresh: refresh,
      panel: WalletBalancePanel(
        onTopUp: () => _open(context, const TopUpScreen()),
        onWithdraw: () => _open(context, const WithdrawScreen()),
        onMore: () => _more(context),
        onOpenHistory: (filter) => _openHistory(context, filter),
        onRefresh: refresh,
      ),
      slivers: [
        SliverToBoxAdapter(
          child: WalletTransactions(
            onSeeAll: () => _openHistory(context, WalletFilter.all),
          ),
        ),
      ],
    );
  }
}
