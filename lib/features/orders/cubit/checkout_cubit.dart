import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/orders/cubit/checkout_state.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/orders/data/checkout_scope.dart';
import 'package:hywork/features/orders/data/checkout_unresolved_store.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/payment/models/payment_method.dart';
import 'package:hywork/features/settings/data/api_settings_repository.dart';

/// Checkout submission for `POST /orders`. Independent of CartCubit mutations.
///
/// Does not auto-retry place-orders. Unresolved outcomes block further submits
/// for this account (memory + optional account-scoped flag file).
class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(
    this._orders,
    this._settings, {
    required this.isCurrentAccount,
    this.unresolvedStore,
  }) : super(const CheckoutState()) {
    if (isCurrentAccount() && unresolvedStore != null) {
      unawaited(_restoreUnresolved());
    }
  }

  final ApiOrdersRepository _orders;
  final ApiSettingsRepository _settings;
  final bool Function() isCurrentAccount;
  final CheckoutUnresolvedStore? unresolvedStore;

  int _revision = 0;
  Set<String>? _reviewedCheckoutIds;

  Future<void> _restoreUnresolved() async {
    final store = unresolvedStore;
    if (store == null || isClosed || !isCurrentAccount()) return;
    final unresolved = await store.read();
    if (isClosed || !isCurrentAccount() || !unresolved) return;
    emit(state.copyWith(unresolved: true));
  }

  Future<void> _setUnresolved(bool value) async {
    if (!isClosed) emit(state.copyWith(unresolved: value));
    await unresolvedStore?.write(value);
  }

  Future<void> ensureSettings() async {
    if (!isCurrentAccount()) return;
    if (state.settings != null || state.settingsLoading) return;
    await loadSettings();
  }

  Future<void> loadSettings() async {
    if (!isCurrentAccount()) return;
    final revision = ++_revision;
    emit(
      state.copyWith(
        settingsLoading: true,
        settingsError: false,
        clearLastError: true,
      ),
    );
    try {
      final settings = await _settings.getSettings();
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      String? shippingKey = state.selectedShippingKey;
      final methods = settings.shippingMethods;
      if (shippingKey != null &&
          !methods.any((method) => method.key == shippingKey)) {
        shippingKey = null;
      }
      if (shippingKey == null && methods.length == 1) {
        shippingKey = methods.first.key;
      }
      emit(
        state.copyWith(
          settings: settings,
          settingsLoading: false,
          settingsError: false,
          selectedShippingKey: shippingKey,
          clearShippingKey: shippingKey == null,
        ),
      );
    } on SettingsApiException {
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      emit(
        state.copyWith(
          clearSettings: true,
          clearShippingKey: true,
          settingsLoading: false,
          settingsError: true,
        ),
      );
    } on FormatException {
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      emit(
        state.copyWith(
          clearSettings: true,
          clearShippingKey: true,
          settingsLoading: false,
          settingsError: true,
        ),
      );
    }
  }

  void selectShippingMethod(String key) {
    if (!isCurrentAccount() || isClosed) return;
    if (!state.shippingMethods.any((method) => method.key == key)) return;
    emit(state.copyWith(selectedShippingKey: key));
  }

  /// Snapshot the buyer-reviewed cart scope before navigating to payment.
  void rememberReviewedScope({required Set<String> checkoutIds}) {
    if (!isCurrentAccount()) return;
    _reviewedCheckoutIds = Set.unmodifiable(checkoutIds);
  }

  List<CheckoutBlocker> blockersFor({
    required List<CartItem> items,
    required Set<String> checkoutIds,
    required PaymentMethod paymentMethod,
  }) {
    final blockers = <CheckoutBlocker>[];
    if (state.unresolved || state.submitting) {
      blockers.add(CheckoutBlocker.unresolvedSubmission);
    }
    if (state.settingsError || state.settings == null) {
      blockers.add(CheckoutBlocker.settingsUnavailable);
    } else if (!state.supportsCashOnDelivery) {
      blockers.add(CheckoutBlocker.paymentUnsupported);
    }
    if (paymentMethod != PaymentMethod.cashOnDelivery) {
      blockers.add(CheckoutBlocker.paymentMethod);
    }

    final plan = resolveCheckoutPlacement(
      items: items,
      checkoutIds: checkoutIds,
    );
    if (plan == null) {
      if (checkoutIds.any(
        (id) => items.any((item) => item.id == id && !item.payable),
      )) {
        blockers.add(CheckoutBlocker.problematicItems);
      } else {
        blockers.add(CheckoutBlocker.partialLineSelection);
      }
    } else if (plan.hasProducts) {
      if (state.shippingMethods.isEmpty ||
          state.selectedShippingMethod == null) {
        blockers.add(CheckoutBlocker.shippingSelection);
      }
    }

    final reviewed = _reviewedCheckoutIds;
    if (reviewed != null &&
        (reviewed.length != checkoutIds.length ||
            !reviewed.containsAll(checkoutIds))) {
      blockers.add(CheckoutBlocker.scopeChanged);
    }
    return blockers;
  }

  /// Places COD orders when every safety gate passes.
  ///
  /// [acceptPriceChanges] must stay false until the buyer confirms new prices.
  Future<PlaceOrdersResult?> place({
    required List<CartItem> items,
    required Set<String> checkoutIds,
    required BackendDeliveryAddress? address,
    required PaymentMethod paymentMethod,
    String? buyerNote,
    bool acceptPriceChanges = false,
  }) async {
    if (isClosed || !isCurrentAccount()) return null;
    if (state.submitting || state.unresolved) return null;

    final gates = blockersFor(
      items: items,
      checkoutIds: checkoutIds,
      paymentMethod: paymentMethod,
    );
    if (gates.isNotEmpty) {
      emit(
        state.copyWith(
          lastError: gates.first.name,
          clearPlacement: true,
          priceChanged: false,
          stockConflicts: const [],
        ),
      );
      return null;
    }

    final plan = resolveCheckoutPlacement(
      items: items,
      checkoutIds: checkoutIds,
    );
    if (plan == null) return null;

    String? shippingMethod;
    BackendDeliveryAddress? delivery = address;
    if (plan.hasProducts) {
      final shipping = state.selectedShippingMethod;
      if (shipping == null || delivery == null) {
        emit(state.copyWith(lastError: CheckoutBlocker.shippingSelection.name));
        return null;
      }
      shippingMethod = shipping.key;
    } else {
      delivery = null;
      shippingMethod = null;
    }

    final revision = ++_revision;
    emit(
      state.copyWith(
        submitting: true,
        clearLastError: true,
        priceChanged: false,
        stockConflicts: const [],
        clearPlacement: true,
      ),
    );

    try {
      final result = await _orders.placeOrders(
        PlaceOrdersRequest(
          sellerIds: plan.sellerIds,
          shippingMethod: shippingMethod,
          address: delivery,
          buyerNote: buyerNote,
          paymentMethod: BackendOrderPaymentMethod.cashOnDelivery,
          acceptPriceChanges: acceptPriceChanges,
        ),
      );
      if (isClosed || revision != _revision || !isCurrentAccount()) {
        return null;
      }
      await _setUnresolved(false);
      if (isClosed || !isCurrentAccount()) return null;
      emit(
        state.copyWith(
          submitting: false,
          unresolved: false,
          placedOrders: result.orders,
          grandTotalRial: result.grandTotal,
        ),
      );
      _reviewedCheckoutIds = null;
      return result;
    } on OrdersApiException catch (error) {
      if (isClosed || revision != _revision || !isCurrentAccount()) {
        return null;
      }
      if (error.isNetwork) {
        await _setUnresolved(true);
        if (isClosed || !isCurrentAccount()) return null;
        emit(
          state.copyWith(
            submitting: false,
            unresolved: true,
            lastError: error.message,
          ),
        );
        return null;
      }
      emit(
        state.copyWith(
          submitting: false,
          lastError: error.message,
          priceChanged: error.isPriceChanged,
          stockConflicts: error.cartItemConflicts,
        ),
      );
      return null;
    } on FormatException catch (error) {
      if (isClosed || revision != _revision || !isCurrentAccount()) {
        return null;
      }
      await _setUnresolved(true);
      if (isClosed || !isCurrentAccount()) return null;
      emit(
        state.copyWith(
          submitting: false,
          unresolved: true,
          lastError: error.message,
        ),
      );
      return null;
    }
  }

  void clearPriceChanged() {
    if (!isClosed) {
      emit(state.copyWith(priceChanged: false, stockConflicts: const []));
    }
  }
}
