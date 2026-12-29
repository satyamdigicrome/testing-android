import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/core/localization/strings/provider_order_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/payment/utils/receipt_details.dart';
import 'package:hywork/features/work_timer/domain/work_billing.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_report.dart';

import 'invoice_buyer.dart';
import 'invoice_header_card.dart';
import 'invoice_items.dart';
import 'invoice_notice.dart';
import 'invoice_summary.dart';
import 'invoice_seller.dart';

class OrderInvoiceContent extends StatelessWidget {
  const OrderInvoiceContent({
    super.key,
    required this.order,
    this.statusHint,
    this.work,
    this.bill,
    this.forProvider = false,
  });
  final CartOrder order;
  final String? statusHint;

  /// The live work timer, while the service is being done.
  final Widget? work;

  /// The finished work, which changes what the order comes to.
  final WorkBill? bill;
  final bool forProvider;

  @override
  Widget build(BuildContext context) {
    final details = receiptDetails(order, bill: bill);
    final cancellation = order.cancellation;
    final dispute = order.dispute;
    final paidAt = order.paidAt;
    final notices = [
      if (statusHint != null)
        InvoiceNotice(icon: AppIcons.clock, message: statusHint!),
      if (cancellation != null)
        InvoiceNotice(
          icon: AppIcons.close,
          color: AppColors.red,
          title: ProviderOrderStrings.cancellationReason,
          message: cancellation.reason,
          attachments: cancellation.attachments,
          footer: ProviderOrderStrings.localNotice,
        ),
      if (dispute != null)
        InvoiceNotice(
          icon: AppIcons.chat,
          color: AppColors.red,
          title: ReceiptStrings.dispute,
          message: dispute.description,
          attachments: dispute.attachments,
        ),
      if (order.isDemoPayment)
        const InvoiceNotice(
          icon: AppIcons.walletPayment,
          message: ReceiptStrings.demoNotice,
        ),
    ];
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          // The bottom is what a floating bar covers.
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            28 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (work case final work?) ...[work, const SizedBox(height: 24)],
              InvoiceHeaderCard(order: order, total: details.total),
              for (final notice in notices) ...[
                const SizedBox(height: 12),
                notice,
              ],
              const SizedBox(height: 24),
              if (bill case final bill?) ...[
                WorkReport(bill: bill, forProvider: forProvider),
                const SizedBox(height: 24),
              ],
              if (details.items.isNotEmpty) ...[
                InvoiceItems(items: details.items),
                const SizedBox(height: 24),
              ],
              if (order.provider case final seller?)
                InvoiceSeller(sellers: [seller])
              else
                InvoiceSeller.ofItems(order.items),
              InvoiceBuyer(details: details, buyer: order.buyer),
              InvoiceSummary(details: details),
              if (paidAt != null) ...[
                const SizedBox(height: 12),
                InvoicePaymentInfo(order: order, paidAt: paidAt),
              ],
              const SizedBox(height: 24),
              const InvoiceNotice(
                icon: AppIcons.shield,
                title: PaymentStrings.buyerEscrowSecurity,
                message: CartStrings.escrowHelp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
