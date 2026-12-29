import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/features/chat/utils/chat_time_labels.dart';
import 'package:hywork/features/posts/presentation/widgets/common/seller_avatar.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

import '../../../domain/wallet_transaction.dart';
import '../../cubit/wallet_privacy_cubit.dart';
import '../../utils/wallet_dates.dart';
import '../../utils/wallet_transaction_look.dart';
import '../transactions/wallet_transaction_sheet.dart';
import 'wallet_amount.dart';

/// One sale or purchase as a card: who and when on the right, how much on the
/// left. Tapping it opens the details.
class WalletTransactionTile extends StatelessWidget {
  const WalletTransactionTile({
    super.key,
    required this.transaction,
    this.showDay = true,
  });

  final WalletTransaction transaction;

  /// Off below a heading that already names the day.
  final bool showDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hidden = context.watch<WalletPrivacyCubit>().state;
    final look = walletTransactionLook(context, transaction);
    final muted = AppTextStyles.chatNote.copyWith(color: theme.hintColor);
    final day = walletDay(transaction.date);
    // Kept apart from the Persian around it, whichever way the name runs.
    final name = '\u2068${transaction.partyName}\u2069';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: AppTheme.fieldBorderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              showWalletTransactionSheet(context, transaction, hidden: hidden),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                _Avatar(transaction: transaction, color: look.color),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        transaction.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        textDirection: typingDirectionOf(transaction.title),
                        style: AppTextStyles.labelEmphasis,
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: [
                            if (transaction.partyName.isNotEmpty)
                              TextSpan(
                                text:
                                    '${transaction.incoming ? WalletStrings.from(name) : WalletStrings.to(name)} · ',
                              ),
                            if (showDay) ...[
                              TextSpan(
                                text: day.text,
                                style: day.isDate
                                    ? AppTextStyles.latinDigits
                                    : null,
                              ),
                              const TextSpan(text: ' · '),
                            ],
                            TextSpan(text: chatClock(transaction.date)),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: muted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      WalletAmount(
                        rial: transaction.amount,
                        sign: look.sign,
                        hidden: hidden,
                        alignment: Alignment.centerLeft,
                        unitColor: theme.hintColor,
                        style: AppTextStyles.bodyBold.copyWith(
                          color: look.color,
                          decoration:
                              transaction.state ==
                                  WalletTransactionState.cancelled
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        WalletStrings.orderStatus(transaction.status),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.left,
                        textDirection: TextDirection.rtl,
                        style: muted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The other person, with an arrow for the way the money goes.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.transaction, required this.color});

  final WalletTransaction transaction;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 46,
    child: Stack(
      children: [
        SellerAvatar(
          asset: transaction.partyImage,
          name: transaction.partyName,
          size: 44,
        ),
        Positioned(
          left: 0,
          bottom: 0,
          child: Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: AppIcon(
              transaction.incoming ? AppIcons.moneyIn : AppIcons.moneyOut,
              size: 13,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}
