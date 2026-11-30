// dart format width=100
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/order_information_strings.dart';
import 'package:hywork/features/cart/cubit/cart_cubit.dart';
import 'package:hywork/features/cart/cubit/cart_state.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/orders/cubit/checkout_cubit.dart';
import 'package:hywork/features/orders/cubit/checkout_state.dart';
import 'package:hywork/features/orders/cubit/order_history_cubit.dart';
import 'package:hywork/features/orders/data/checkout_scope.dart';
import 'package:hywork/features/payment/models/payment_method.dart';
import 'package:hywork/features/payment/screens/order_information/order_information_screen.dart';
import 'package:hywork/shared/models/post/post_unit.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

/// Parse Persian, Arabic or Latin numbers without floating point rounding.
int? parseCartAmount(String input) {
  var value = input.trim().replaceAll('٫', '.');
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  for (var digit = 0; digit < 10; digit++) {
    value = value.replaceAll(persian[digit], '$digit').replaceAll(arabic[digit], '$digit');
  }
  if (!RegExp(r'^\d{1,9}(\.\d{1,2})?$').hasMatch(value)) return null;
  final parts = value.split('.');
  return int.parse(parts[0]) * 100 + (parts.length == 1 ? 0 : int.parse(parts[1].padRight(2, '0')));
}

String cartAmountInput(int hundredths) {
  final fraction = hundredths % 100;
  final suffix = fraction.toString().padLeft(2, '0').replaceFirst(RegExp(r'0$'), '');
  return '${hundredths ~/ 100}${fraction == 0 ? '' : '.$suffix'}';
}

String cartMoney(int hundredths) {
  final parts = cartAmountInput(hundredths).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]},',
  );
  return AppStrings.persianDigits('$whole${parts.length == 1 ? '' : '.${parts[1]}'}');
}

String cartQuantity(int hundredths) => AppStrings.persianDigits(cartAmountInput(hundredths));

/// Resolve known sample IDs in the display language without rewriting stored data.
const _demoIds = {'training-1', 'custom-2', 'training-3', 'training-4', 'custom-5'};

String cartItemTitle(CartItem item) {
  if (_demoIds.contains(item.id)) return CartStrings.training;
  return item.title;
}

String cartItemCategory(CartItem item) {
  if (_demoIds.contains(item.id)) return CartStrings.language;
  return AppStrings.postCategory(item.category);
}

String cartUnit(PostUnit unit, int quantity) => unit.label;

/// Unit text for a cart line. Backend lines show only the supplied unit.
String cartItemUnit(CartItem item) {
  if (item.lineTotalRial != null) return item.backendUnit ?? '';
  final unit = item.unit;
  return unit == null ? '' : cartUnit(unit, item.quantity);
}

String cartItemQuantityLabel(CartItem item) {
  final unit = cartItemUnit(item);
  final quantity = cartQuantity(item.quantity);
  return unit.isEmpty ? quantity : '$quantity $unit';
}

String? cartItemBadgeLabel(CartItem item) {
  if (item.status != null && item.status != CartOrderStatus.pendingPay) {
    return item.status!.label;
  }
  return item.isPreOrder ? CartStrings.preOrder : null;
}

String checkoutBlockerMessage(CheckoutBlocker blocker) => switch (blocker) {
  CheckoutBlocker.partialLineSelection => OrderInformationStrings.checkoutBlockedPartial,
  CheckoutBlocker.shippingSelection => OrderInformationStrings.checkoutBlockedShipping,
  CheckoutBlocker.paymentUnsupported => OrderInformationStrings.checkoutBlockedPayment,
  CheckoutBlocker.paymentMethod => OrderInformationStrings.checkoutBlockedCod,
  CheckoutBlocker.settingsUnavailable => OrderInformationStrings.checkoutBlockedSettings,
  CheckoutBlocker.unresolvedSubmission => OrderInformationStrings.checkoutBlockedUnresolved,
  CheckoutBlocker.problematicItems => OrderInformationStrings.checkoutBlockedProblems,
  CheckoutBlocker.scopeChanged => OrderInformationStrings.cartChanged,
};

Future<void> openCartCheckout(BuildContext context, {String? itemId}) async {
  final cart = context.read<CartCubit>();
  if (cart.state.stage == CartStage.checkout) return;
  cart.checkout(itemId: itemId);
  if (cart.state.stage != CartStage.checkout || cart.state.checkoutItems.isEmpty) {
    return;
  }

  if (cart.remote) {
    final checkout = context.read<CheckoutCubit>();
    await checkout.ensureSettings();
    if (!context.mounted || cart.isClosed) {
      if (!cart.isClosed) cart.back();
      return;
    }
    final plan = resolveCheckoutPlacement(
      items: cart.state.items,
      checkoutIds: cart.state.checkoutIds,
    );
    if (plan == null) {
      AppToast.warning(context, OrderInformationStrings.checkoutBlockedPartial);
      cart.back();
      return;
    }
    final blockers = checkout.blockersFor(
      items: cart.state.items,
      checkoutIds: cart.state.checkoutIds,
      paymentMethod: PaymentMethod.cashOnDelivery,
    );
    // Allow opening the information form for review, but surface hard scope /
    // unresolved blockers immediately.
    final hard = blockers.where(
      (blocker) =>
          blocker == CheckoutBlocker.partialLineSelection ||
          blocker == CheckoutBlocker.unresolvedSubmission ||
          blocker == CheckoutBlocker.problematicItems,
    );
    if (hard.isNotEmpty) {
      AppToast.warning(context, checkoutBlockerMessage(hard.first));
      cart.back();
      return;
    }
    checkout.rememberReviewedScope(checkoutIds: cart.state.checkoutIds);
  }

  try {
    final orderId = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const OrderInformationScreen()));
    if (orderId != null && context.mounted && !cart.isClosed) {
      cart.selectTab(CartTab.history);
      context.read<OrderHistoryCubit>().ensureLoaded();
      await context.read<OrderHistoryCubit>().refresh();
    }
  } finally {
    if (!cart.isClosed) cart.back();
  }
}
