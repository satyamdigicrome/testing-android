import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/features/chat/utils/chat_time_labels.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/orders/presentation/open_buyer_order.dart';
import 'package:hywork/features/orders/presentation/open_seller_order.dart';
import 'package:hywork/features/payment/models/payment_method.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

import '../../../domain/wallet_transaction.dart';
import '../../utils/wallet_dates.dart';
import '../../utils/wallet_transaction_look.dart';
import '../overview/wallet_amount.dart';
import '../overview/wallet_bottom_button.dart';
import 'wallet_detail_row.dart';

Future<void> showWalletTransactionSheet(
  BuildContext context,
  WalletTransaction transaction, {
  required bool hidden,
}) async {
  final openOrder = await showAppBottomSheet<bool>(
    context,
    isScrollControlled: true,
    builder: (_) => _TransactionSheet(
      transaction: transaction,
      hidden: hidden,
      orders: context.read<ApiOrdersRepository>(),
    ),
  );
  if (openOrder != true || !context.mounted) return;
  await (transaction.incoming
      ? openSellerOrder(context, transaction.orderId)
      : openBuyerOrder(context, transaction.orderId));
}

class _TransactionSheet extends StatefulWidget {
  const _TransactionSheet({
    required this.transaction,
    required this.hidden,
    required this.orders,
  });

  final WalletTransaction transaction;

  /// Whether the wallet hides its amounts.
  final bool hidden;
  final ApiOrdersRepository orders;

  @override
  State<_TransactionSheet> createState() => _TransactionSheetState();
}

class _TransactionSheetState extends State<_TransactionSheet> {
  /// The commission on a sale, which only the order itself has.
  late final Future<BackendOrderCommission?>? _commission =
      widget.transaction.incoming &&
          widget.transaction.state != WalletTransactionState.cancelled
      ? _loadCommission()
      : null;

  Future<BackendOrderCommission?> _loadCommission() async {
    try {
      return (await widget.orders.getOrder(widget.transaction.orderId))
          .commission;
    } catch (_) {
      return null;
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(
      ClipboardData(text: widget.transaction.orderNumber),
    );
    if (mounted) AppToast.success(context, WalletStrings.orderNumberCopied);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transaction = widget.transaction;
    final look = walletTransactionLook(context, transaction);
    final day = walletDay(transaction.date);
    const value = AppTextStyles.labelEmphasis;
    Widget text(String text) => Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.left,
      textDirection: typingDirectionOf(text),
      style: value,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppSheetHeader(title: WalletStrings.transactionDetails),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WalletAmount(
                    rial: transaction.amount,
                    sign: look.sign,
                    hidden: widget.hidden,
                    alignment: Alignment.center,
                    unitColor: theme.hintColor,
                    style: AppTextStyles.analyticsTotal.copyWith(
                      color: look.color,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    transaction.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    textDirection: typingDirectionOf(transaction.title),
                    style: AppTextStyles.label.copyWith(color: theme.hintColor),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: AppTheme.fieldBorderRadius,
                    ),
                    child: Column(
                      children: [
                        WalletDetailRow(
                          label: WalletStrings.status,
                          value: text(
                            WalletStrings.orderStatus(transaction.status),
                          ),
                        ),
                        WalletDetailRow(
                          label: WalletStrings.type,
                          value: text(
                            transaction.incoming
                                ? WalletStrings.sale
                                : WalletStrings.purchase,
                          ),
                        ),
                        if (transaction.partyName.isNotEmpty)
                          WalletDetailRow(
                            label: transaction.incoming
                                ? WalletStrings.buyer
                                : WalletStrings.seller,
                            value: text(transaction.partyName),
                          ),
                        WalletDetailRow(
                          label: WalletStrings.date,
                          value: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: day.text,
                                  style: day.isDate
                                      ? AppTextStyles.latinDigits
                                      : null,
                                ),
                                TextSpan(
                                  text: ' · ${chatClock(transaction.date)}',
                                ),
                              ],
                            ),
                            textDirection: TextDirection.rtl,
                            style: value,
                          ),
                        ),
                        if (transaction.paymentMethod case final method?)
                          WalletDetailRow(
                            label: WalletStrings.paymentMethod,
                            value: text(switch (method) {
                              BackendOrderPaymentMethod.cashOnDelivery =>
                                PaymentMethod.cashOnDelivery.label,
                              BackendOrderPaymentMethod.online =>
                                PaymentMethod.online.label,
                            }),
                          ),
                        WalletDetailRow(
                          label: WalletStrings.orderNumber,
                          value: Tooltip(
                            message: WalletStrings.copyOrderNumber,
                            child: InkWell(
                              onTap: _copy,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const AppIcon(AppIcons.copy, size: 16),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        transaction.orderNumber,
                                        textDirection: TextDirection.ltr,
                                        style: value.merge(
                                          AppTextStyles.latinDigits,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        FutureBuilder(
                          future: _commission,
                          builder: (context, snapshot) {
                            final commission = snapshot.data;
                            if (commission == null) {
                              return const SizedBox.shrink();
                            }
                            return WalletDetailRow(
                              label: WalletStrings.commission,
                              value: WalletAmount(
                                rial: commission.amount,
                                hidden: widget.hidden,
                                alignment: Alignment.centerLeft,
                                unitColor: theme.hintColor,
                                style: value,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          WalletBottomButton(
            label: WalletStrings.viewOrder,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
  }
}
