// dart format width=100
import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

/// Always in view under the cart's items: what they come to and the button to
/// check out.
class CartCheckoutBar extends StatelessWidget {
  const CartCheckoutBar({
    super.key,
    required this.count,
    required this.total,
    required this.onCheckout,
  });

  final int count, total;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: .6);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.dividerColor, width: .5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
        child: Row(
          textDirection: TextDirection.ltr,
          children: [
            Expanded(
              flex: 5,
              child: AppButton(
                key: const ValueKey('cart-checkout'),
                label: CartStrings.checkout,
                height: 50,
                onPressed: onCheckout,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 5,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CartStrings.totalOf(count),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.badgeLabel.copyWith(color: muted),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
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
                          cartMoney(total),
                          textDirection: TextDirection.ltr,
                          style: AppTextStyles.specificationsHeading.copyWith(
                            fontWeight: AppTextStyles.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
