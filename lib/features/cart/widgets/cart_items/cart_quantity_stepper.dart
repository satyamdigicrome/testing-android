// dart format width=100
import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// Take one away, the quantity, add one. At a quantity of one the first
/// button is a bin that removes the item. Tapping the quantity opens the box
/// to type one.
class CartQuantityStepper extends StatefulWidget {
  const CartQuantityStepper({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onEdit,
    this.onRemove,
  });

  static const height = 40.0;

  final CartItem item;
  final Future<bool> Function(int quantity) onChanged;
  final VoidCallback onEdit;
  final VoidCallback? onRemove;

  @override
  State<CartQuantityStepper> createState() => _CartQuantityStepperState();
}

class _CartQuantityStepperState extends State<CartQuantityStepper> {
  /// The quantity tapped to while the server has not answered yet, so quick
  /// taps add up instead of each starting from the old number.
  int? _pending;

  int get _quantity => _pending ?? widget.item.quantity;

  Future<void> _change(int value) async {
    setState(() => _pending = value);
    await widget.onChanged(value);
    if (mounted && _pending == value) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final quantity = _quantity;
    final single = quantity <= 100;
    final canIncrease = quantity + 100 <= widget.item.maxQuantity;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.onSurface.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(CartQuantityStepper.height / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          _button(
            name: 'decrease',
            icon: single ? AppIcons.trash : AppIcons.minus,
            tooltip: single ? CartStrings.remove : CartStrings.decreaseQuantity,
            // Never under one from here; parts of a unit go through the box.
            onPressed: single
                ? widget.onRemove
                : () => _change(_quantity >= 200 ? _quantity - 100 : 100),
            color: colors.onSurface,
          ),
          Flexible(
            child: Semantics(
              button: true,
              label: CartStrings.quantity,
              child: InkWell(
                key: ValueKey('quantity-${widget.item.id}'),
                onTap: widget.onEdit,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 30,
                    minHeight: CartQuantityStepper.height,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      cartItemQuantityLabel(
                        _pending == null ? widget.item : widget.item.withQuantity(quantity),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.labelBold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          _button(
            name: 'increase',
            icon: AppIcons.add,
            tooltip: CartStrings.increaseQuantity,
            onPressed: canIncrease ? () => _change(_quantity + 100) : null,
            color: colors.surface,
            fill: colors.onSurface,
          ),
        ],
      ),
    );
  }

  Widget _button({
    required String name,
    required String icon,
    required String tooltip,
    required VoidCallback? onPressed,
    required Color color,
    Color? fill,
  }) {
    final opacity = onPressed == null ? .35 : 1.0;
    return IconButton(
      key: ValueKey('$name-${widget.item.id}'),
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 40, height: CartQuantityStepper.height),
      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      icon: Opacity(
        opacity: opacity,
        child: fill == null
            ? AppIcon(icon, size: 18, color: color)
            : Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
                child: AppIcon(icon, size: 18, color: color),
              ),
      ),
    );
  }
}
