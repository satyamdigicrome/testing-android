// dart format width=100
import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/cubit/cart_state.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class CartHeader extends StatelessWidget {
  const CartHeader({super.key, required this.title, this.onBack});
  final String title;
  final VoidCallback? onBack;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16, 8, onBack == null ? 20 : 12, 10),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Expanded(
            child: Text(
              title,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
              style: AppTextStyles.cartTitle.copyWith(fontWeight: AppTextStyles.bold),
            ),
          ),
          if (onBack != null) ...[
            const SizedBox(width: 8),
            IconButton(
              tooltip: CartStrings.back,
              onPressed: onBack,
              icon: const AppIcon(AppIcons.backRight, size: AppIcons.backSize),
            ),
          ],
        ],
      ),
    ),
  );
}

/// The cart's three sections in one rounded track; the selected one is on a
/// solid pill that slides to it.
class CartTabs extends StatelessWidget {
  const CartTabs({super.key, required this.selected, required this.onSelected});

  static const _inset = 4.0;

  final CartTab selected;
  final ValueChanged<CartTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final slide = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 240);
    final height = MediaQuery.textScalerOf(context).scale(14) * 1.4 + 24;
    final index = _physicalOrder.indexOf(selected);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        height: height + _inset * 2,
        padding: const EdgeInsets.all(_inset),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(height),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: slide,
              curve: Curves.easeOutCubic,
              alignment: Alignment(index - 1.0, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / _physicalOrder.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.onSurface,
                    borderRadius: BorderRadius.circular(height),
                  ),
                ),
              ),
            ),
            Row(
              textDirection: TextDirection.ltr,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final tab in _physicalOrder)
                  Expanded(
                    child: Semantics(
                      selected: selected == tab,
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onSelected(tab),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: AnimatedDefaultTextStyle(
                                duration: slide,
                                style: DefaultTextStyle.of(context).style
                                    .merge(AppTextStyles.labelBold)
                                    .copyWith(
                                      color: selected == tab
                                          ? colors.surface
                                          : colors.onSurface.withValues(alpha: .65),
                                    ),
                                child: Text(
                                  _label(tab),
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const _physicalOrder = [CartTab.history, CartTab.sales, CartTab.cart];

String _label(CartTab tab) => switch (tab) {
  CartTab.history => CartStrings.history,
  CartTab.sales => CartStrings.sales,
  CartTab.cart => CartStrings.cart,
};
