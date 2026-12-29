import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/cart/widgets/cart_items/cart_item_card.dart';
import 'package:hywork/features/payment/utils/receipt_navigation.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_card.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_header_card.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_timer_badge.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// One order in the order history: a rounded card in the invoice page's
/// style, with the photo, title, status and date on top, and the total and a
/// link to the invoice below a thin line.
class CartPaidOrderCard extends StatelessWidget {
  const CartPaidOrderCard({super.key, required this.order, this.onOpen});
  final CartOrder order;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    if (order.items.isEmpty) return const SizedBox.shrink();
    final item = order.items.first;
    final colors = Theme.of(context).colorScheme;
    final muted = invoiceMutedColor(context);
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(order.paidAt ?? order.createdAt);
    final open = onOpen ?? () => openSavedInvoice(context, order.id);
    final subtitle = order.items.length > 1
        ? ReceiptStrings.moreItems(order.items.length - 1)
        : cartItemCategory(item);
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (order.status case final status?)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InvoiceStatusPill(status: status, compact: true),
                          WorkTimerBadge(orderId: order.id),
                        ],
                      ),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          cartItemTitle(item),
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.compactBodyBold,
                          textDirection: TextDirection.ltr,
                        ),
                        if (subtitle.trim().isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.smallPrint.copyWith(
                              color: muted,
                            ),
                            textDirection: TextDirection.ltr,
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              date,
                              textDirection: TextDirection.ltr,
                              style: AppTextStyles.smallPrint
                                  .merge(AppTextStyles.latinDigits)
                                  .copyWith(color: muted),
                            ),
                            const SizedBox(width: 5),
                            AppIcon(
                              AppIcons.calendarDays,
                              size: 14,
                              color: muted,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox.square(
                      dimension: 76,
                      child: CartItemImage(
                        url: item.imageUrl ?? item.seller?.avatarAsset,
                        title: cartItemTitle(item),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const InvoiceDashedDivider(),
              const SizedBox(height: 4),
              Row(
                children: [
                  TextButton(
                    onPressed: open,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      foregroundColor: colors.onSurface,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(AppIcons.back, size: 16, color: muted),
                        const SizedBox(width: 4),
                        const Text(
                          ReceiptStrings.viewInvoice,
                          style: AppTextStyles.helperBold,
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    CartStrings.toman,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.smallPrint.copyWith(color: muted),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cartMoney(order.total),
                    style: AppTextStyles.pageTitleBold,
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
