import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/dashboard_strings.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/user_dashboard/domain/user_dashboard.dart';
import 'package:hywork/features/user_dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/skeleton/app_shimmer.dart';

import '../../../domain/wallet_transaction.dart';
import '../../cubit/wallet_privacy_cubit.dart';
import 'wallet_action_tile.dart';
import 'wallet_amount.dart';
import 'wallet_chips.dart';
import 'wallet_flow_tile.dart';
import 'wallet_sync_pill.dart';

/// The wallet page's panel: the balance, the actions, and the money that came
/// in and went out.
class WalletBalancePanel extends StatelessWidget {
  const WalletBalancePanel({
    super.key,
    required this.onTopUp,
    required this.onWithdraw,
    required this.onMore,
    required this.onOpenHistory,
    required this.onRefresh,
  });

  final VoidCallback onTopUp, onWithdraw, onMore, onRefresh;
  final ValueChanged<WalletFilter> onOpenHistory;

  static const _periods = {
    DashboardPeriod.week: DashboardStrings.week,
    DashboardPeriod.month: DashboardStrings.month,
    DashboardPeriod.quarter: DashboardStrings.quarter,
    DashboardPeriod.year: DashboardStrings.year,
  };

  @override
  Widget build(BuildContext context) {
    final hidden = context.watch<WalletPrivacyCubit>().state;
    final dashboard = context.watch<DashboardCubit>();
    final state = dashboard.state;
    final seller = state.data?.seller;
    final inProgress = seller?.inProgressAmount ?? 0;
    return Column(
      children: [
        _BalanceLabel(
          hidden: hidden,
          onToggle: context.read<WalletPrivacyCubit>().toggle,
        ),
        if (seller != null)
          WalletAmount(
            rial: seller.pendingPayout,
            hidden: hidden,
            alignment: Alignment.center,
            unitColor: AppColors.walletPanelMuted,
            style: AppTextStyles.walletBalance.copyWith(color: AppColors.white),
          )
        else if (state.error)
          Text(
            '—',
            style: AppTextStyles.walletBalance.copyWith(color: AppColors.white),
          )
        else
          const AppShimmer(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: AppSkeletonBox(width: 190, height: 36, radius: 12),
            ),
          ),
        if (inProgress > 0 && !hidden) ...[
          const SizedBox(height: 4),
          Text(
            WalletStrings.inProgress(inProgress),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.label.copyWith(
              color: AppColors.walletPanelMuted,
            ),
          ),
        ],
        const SizedBox(height: 14),
        WalletSyncPill(
          loading: state.loading,
          failed: state.error,
          updatedAt: state.updatedAt,
          onTap: onRefresh,
        ),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          textDirection: TextDirection.rtl,
          children: [
            WalletActionTile(
              label: WalletStrings.topUp,
              icon: AppIcons.add,
              onTap: onTopUp,
            ),
            WalletActionTile(
              label: WalletStrings.withdraw,
              icon: AppIcons.moneyOut,
              highlighted: true,
              onTap: onWithdraw,
            ),
            WalletActionTile(
              label: WalletStrings.more,
              icon: AppIcons.more,
              onTap: onMore,
            ),
          ],
        ),
        const SizedBox(height: 26),
        WalletChips(
          options: _periods,
          selected: state.period,
          onSelected: dashboard.selectPeriod,
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            textDirection: TextDirection.rtl,
            children: [
              Expanded(
                child: WalletFlowTile(
                  label: WalletStrings.received,
                  icon: AppIcons.moneyIn,
                  color: AppColors.walletCredit,
                  rial: seller?.earnings,
                  hidden: hidden,
                  onTap: () => onOpenHistory(WalletFilter.received),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: WalletFlowTile(
                  label: WalletStrings.paid,
                  icon: AppIcons.moneyOut,
                  color: AppColors.destructive,
                  rial: state.data?.buyer.purchasesAmount,
                  hidden: hidden,
                  onTap: () => onOpenHistory(WalletFilter.paid),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BalanceLabel extends StatelessWidget {
  const _BalanceLabel({required this.hidden, required this.onToggle});

  final bool hidden;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onToggle,
    borderRadius: BorderRadius.circular(22),
    child: Tooltip(
      message: hidden ? WalletStrings.showAmounts : WalletStrings.hideAmounts,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.rtl,
          children: [
            Flexible(
              child: Text(
                WalletStrings.balanceLabel,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.walletPanelMuted,
                ),
              ),
            ),
            const SizedBox(width: 8),
            AppIcon(
              hidden ? AppIcons.hide : AppIcons.show,
              size: 18,
              color: AppColors.walletPanelMuted,
            ),
          ],
        ),
      ),
    ),
  );
}
