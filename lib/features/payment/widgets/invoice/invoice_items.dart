import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/cart/widgets/cart_items/cart_item_card.dart';
import 'package:hywork/features/posts/presentation/widgets/common/seller_avatar.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

import 'invoice_card.dart';

class InvoiceItems extends StatelessWidget {
  const InvoiceItems({super.key, required this.items});
  final List<CartItem> items;

  @override
  Widget build(BuildContext context) => InvoiceSection(
    title: PaymentStrings.orderDetails,
    child: InvoiceCard(
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: InvoiceDashedDivider(),
              ),
            _InvoiceItem(item: items[index]),
          ],
        ],
      ),
    ),
  );
}

class _InvoiceItem extends StatelessWidget {
  const _InvoiceItem({required this.item});
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final muted = invoiceMutedColor(context);
    final seller = item.seller;
    final title = cartItemTitle(item);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.bodyBold,
                  ),
                  if (seller != null && seller.name.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Text(
                            seller.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            textDirection: typingDirectionOf(seller.name),
                            style: AppTextStyles.label.copyWith(color: muted),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SellerAvatar(
                          asset: seller.avatarAsset,
                          name: seller.name,
                          size: 24,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 14),
            SizedBox.square(
              dimension: 76,
              child: CartItemImage(
                url: item.imageUrl ?? seller?.avatarAsset,
                title: title,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      AppStrings.toman,
                      textDirection: TextDirection.ltr,
                      style: AppTextStyles.badgeLabel.copyWith(color: muted),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      cartMoney(item.total),
                      textDirection: TextDirection.ltr,
                      style: AppTextStyles.pageTitleBold,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            _quantity(context, muted),
          ],
        ),
      ],
    );
  }

  Widget _quantity(BuildContext context, Color muted) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: invoiceTileColor(context),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          cartItemQuantityLabel(item),
          textDirection: TextDirection.ltr,
          style: AppTextStyles.labelBold,
        ),
        const SizedBox(width: 6),
        Text(
          CartStrings.quantity,
          textDirection: TextDirection.ltr,
          style: AppTextStyles.badgeLabel.copyWith(color: muted),
        ),
      ],
    ),
  );
}
