import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/post_detail_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The gray pill in the post's bottom bar: take one away, the quantity, and
/// add one. At a quantity of one the first button is a bin, which takes the
/// post out of the cart.
class PostQuantitySelector extends StatelessWidget {
  const PostQuantitySelector({
    super.key,
    required this.quantity,
    required this.maximum,
    required this.onChanged,
    required this.unitLabel,
    this.onEdit,
    this.onRemove,
  });

  static const height = 44.0;

  final int quantity;
  final int maximum;
  final ValueChanged<int> onChanged;
  final String unitLabel;
  final VoidCallback? onEdit;

  /// Takes the post out of the cart; null while it is not in there.
  final VoidCallback? onRemove;

  VoidCallback? get _onDecrease {
    if (quantity <= 100) return onRemove;
    if (maximum <= 0) return null;
    // Never under one from here; parts of a unit go through the quantity box.
    return () => onChanged(quantity >= 200 ? quantity - 100 : 100);
  }

  @override
  Widget build(BuildContext context) {
    final single = quantity <= 100;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.postBarControl,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          _button(
            key: const ValueKey('post-quantity-decrease'),
            icon: single ? AppIcons.trash : AppIcons.minus,
            tooltip: single
                ? PostDetailStrings.removeFromCart
                : PostDetailStrings.decreaseQuantity,
            size: 20,
            onPressed: _onDecrease,
          ),
          Flexible(
            child: Semantics(
              button: onEdit != null,
              label: PostDetailStrings.quantity,
              child: InkWell(
                onTap: onEdit,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: height,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      '${PostDetailStrings.persianDigits(cartQuantity(quantity))} $unitLabel',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(
                        height: 1.2,
                        color: AppColors.white.withValues(
                          alpha: onEdit != null ? 1 : .45,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _button(
            key: const ValueKey('post-quantity-increase'),
            icon: AppIcons.add,
            tooltip: PostDetailStrings.increaseQuantity,
            size: 21,
            onPressed: quantity + 100 <= maximum
                ? () => onChanged(quantity + 100)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _button({
    required Key key,
    required String icon,
    required String tooltip,
    required double size,
    required VoidCallback? onPressed,
  }) => IconButton(
    key: key,
    tooltip: tooltip,
    onPressed: onPressed,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 42, height: height),
    style: IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: AppIcon(
      icon,
      size: size,
      color: AppColors.white.withValues(alpha: onPressed != null ? 1 : .35),
    ),
  );
}
