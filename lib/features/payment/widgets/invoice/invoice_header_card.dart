import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/payment/utils/payment_money.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

import 'invoice_card.dart';

class InvoiceHeaderCard extends StatelessWidget {
  const InvoiceHeaderCard({
    super.key,
    required this.order,
    required this.total,
  });
  final CartOrder order;
  final int total;

  Future<void> _copyNumber(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: order.invoiceId ?? order.id));
    if (context.mounted) AppToast.success(context, ReceiptStrings.copied);
  }

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(order.paidAt ?? order.createdAt);
    final transactionId = order.transactionId?.trim() ?? '';
    return InvoiceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                if (order.status != null)
                  InvoiceStatusPill(status: order.status!),
                const SizedBox(width: 8),
                Expanded(child: _number(context)),
                const SizedBox(width: 4),
                const InvoiceIconTile(AppIcons.document),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 26, 16, 18),
            child: Column(
              children: [
                Text(
                  PaymentStrings.totalAmountDue,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.label.copyWith(
                    color: invoiceMutedColor(context),
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        AppStrings.toman,
                        textDirection: TextDirection.ltr,
                        style: AppTextStyles.body.copyWith(
                          color: invoiceMutedColor(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        paymentMoney(total),
                        textDirection: TextDirection.ltr,
                        style: AppTextStyles.splashBrand,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const InvoiceDashedDivider(notched: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InvoiceField(
                  label: ReceiptStrings.invoiceDate,
                  value: date,
                  latinDigits: true,
                ),
                const SizedBox(height: 14),
                InvoiceField(label: ReceiptStrings.orderId, value: order.id),
                if (transactionId.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  InvoiceField(
                    label: ReceiptStrings.transactionId,
                    value: transactionId,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _number(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: InkWell(
      onTap: () => _copyNumber(context),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              ReceiptStrings.invoiceNumber,
              textDirection: TextDirection.ltr,
              style: AppTextStyles.badgeLabel.copyWith(
                color: invoiceMutedColor(context),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(
                    AppIcons.copy,
                    size: 15,
                    color: invoiceMutedColor(context),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    order.invoiceId ?? order.id,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.bodyEmphasis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// An order's status in a soft tinted pill with a coloured dot.
class InvoiceStatusPill extends StatelessWidget {
  const InvoiceStatusPill({
    super.key,
    required this.status,
    this.compact = false,
  });
  final CartOrderStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      CartOrderStatus.canceled ||
      CartOrderStatus.unsuccessful ||
      CartOrderStatus.failed ||
      CartOrderStatus.disputed => AppColors.red,
      CartOrderStatus.pendingApproval ||
      CartOrderStatus.pendingPay ||
      CartOrderStatus.awaitingConfirmation => AppColors.walletPending,
      CartOrderStatus.unknown => invoiceMutedColor(context),
      _ => AppColors.walletCredit,
    };
    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 9, vertical: 5)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            status.label,
            textDirection: TextDirection.ltr,
            style: compact
                ? AppTextStyles.badgeLabel.copyWith(fontSize: 12)
                : AppTextStyles.badgeLabel,
          ),
          SizedBox(width: compact ? 5 : 7),
          Container(
            width: compact ? 6 : 8,
            height: compact ? 6 : 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}
