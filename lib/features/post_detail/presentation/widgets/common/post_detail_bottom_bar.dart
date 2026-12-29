import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/post_detail_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/cart/cubit/cart_cubit.dart';
import 'package:hywork/features/cart/widgets/cart_dialogs/cart_dialogs.dart';
import 'package:hywork/features/post_detail/presentation/cubit/post_detail_cubit.dart';
import 'package:hywork/features/post_detail/presentation/helpers/post_cart_item.dart';
import 'package:hywork/features/post_detail/presentation/widgets/purchase_actions/post_purchase_actions.dart';
import 'package:hywork/features/post_detail/presentation/widgets/purchase_actions/post_service_purchase_actions.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

class PostDetailBottomBar extends StatelessWidget {
  const PostDetailBottomBar({
    super.key,
    required this.post,
    this.seller,
    this.trailing,
  });

  final PostItem post;
  final PostSeller? seller;
  final Widget? trailing;

  Future<void> _changeQuantity(BuildContext context, int value) async {
    final cart = context.read<CartCubit?>();
    final inCart = cart?.state.items.any((item) => item.id == post.id) == true;
    if (inCart) {
      final saved = await cart!.updateQuantity(post.id, value);
      if (!context.mounted) return;
      if (!saved) {
        AppToast.error(
          context,
          cart.state.storageError
              ? PostDetailStrings.cartStorageError
              : PostDetailStrings.cartStockExceeded,
        );
        return;
      }
    }
    context.read<PostDetailCubit>().selectQuantity(value);
  }

  Future<void> _remove(BuildContext context) async {
    final cart = context.read<CartCubit>();
    final removed = await cart.remove(post.id);
    if (!context.mounted) return;
    if (removed) {
      AppToast.success(context, PostDetailStrings.cartRemoved);
    } else {
      AppToast.error(context, PostDetailStrings.cartStorageError);
    }
  }

  Future<void> _chooseQuantity(
    BuildContext context,
    CartItem item,
    int quantity,
    int maximum,
  ) async {
    final value = await showCartAmountDialog(
      context,
      value: quantity,
      maximum: maximum,
      wholeUnits: item.wholeUnits,
      title: PostDetailStrings.quantity,
    );
    if (value != null && context.mounted) {
      _changeQuantity(context, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedQuantity = context.select(
      (PostDetailCubit cubit) => cubit.state.quantity,
    );
    final cart = context.watch<CartCubit?>();
    final item = postCartItem(post, seller: seller);
    final inCart = cart?.state.items
        .where((entry) => entry.id == post.id)
        .firstOrNull;
    final quantity = inCart?.quantity ?? selectedQuantity;
    final maximum = cart != null && !cart.state.loading
        ? (inCart ?? item)?.maxQuantity ?? 0
        : 0;
    final onRemove = inCart != null && maximum > 0
        ? () => _remove(context)
        : null;
    // A dark pill that floats over the page in both themes.
    return Theme(
      data: AppTheme.dark,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(8, 0, 8, 10),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Material(
              color: AppColors.postBar,
              borderRadius: BorderRadius.circular(28),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 5, 5, 5),
                child: post.isService
                    ? PostServicePurchaseActions(
                        post: post,
                        trailing: trailing,
                        onRemove: onRemove,
                        quantity: quantity,
                        maximum: maximum,
                        onQuantityChanged: (value) =>
                            _changeQuantity(context, value),
                        onEditQuantity: item != null && maximum > 0
                            ? () => _chooseQuantity(
                                context,
                                item,
                                quantity,
                                maximum,
                              )
                            : null,
                      )
                    : PostPurchaseActions(
                        post: post,
                        trailing: trailing,
                        onRemove: onRemove,
                        quantity: quantity,
                        maximum: maximum,
                        onQuantityChanged: (value) =>
                            _changeQuantity(context, value),
                        onEditQuantity: item != null && maximum > 0
                            ? () => _chooseQuantity(
                                context,
                                item,
                                quantity,
                                maximum,
                              )
                            : null,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
