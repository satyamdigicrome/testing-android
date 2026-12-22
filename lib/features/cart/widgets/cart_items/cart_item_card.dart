// dart format width=100
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/cart/widgets/cart_items/cart_quantity_stepper.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// One item in the cart: the photo on the right with the title, category and
/// seller beside it, then the price and the quantity below.
class CartItemCard extends StatelessWidget {
  const CartItemCard({
    super.key,
    required this.item,
    this.onEditQuantity,
    this.onQuantityChanged,
    this.onRemove,
    this.onTap,
  });

  static const radius = 20.0;

  final CartItem item;

  /// Opens the box to type a quantity. Without it and [onQuantityChanged] the
  /// quantity is only shown.
  final VoidCallback? onEditQuantity;
  final Future<bool> Function(int quantity)? onQuantityChanged;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final muted = colors.onSurface.withValues(alpha: .6);
    final badge = cartItemBadgeLabel(item);
    final category = cartItemCategory(item).trim();
    final seller = item.seller?.name.trim() ?? '';
    final image = item.imageUrl?.isNotEmpty == true
        ? item.imageUrl
        : item.isService
        ? item.seller?.avatarAsset
        : null;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                textDirection: TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (badge != null) CartItemBadge(label: badge),
                              Expanded(
                                child: Text(
                                  cartItemTitle(item),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.right,
                                  textDirection: typingDirectionOf(cartItemTitle(item)),
                                  style: AppTextStyles.compactBodyBold.copyWith(height: 1.4),
                                ),
                              ),
                            ],
                          ),
                          if (category.isNotEmpty) _detail(category, muted),
                          if (seller.isNotEmpty) _detail(seller, muted),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox.square(
                    dimension: 88,
                    child: CartItemImage(
                      url: image,
                      title: cartItemTitle(item),
                      fit: BoxFit.cover,
                      radius: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                textDirection: TextDirection.ltr,
                children: [
                  if (!item.isService) ...[
                    _quantity(colors),
                    const SizedBox(width: 12),
                  ] else if (onRemove != null)
                    IconButton(
                      key: ValueKey('remove-${item.id}'),
                      tooltip: CartStrings.remove,
                      onPressed: onRemove,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: CartQuantityStepper.height,
                        height: CartQuantityStepper.height,
                      ),
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: colors.onSurface.withValues(alpha: .08),
                      ),
                      icon: AppIcon(AppIcons.trash, size: 18, color: colors.onSurface),
                    ),
                  Expanded(child: _price(colors, muted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(String text, Color color) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
      textDirection: typingDirectionOf(text),
      style: AppTextStyles.badgeLabel.copyWith(color: color, height: 1.4),
    ),
  );

  Widget _quantity(ColorScheme colors) {
    final edit = onEditQuantity, change = onQuantityChanged;
    if (edit != null && change != null) {
      return CartQuantityStepper(item: item, onChanged: change, onEdit: edit, onRemove: onRemove);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: colors.onSurface.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        cartItemQuantityLabel(item),
        textDirection: TextDirection.rtl,
        style: AppTextStyles.labelBold,
      ),
    );
  }

  Widget _price(ColorScheme colors, Color muted) => Align(
    alignment: Alignment.centerRight,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (item.discount > 0)
            Text(
              cartMoney(item.subtotal),
              textDirection: TextDirection.ltr,
              style: AppTextStyles.badgeLabel.copyWith(
                color: muted,
                decoration: TextDecoration.lineThrough,
                decorationColor: muted,
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                CartStrings.toman,
                textDirection: TextDirection.rtl,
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
        ],
      ),
    ),
  );
}

class CartItemBadge extends StatelessWidget {
  const CartItemBadge({super.key, required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(right: 6, top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: colors.onSurface, borderRadius: BorderRadius.circular(12)),
      child: Text(
        label,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.right,
        style: AppTextStyles.micro.copyWith(color: colors.surface),
      ),
    );
  }
}

class CartItemImage extends StatelessWidget {
  const CartItemImage({
    super.key,
    required this.url,
    required this.title,
    this.fit = BoxFit.contain,
    this.radius = 11,
  });
  final String? url;
  final String title;
  final BoxFit fit;
  final double radius;
  ImageProvider _provider(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return NetworkImage(path);
    if (path.startsWith('assets/')) return AssetImage(path);
    return FileImage(File(path));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final placeholder = Theme.of(context).brightness == Brightness.light
          ? AppColors.cartThumbnail
          : Theme.of(context).colorScheme.surfaceContainerHighest;
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
          color: placeholder,
          child: url == null
              ? const SizedBox.expand()
              : Image(
                  image: _provider(url!),
                  fit: fit,
                  semanticLabel: title,
                  errorBuilder: (_, _, _) =>
                      const Center(child: AppIcon(AppIcons.imageUnavailable, size: 24)),
                ),
        ),
      );
    },
  );
}
