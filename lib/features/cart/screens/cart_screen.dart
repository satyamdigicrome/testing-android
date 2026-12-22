// dart format width=100
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/cubit/cart_cubit.dart';
import 'package:hywork/features/cart/cubit/cart_state.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/cart/widgets/cart_checkout/cart_checkout.dart';
import 'package:hywork/features/cart/widgets/cart_checkout/cart_checkout_bar.dart';
import 'package:hywork/features/cart/widgets/cart_empty_state/cart_empty_state.dart';
import 'package:hywork/features/cart/widgets/cart_header/cart_header.dart';
import 'package:hywork/features/cart/widgets/cart_items/cart_items_list.dart';
import 'package:hywork/features/cart/widgets/cart_loading/cart_loading.dart';
import 'package:hywork/features/cart/widgets/cart_orders/cart_order_history.dart';
import 'package:hywork/features/cart/widgets/cart_orders/cart_status_filter.dart';
import 'package:hywork/features/cart/widgets/cart_storage/cart_storage_notice.dart';
import 'package:hywork/features/cart/widgets/cart_undo/cart_undo_notice.dart';
import 'package:hywork/features/orders/cubit/order_history_cubit.dart';
import 'package:hywork/features/orders/cubit/order_history_state.dart';
import 'package:hywork/features/orders/cubit/sales_cubit.dart';
import 'package:hywork/features/orders/cubit/sales_state.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.onBack, this.active = true});

  final VoidCallback onBack;
  final bool active;

  void _handleBack(CartCubit cart) {
    if (cart.state.stage == CartStage.cart) {
      onBack();
    } else {
      cart.back();
    }
  }

  Widget _ordersError(VoidCallback onRetry) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          TextButton(
            onPressed: onRetry,
            child: const Text(
              CartStrings.retry,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              CartStrings.ordersLoadError,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.helper,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(BuildContext context) {
    return BlocBuilder<OrderHistoryCubit, OrderHistoryState>(
      builder: (context, history) {
        if (history.loading && history.orders.isEmpty) {
          return const CartLoading();
        }
        if (history.error && history.orders.isEmpty) {
          return _ordersError(() => context.read<OrderHistoryCubit>().retry());
        }
        return Column(
          children: [
            if (history.loadMoreError)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: _ordersError(() => context.read<OrderHistoryCubit>().loadMore()),
              ),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.extentAfter < 400) {
                    context.read<OrderHistoryCubit>().loadMore();
                  }
                  return false;
                },
                child: CartOrderHistory(
                  orders: history.orders,
                  filtered: history.tab != BackendOrderListTab.all,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSales(BuildContext context) {
    return BlocBuilder<SalesCubit, SalesState>(
      builder: (context, sales) {
        if (sales.loading && sales.orders.isEmpty) {
          return const CartLoading();
        }
        if (sales.error && sales.orders.isEmpty) {
          return _ordersError(() => context.read<SalesCubit>().retry());
        }
        if (sales.orders.isEmpty) {
          return const CartEmptyState(title: CartStrings.noSales, message: CartStrings.salesHelp);
        }
        return Column(
          children: [
            if (sales.loadMoreError)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: _ordersError(() => context.read<SalesCubit>().loadMore()),
              ),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.extentAfter < 400) {
                    context.read<SalesCubit>().loadMore();
                  }
                  return false;
                },
                child: CartOrderHistory(
                  orders: sales.orders,
                  asProvider: true,
                  filtered: sales.tab != BackendOrderListTab.all,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, CartState state) {
    if (state.loading &&
        state.items.isEmpty &&
        state.stage == CartStage.cart &&
        state.tab == CartTab.cart) {
      return const CartLoading();
    }
    if (state.stage == CartStage.checkout) {
      return CartCheckout(state: state);
    }
    if (state.tab == CartTab.history) {
      return _buildHistory(context);
    }
    if (state.tab == CartTab.sales) {
      return _buildSales(context);
    }
    return CartItemsList(state: state);
  }

  Widget _buildUndoPanel(BuildContext context, CartState state) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return AnimatedSize(
      duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 200),
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .25),
        child: SingleChildScrollView(
          padding: state.removals.isEmpty
              ? EdgeInsets.zero
              : const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final removal in state.removals)
                Padding(
                  key: ValueKey(removal),
                  padding: const EdgeInsets.only(top: 6),
                  child: CartUndoNotice(removal: removal),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        final cart = context.read<CartCubit>();
        final title = switch (state.stage) {
          CartStage.cart => CartStrings.cart,
          CartStage.checkout => CartStrings.checkout,
        };
        final showCartChrome = state.stage == CartStage.cart;
        final showUndo = showCartChrome && state.tab == CartTab.cart;

        return Localizations.override(
          context: context,
          locale: const Locale('en'),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: PopScope(
              canPop: !active,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop && active) _handleBack(cart);
              },
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    children: [
                      CartHeader(
                        title: title,
                        onBack: state.stage == CartStage.checkout ? () => _handleBack(cart) : null,
                      ),
                      if (showCartChrome)
                        CartTabs(
                          selected: state.tab,
                          onSelected: (tab) {
                            cart.selectTab(tab);
                            if (tab == CartTab.history) {
                              context.read<OrderHistoryCubit>().ensureLoaded();
                            } else if (tab == CartTab.sales) {
                              context.read<SalesCubit>().ensureLoaded();
                            }
                          },
                        ),
                      if (showCartChrome && state.statusFilter != null)
                        CartStatusFilter(
                          status: state.statusFilter!,
                          onClear: () => cart.filterByStatus(null),
                        ),
                      if (state.storageError) CartStorageNotice(onRetry: cart.retryStorage),
                      Expanded(child: _buildContent(context, state)),
                      if (showUndo) _buildUndoPanel(context, state),
                      if (showUndo && state.visibleItems.isNotEmpty)
                        CartCheckoutBar(
                          count: state.visibleItems.length,
                          total: state.visibleTotal,
                          onCheckout: () => openCartCheckout(context),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
