import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/cubit/payment_selection_cubit.dart';
import 'package:hywork/features/payment/models/payment_method.dart';

import 'wallet_bank_tile.dart';

/// The banks to top up with; the choice is kept in [selection].
class WalletPaymentMethods extends StatelessWidget {
  const WalletPaymentMethods({super.key, required this.selection});

  final PaymentSelectionCubit selection;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PaymentSelectionCubit, PaymentMethod>(
        bloc: selection,
        builder: (context, selected) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              WalletStrings.paymentMethod,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: 12),
            for (final bank in PaymentMethod.values)
              if (bank.isBank)
                WalletBankTile(
                  bank: bank.name,
                  selected: selected == bank,
                  onTap: () => selection.select(bank),
                ),
          ],
        ),
      );
}
