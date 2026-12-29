import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/user_dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

import '../cubit/wallet_privacy_cubit.dart';
import '../utils/wallet_amount_formatter.dart';
import '../widgets/amount/wallet_amount_panel.dart';
import '../widgets/amount/wallet_notice.dart';
import '../widgets/amount/wallet_review_sheet.dart';
import '../widgets/overview/wallet_amount.dart';
import '../widgets/overview/wallet_bottom_button.dart';
import '../widgets/overview/wallet_page.dart';
import '../widgets/transactions/wallet_detail_row.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});
  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// A quarter, half, three quarters and all of the balance. They fall
  /// together when there is next to nothing to share out.
  static Map<int, String> _shares(int toman) => {
    if (toman > 3) ...{
      toman ~/ 4: '۲۵٪',
      toman ~/ 2: '۵۰٪',
      toman * 3 ~/ 4: '۷۵٪',
    },
    toman: WalletStrings.all,
  };

  Future<void> _review(int? balance) async {
    FocusScope.of(context).unfocus();
    final rial = WalletAmountFormatter.parse(_amount.text) * 10;
    if (balance == null) {
      AppToast.error(context, WalletStrings.balanceUnknown);
    } else if (balance < 10) {
      AppToast.error(context, WalletStrings.emptyBalance);
    } else if (rial <= 0) {
      AppToast.error(context, WalletStrings.enterValidAmount);
    } else if (rial > balance) {
      AppToast.error(context, WalletStrings.notEnough);
    } else {
      const style = AppTextStyles.labelEmphasis;
      await showWalletReviewSheet(
        context,
        notice: WalletStrings.withdrawNotLive,
        rows: [
          WalletDetailRow(
            label: WalletStrings.withdrawalAmount,
            value: WalletAmount(rial: rial, style: style),
          ),
          WalletDetailRow(
            label: WalletStrings.balanceAfter,
            value: WalletAmount(
              rial: balance - rial,
              hidden: context.read<WalletPrivacyCubit>().state,
              style: style,
            ),
          ),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardCubit>();
    final balance = dashboard.state.data?.seller.pendingPayout;
    return WalletPage(
      title: WalletStrings.withdraw,
      footer: WalletBottomButton(
        label: WalletStrings.review,
        onPressed: () => _review(balance),
      ),
      panel: WalletAmountPanel(
        label: WalletStrings.withdrawalAmount,
        controller: _amount,
        balance: balance,
        hidden: context.watch<WalletPrivacyCubit>().state,
        limitToBalance: true,
        presets: _shares((balance ?? 0) ~/ 10),
      ),
      slivers: const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 20),
            child: WalletNotice(WalletStrings.withdrawNotLive),
          ),
        ),
      ],
    );
  }
}
