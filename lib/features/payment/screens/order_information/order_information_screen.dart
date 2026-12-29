import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/order_information_strings.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/cubit/cart_cubit.dart';
import 'package:hywork/features/cart/cubit/cart_state.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/cart/widgets/cart_dialogs/cart_dialogs.dart';
import 'package:hywork/features/create_post/models/post_options.dart';
import 'package:hywork/features/create_post/widgets/address_dialog/address_dialog.dart';
import 'package:hywork/features/locations/data/saved_locations_store.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/features/orders/cubit/checkout_cubit.dart';
import 'package:hywork/features/orders/cubit/checkout_state.dart';
import 'package:hywork/features/orders/cubit/order_history_cubit.dart';
import 'package:hywork/features/orders/data/backend_order_mapper.dart';
import 'package:hywork/features/orders/data/checkout_scope.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/payment/models/order_customer_details.dart';
import 'package:hywork/features/payment/models/payment_details.dart';
import 'package:hywork/features/payment/models/payment_method.dart';
import 'package:hywork/features/payment/screens/payment_gateway/payment_gateway_screen.dart';
import 'package:hywork/features/payment/screens/payment/payment_screen.dart';
import 'package:hywork/features/payment/widgets/order_information/order_information_actions.dart';
import 'package:hywork/features/payment/widgets/order_information/order_information_fields.dart';
import 'package:hywork/features/payment/widgets/order_information/order_information_header.dart';
import 'package:hywork/features/payment/widgets/order_information/order_information_item.dart';
import 'package:hywork/features/payment/widgets/payment/shipping_method_sheet.dart';
import 'package:hywork/features/posts/presentation/cubit/backend_posts_cubit.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

class OrderInformationScreen extends StatefulWidget {
  const OrderInformationScreen({super.key, this.successReturnLabel});
  final String? successReturnLabel;

  @override
  State<OrderInformationScreen> createState() => _OrderInformationScreenState();
}

