import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/dashboard_strings.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/cubit/payment_selection_cubit.dart';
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
import '../widgets/top_up/wallet_payment_methods.dart';
import '../widgets/transactions/wallet_detail_row.dart';

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key});
  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  static const _amounts = [200000, 400000, 600000, 800000];

  final _amount = TextEditingController();
  final _bank = PaymentSelectionCubit();

  @override
  void dispose() {
    _bank.close();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _review() async {
    FocusScope.of(context).unfocus();
    final rial = WalletAmountFormatter.parse(_amount.text) * 10;
    if (rial <= 0) {
      AppToast.error(context, WalletStrings.enterValidAmount);
      return;
    }
    const style = AppTextStyles.labelEmphasis;
    final balance = context
        .read<DashboardCubit>()
        .state
        .data
        ?.seller
        .pendingPayout;
    await showWalletReviewSheet(
      context,
      notice: WalletStrings.topUpNotLive,
      rows: [
        WalletDetailRow(
          label: WalletStrings.chargeAmount,
          value: WalletAmount(rial: rial, style: style),
        ),
        WalletDetailRow(
          label: WalletStrings.paymentMethod,
          value: Text(
            WalletStrings.bankName(_bank.state.name),
            textDirection: TextDirection.rtl,
            style: style,
          ),
        ),
        if (balance != null)
          WalletDetailRow(
            label: WalletStrings.balanceAfterTopUp,
            value: WalletAmount(
              rial: balance + rial,
              hidden: context.read<WalletPrivacyCubit>().state,
              style: style,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => WalletPage(
    title: WalletStrings.topUpTitle,
    footer: WalletBottomButton(label: WalletStrings.review, onPressed: _review),
    panel: WalletAmountPanel(
      label: WalletStrings.chargeAmount,
      controller: _amount,
      balance: context.watch<DashboardCubit>().state.data?.seller.pendingPayout,
      hidden: context.watch<WalletPrivacyCubit>().state,
      presets: {
        for (final amount in _amounts)
          amount: DashboardStrings.toman(amount * 10),
      },
    ),
    slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WalletPaymentMethods(selection: _bank),
              const SizedBox(height: 12),
              const WalletNotice(WalletStrings.topUpNotLive),
            ],
          ),
        ),
      ),
    ],
  );
}
