// dart format width=100
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/features/cart/cubit/cart_cubit.dart';
import 'package:hywork/features/cart/cubit/cart_state.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/cart/widgets/cart_dialogs/cart_dialogs.dart';
import 'package:hywork/features/cart/widgets/cart_empty_state/cart_empty_state.dart';
import 'package:hywork/features/cart/widgets/cart_items/cart_item_card.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class CartItemsList extends StatelessWidget {
  const CartItemsList({super.key, required this.state, this.leading = const []});
  final CartState state;
  final List<Widget> leading;
  @override
  Widget build(BuildContext context) {
    if (state.items.isEmpty && leading.isEmpty) {
      return const CartEmptyState(title: CartStrings.empty, message: CartStrings.emptyHelp);
    }
    final items = state.visibleItems;
    if (items.isEmpty && leading.isEmpty) {
      return const CartEmptyState(title: CartStrings.noMatches, message: CartStrings.noMatchesHelp);
    }
    final cart = context.read<CartCubit>();
    return ListView.separated(
      key: const PageStorageKey('cart-items'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: leading.length + items.length + (items.isNotEmpty ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index < leading.length) return leading[index];
        final itemIndex = index - leading.length;
        if (itemIndex == items.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 32, bottom: 12),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: AppButton(
                key: const ValueKey('cart-checkout'),
                label:
                    '${CartStrings.checkout} · ${cartMoney(state.visibleTotal)} ${CartStrings.toman}',
                onPressed: () => openCartCheckout(context),
              ),
            ),
          );
        }
        final item = items[itemIndex];
        return Semantics(
          customSemanticsActions: {
            CustomSemanticsAction(label: CartStrings.remove): () async {
              final confirmed = await showCartRemoveDialog(context, itemTitle: item.title);
              if (confirmed && context.mounted) cart.removeWithUndo(item.id);
            },
          },
          child: CartSwipeTile(
            key: ValueKey('cart-item-${item.id}'),
            title: item.title,
            onDelete: () => cart.removeWithUndo(item.id),
            child: CartItemCard(
              item: item,
              onTap: () => openCartCheckout(context, itemId: item.id),
              onQuantity: () async {
                final amount = await showCartAmountDialog(
                  context,
                  value: item.quantity,
                  wholeUnits: item.wholeUnits,
                  maximum: item.maxQuantity,
                );
                if (amount != null && context.mounted) cart.updateQuantity(item.id, amount);
              },
            ),
          ),
        );
      },
    );
  }
}

/// Reveals the delete action on a physical right-to-left swipe. The swipe
/// itself does not remove the cart line.
class CartSwipeTile extends StatefulWidget {
  const CartSwipeTile({
    super.key,
    required this.title,
    required this.onDelete,
    required this.child,
  });

  final String title;
  final Future<void> Function() onDelete;
  final Widget child;

  @override
  State<CartSwipeTile> createState() => _CartSwipeTileState();
}

class _CartSwipeTileState extends State<CartSwipeTile> with SingleTickerProviderStateMixin {
  static const _actionWidth = 58.0;
  static const _gap = 10.0;
  static const _reveal = _actionWidth + _gap;

  late final AnimationController _controller;
  var _deleting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _settle(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final open = velocity < -700 || (velocity < 700 && _controller.value >= 0.5);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = open ? 1 : 0;
    } else {
      _controller.animateTo(open ? 1 : 0, curve: Curves.easeOut);
    }
  }

  Future<void> _delete() async {
    if (_deleting) return;
    setState(() => _deleting = true);
    try {
      final confirmed = await showCartRemoveDialog(context, itemTitle: widget.title);
      if (!confirmed || !mounted) return;
      await widget.onDelete();
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final shift = _controller.value * _reveal;
            return Stack(
              children: [
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: _actionWidth,
                  child: CartDeleteBackground(onPressed: _deleting ? null : _delete),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragUpdate: _deleting ? null : _drag,
                  onHorizontalDragEnd: _deleting ? null : _settle,
                  child: Transform.translate(
                    offset: Offset(-shift, 0),
                    child: Stack(
                      children: [
                        child!,
                        if (shift > 0)
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _controller.animateTo(0),
                              onHorizontalDragUpdate: _deleting ? null : _drag,
                              onHorizontalDragEnd: _deleting ? null : _settle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
          child: widget.child,
        ),
      ),
    );
  }

  void _drag(DragUpdateDetails details) {
    final next = (_controller.value * _reveal - (details.primaryDelta ?? 0)).clamp(0.0, _reveal);
    _controller.value = next / _reveal;
  }
}

class CartDeleteBackground extends StatelessWidget {
  const CartDeleteBackground({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.onSurface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Center(
          child: AppIcon(
            AppIcons.trash,
            color: colors.surface,
            size: 22,
            semanticLabel: CartStrings.remove,
          ),
        ),
      ),
    );
  }
}