class _OrderInformationScreenState extends State<OrderInformationScreen> {
  final _form = GlobalKey<FormState>();
  final _checkoutId = 'CHK-${DateTime.now().microsecondsSinceEpoch}';
  final _controllers = {
    for (final field in OrderCustomerField.values)
      field: TextEditingController(),
  };
  PostAddress? _mapAddress;
  bool _openingPayment = false;
  bool _gatewayOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cart = context.read<CartCubit>();
      if (cart.remote) {
        context.read<CheckoutCubit>().ensureSettings();
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseAddress() async {
    // The spots saved under Settings > Locations, to pick from.
    final saved = await SavedLocationsStore.of(context)?.addresses();
    if (!mounted) return;
    final selected = await showPostDialog<AddressSelection>(
      context,
      AddressDialog(initial: _mapAddress, saved: saved ?? const []),
    );
    if (!mounted || selected == null) return;
    _mapAddress = selected.selected;
    _controllers[OrderCustomerField.address]!.text = selected.selected.address;
    if (selected.selected.city.isNotEmpty) {
      _controllers[OrderCustomerField.city]!.text = selected.selected.city;
    }
    if (selected.selected.province.isNotEmpty) {
      _controllers[OrderCustomerField.province]!.text =
          selected.selected.province;
    }
    if (selected.selected.postalCode.isNotEmpty) {
      _controllers[OrderCustomerField.postalCode]!.text =
          selected.selected.postalCode;
    }
  }

  Future<void> _editQuantity(CartItem item) async {
    final amount = await showCartAmountDialog(
      context,
      value: item.quantity,
      wholeUnits: item.wholeUnits,
      maximum: item.maxQuantity,
    );
    if (amount != null && mounted) await _changeQuantity(item, amount);
  }

  Future<bool> _changeQuantity(CartItem item, int quantity) async {
    final saved = await context.read<CartCubit>().updateQuantity(
      item.id,
      quantity,
    );
    if (!saved && mounted) {
      AppToast.error(
        context,
        quantity > item.maxQuantity
            ? CartStrings.outOfStock
            : CartStrings.storageError,
      );
    }
    return saved;
  }

  /// Back in the cart, the usual countdown can still bring the item back.
  Future<void> _remove(CartItem item) async {
    final cart = context.read<CartCubit>();
    await cart.removeWithUndo(item.id);
    if (!mounted) return;
    if (cart.state.items.any((entry) => entry.id == item.id)) {
      AppToast.error(context, CartStrings.storageError);
    } else if (cart.state.checkoutItems.isEmpty) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _editCharges() async {
    final cart = context.read<CartCubit>();
    if (cart.remote) return;
    final amount = await showCartAmountDialog(
      context,
      value: cart.state.charges,
      allowZero: true,
      title: CartStrings.charges,
    );
    if (amount != null && mounted) cart.setCharges(amount);
  }

  Future<void> _chooseShipping() async {
    final checkout = context.read<CheckoutCubit>();
    await checkout.ensureSettings();
    if (!mounted) return;
    final methods = checkout.state.shippingMethods;
    if (methods.isEmpty) {
      AppToast.warning(
        context,
        OrderInformationStrings.checkoutBlockedShipping,
      );
      return;
    }
    if (methods.length == 1) {
      checkout.selectShippingMethod(methods.first.key);
      return;
    }
    final selected = await showShippingMethodSheet(
      context,
      methods: methods,
      selectedKey: checkout.state.selectedShippingKey,
    );
    if (selected != null && mounted) {
      context.read<CheckoutCubit>().selectShippingMethod(selected.key);
    }
  }

  bool _unchanged(CartState expected, {required int shippingHundredths}) {
    final current = context.read<CartCubit>().state;
    final selected = current.checkoutItems;
    final currentShipping = context.read<CartCubit>().remote
        ? shippingHundredths
        : current.charges;
    final expectedTotal =
        expected.subtotal -
        expected.discount +
        (context.read<CartCubit>().remote
            ? shippingHundredths
            : expected.charges);
    final currentTotal = current.subtotal - current.discount + currentShipping;
    return current.stage == CartStage.checkout &&
        !current.loading &&
        currentTotal == expectedTotal &&
        selected.length == expected.checkoutItems.length &&
        expected.checkoutItems.every(
          (item) => selected.any(
            (entry) =>
                entry.id == item.id &&
                entry.quantity == item.quantity &&
                entry.lineTotalRial == item.lineTotalRial,
          ),
        );
  }

  BackendDeliveryAddress _deliveryAddress(OrderCustomerDetails customer) {
    return BackendDeliveryAddress(
      fullName: customer.fullName.trim(),
      phone: customer.mobile,
      province: customer.province,
      city: customer.city,
      address: customer.address,
      postalCode: customer.postalCode.isEmpty ? null : customer.postalCode,
      latitude: _mapAddress?.latitude,
      longitude: _mapAddress?.longitude,
    );
  }

  Future<String?> _openGateway(
    CartState expected,
    PaymentDetails details,
  ) async {
    if (!mounted || _gatewayOpen) return null;
    if (!_unchanged(expected, shippingHundredths: expected.charges)) {
      AppToast.warning(context, OrderInformationStrings.cartChanged);
      return null;
    }
    _gatewayOpen = true;
    try {
      return await Navigator.of(context).push<String>(
        MaterialPageRoute(
          builder: (_) => PaymentGatewayScreen(
            details: details,
            method: context.read<CartCubit>().state.method,
            successReturnLabel: widget.successReturnLabel,
          ),
        ),
      );
    } finally {
      _gatewayOpen = false;
    }
  }

  Future<String?> _placeBackendOrder({
    required CartState expected,
    required OrderCustomerDetails customer,
    required bool acceptPriceChanges,
    required int shippingHundredths,
  }) async {
    final cart = context.read<CartCubit>();
    final checkout = context.read<CheckoutCubit>();
    await cart.refresh();
    if (!mounted || cart.isClosed) return null;

    if (!_unchanged(expected, shippingHundredths: shippingHundredths)) {
      AppToast.warning(context, OrderInformationStrings.cartChanged);
      return null;
    }

    checkout.rememberReviewedScope(checkoutIds: cart.state.checkoutIds);
    cart.setMethod(PaymentMethod.cashOnDelivery);

    final blockers = checkout.blockersFor(
      items: cart.state.items,
      checkoutIds: cart.state.checkoutIds,
      paymentMethod: PaymentMethod.cashOnDelivery,
    );
    if (blockers.isNotEmpty) {
      AppToast.warning(context, checkoutBlockerMessage(blockers.first));
      return null;
    }

    final plan = resolveCheckoutPlacement(
      items: cart.state.items,
      checkoutIds: cart.state.checkoutIds,
    );
    if (plan == null) {
      AppToast.warning(context, OrderInformationStrings.checkoutBlockedPartial);
      return null;
    }

    final result = await checkout.place(
      items: cart.state.items,
      checkoutIds: cart.state.checkoutIds,
      address: plan.hasProducts ? _deliveryAddress(customer) : null,
      paymentMethod: PaymentMethod.cashOnDelivery,
      acceptPriceChanges: acceptPriceChanges,
    );
    if (!mounted) return null;

    if (result != null) {
      await cart.applyServerCart(result.cart);
      if (!mounted) return null;
      final history = context.read<OrderHistoryCubit>();
      if (history.state.tab != BackendOrderListTab.all) {
        await history.setTab(BackendOrderListTab.all);
      } else {
        await history.refresh();
      }
      if (!mounted) return null;
      final buyerId = context.read<SessionCubit>().state.userId;
      if (buyerId != null && buyerId.isNotEmpty) {
        for (final order in result.orders) {
          history.upsertOrder(
            cartOrderFromListItem(order, buyerUserId: buyerId),
          );
        }
      }
      context.read<OwnPostsCubit?>()?.refresh();
      context.read<FeedCubit?>()?.refresh();
      AppToast.success(context, OrderInformationStrings.orderPlaced);
      return result.orders.isEmpty ? null : result.orders.first.id;
    }

    final state = checkout.state;
    if (state.priceChanged) {
      await cart.refresh();
      if (!mounted) return null;
      final agreed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(
            OrderInformationStrings.checkoutPriceChanged,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          content: Text(
            cartMoney(
              context.read<CartCubit>().state.subtotal -
                  context.read<CartCubit>().state.discount +
                  shippingHundredths,
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                CartStrings.cancel,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                CartStrings.done,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      );
      checkout.clearPriceChanged();
      if (!mounted || agreed != true) return null;
      checkout.rememberReviewedScope(
        checkoutIds: context.read<CartCubit>().state.checkoutIds,
      );
      return _placeBackendOrder(
        expected: context.read<CartCubit>().state,
        customer: customer,
        acceptPriceChanges: true,
        shippingHundredths: shippingHundredths,
      );
    }

    if (state.stockConflicts.isNotEmpty) {
      AppToast.warning(
        context,
        OrderInformationStrings.checkoutBlockedProblems,
      );
      await cart.refresh();
      return null;
    }

    if (state.unresolved) {
      AppToast.warning(
        context,
        OrderInformationStrings.checkoutBlockedUnresolved,
      );
      return null;
    }

    if (state.lastError != null) {
      final blocker = CheckoutBlocker.values
          .where((value) => value.name == state.lastError)
          .firstOrNull;
      AppToast.warning(
        context,
        blocker == null ? state.lastError! : checkoutBlockerMessage(blocker),
      );
    }
    return null;
  }

  Future<void> _checkout() async {
    if (_openingPayment || !_form.currentState!.validate()) return;
    final cart = context.read<CartCubit>();
    final selected = cart.state;
    if (selected.loading || selected.checkoutItems.isEmpty) {
      AppToast.warning(context, OrderInformationStrings.emptyCheckout);
      return;
    }

    if (cart.remote) {
      final checkout = context.read<CheckoutCubit>();
      await checkout.ensureSettings();
      if (!mounted) return;

      final plan = resolveCheckoutPlacement(
        items: selected.items,
        checkoutIds: selected.checkoutIds,
      );
      if (plan == null) {
        AppToast.warning(
          context,
          OrderInformationStrings.checkoutBlockedPartial,
        );
        return;
      }
      if (plan.hasProducts) {
        if (checkout.state.shippingMethods.isEmpty) {
          AppToast.warning(
            context,
            OrderInformationStrings.checkoutBlockedShipping,
          );
          return;
        }
        if (checkout.state.selectedShippingMethod == null) {
          await _chooseShipping();
          if (!mounted) return;
          if (checkout.state.selectedShippingMethod == null) {
            AppToast.warning(
              context,
              OrderInformationStrings.checkoutBlockedShipping,
            );
            return;
          }
        }
      }
      if (!checkout.state.supportsCashOnDelivery) {
        AppToast.warning(
          context,
          OrderInformationStrings.checkoutBlockedPayment,
        );
        return;
      }

      final shipping = plan.hasProducts
          ? checkout.state.selectedShippingMethod
          : null;
      final shippingHundredths = shipping == null
          ? 0
          : tomanHundredthsFromRial(shipping.cost);
      final customer = OrderCustomerDetails.fromValues({
        for (final entry in _controllers.entries) entry.key: entry.value.text,
      });
      final details = PaymentDetails(
        total: selected.subtotal - selected.discount + shippingHundredths,
        summary: List.unmodifiable([
          (CartStrings.subtotal, cartMoney(selected.subtotal)),
          (CartStrings.discount, cartMoney(selected.discount)),
          (
            OrderInformationStrings.shippingMethod,
            shipping == null
                ? cartMoney(0)
                : '${shipping.name} · ${cartMoney(shippingHundredths)}',
          ),
        ]),
        address: customer.address,
        phone: customer.mobile,
        customer: customer,
        checkoutId: _checkoutId,
        items: List.unmodifiable(selected.checkoutItems),
      );
      cart.setMethod(PaymentMethod.cashOnDelivery);
      checkout.rememberReviewedScope(checkoutIds: selected.checkoutIds);
      FocusScope.of(context).unfocus();
      setState(() => _openingPayment = true);
      try {
        final orderId = await Navigator.of(context).push<String>(
          MaterialPageRoute(
            builder: (_) => PaymentScreen(
              details: details,
              initialMethod: PaymentMethod.cashOnDelivery,
              methods: const [PaymentMethod.cashOnDelivery],
              confirmLabel: PaymentStrings.placeOrder,
              showEscrow: false,
              onMethodChanged: cart.setMethod,
              onConfirm: () => _placeBackendOrder(
                expected: selected,
                customer: customer,
                acceptPriceChanges: false,
                shippingHundredths: shippingHundredths,
              ),
            ),
          ),
        );
        if (mounted && orderId != null) Navigator.of(context).pop(orderId);
      } finally {
        if (mounted) setState(() => _openingPayment = false);
      }
      return;
    }

    final customer = OrderCustomerDetails.fromValues({
      for (final entry in _controllers.entries) entry.key: entry.value.text,
    });
    final details = PaymentDetails(
      total: selected.total,
      summary: List.unmodifiable([
        (CartStrings.subtotal, cartMoney(selected.subtotal)),
        (CartStrings.discount, cartMoney(selected.discount)),
        (CartStrings.charges, cartMoney(selected.charges)),
      ]),
      address: customer.address,
      phone: customer.mobile,
      customer: customer,
      checkoutId: _checkoutId,
      items: List.unmodifiable(selected.checkoutItems),
    );
    FocusScope.of(context).unfocus();
    setState(() => _openingPayment = true);
    try {
      final orderId = await Navigator.of(context).push<String>(
        MaterialPageRoute(
          builder: (_) => PaymentScreen(
            details: details,
            initialMethod: selected.method,
            onMethodChanged: cart.setMethod,
            onConfirm: () => _openGateway(selected, details),
          ),
        ),
      );
      if (mounted && orderId != null) Navigator.of(context).pop(orderId);
    } finally {
      if (mounted) setState(() => _openingPayment = false);
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<CartCubit, CartState>(
    builder: (context, state) {
      final remote = context.read<CartCubit>().remote;
      final checkout = remote ? context.watch<CheckoutCubit>().state : null;
      final plan = remote
          ? resolveCheckoutPlacement(
              items: state.items,
              checkoutIds: state.checkoutIds,
            )
          : null;
      final shipping = plan != null && plan.hasProducts
          ? checkout?.selectedShippingMethod
          : null;
      final shippingHundredths = shipping == null
          ? (remote ? 0 : state.charges)
          : tomanHundredthsFromRial(shipping.cost);
      final amount = remote
          ? state.subtotal - state.discount + shippingHundredths
          : state.total;
      return Localizations.override(
        context: context,
        locale: const Locale('en'),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Scaffold(
            appBar: OrderInformationHeader(
              amount: cartMoney(amount),
              onBack: () => Navigator.of(context).pop(),
              onCharges: remote ? _chooseShipping : _editCharges,
              chargesTooltip: remote
                  ? OrderInformationStrings.selectShipping
                  : CartStrings.charges,
            ),
            body: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final item in state.checkoutItems)
                          OrderInformationItem(
                            item: item,
                            onQuantityChanged: (quantity) =>
                                _changeQuantity(item, quantity),
                            onEditQuantity: () => _editQuantity(item),
                            // A team's request keeps every seller it was
                            // accepted with.
                            onRemove: remote && !_openingPayment
                                ? () => _remove(item)
                                : null,
                          ),
                        if (remote && plan?.hasProducts == true) ...[
                          const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                            child: Text(
                              shipping == null
                                  ? OrderInformationStrings.selectShipping
                                  : '${shipping.name} · ${cartMoney(shippingHundredths)} ${CartStrings.toman}',
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.ltr,
                              style: AppTextStyles.body,
                            ),
                          ),
                        ],
                        const Divider(height: 1),
                        OrderInformationFields(
                          controllers: _controllers,
                          onMap: _chooseAddress,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            bottomNavigationBar: OrderInformationActions(
              onCancel: () => Navigator.of(context).pop(),
              onCheckout: !_openingPayment && state.checkoutItems.isNotEmpty
                  ? _checkout
                  : null,
            ),
          ),
        ),
      );
    },
  );
}
