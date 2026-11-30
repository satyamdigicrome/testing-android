import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/settings/domain/backend_settings.dart';

enum CheckoutBlocker {
  /// Selected cart lines are not a whole cart or exact seller group.
  partialLineSelection,

  /// Products need a shipping method and none is selected/available.
  shippingSelection,

  /// Settings omit cash_on_delivery.
  paymentUnsupported,

  /// Settings failed to load.
  settingsUnavailable,

  /// A previous place-orders call has no confirmed outcome.
  unresolvedSubmission,

  /// Checkout selection includes problem / unpaid lines.
  problematicItems,

  /// Cart no longer matches the reviewed snapshot.
  scopeChanged,

  /// Payment method is not cash on delivery.
  paymentMethod,
}

class CheckoutPlacementPlan {
  const CheckoutPlacementPlan({required this.items, this.sellerIds});

  /// Null [sellerIds] means the whole cart (omit the field).
  final List<String>? sellerIds;
  final List<CartItem> items;

  bool get hasProducts => items.any((item) => !item.isService);
  bool get serviceOnly =>
      items.isNotEmpty && items.every((item) => item.isService);
}

class CheckoutState {
  const CheckoutState({
    this.settings,
    this.settingsLoading = false,
    this.settingsError = false,
    this.selectedShippingKey,
    this.submitting = false,
    this.unresolved = false,
    this.lastError,
    this.priceChanged = false,
    this.stockConflicts = const [],
    this.placedOrders = const [],
    this.grandTotalRial,
  });

  final BackendSettings? settings;
  final bool settingsLoading;
  final bool settingsError;
  final String? selectedShippingKey;
  final bool submitting;
  final bool unresolved;
  final String? lastError;
  final bool priceChanged;
  final List<OrdersCartItemConflict> stockConflicts;
  final List<BackendOrderListItem> placedOrders;
  final int? grandTotalRial;

  bool get supportsCashOnDelivery {
    final methods = settings?.paymentMethods;
    if (methods == null) return false;
    return methods.contains('cash_on_delivery');
  }

  List<BackendShippingMethod> get shippingMethods =>
      settings?.shippingMethods ?? const [];

  BackendShippingMethod? get selectedShippingMethod {
    final key = selectedShippingKey;
    if (key == null) return null;
    for (final method in shippingMethods) {
      if (method.key == key) return method;
    }
    return null;
  }

  CheckoutState copyWith({
    BackendSettings? settings,
    bool clearSettings = false,
    bool? settingsLoading,
    bool? settingsError,
    String? selectedShippingKey,
    bool clearShippingKey = false,
    bool? submitting,
    bool? unresolved,
    String? lastError,
    bool clearLastError = false,
    bool? priceChanged,
    List<OrdersCartItemConflict>? stockConflicts,
    List<BackendOrderListItem>? placedOrders,
    int? grandTotalRial,
    bool clearPlacement = false,
  }) {
    return CheckoutState(
      settings: clearSettings ? null : (settings ?? this.settings),
      settingsLoading: settingsLoading ?? this.settingsLoading,
      settingsError: settingsError ?? this.settingsError,
      selectedShippingKey: clearShippingKey
          ? null
          : (selectedShippingKey ?? this.selectedShippingKey),
      submitting: submitting ?? this.submitting,
      unresolved: unresolved ?? this.unresolved,
      lastError: clearLastError ? null : (lastError ?? this.lastError),
      priceChanged: priceChanged ?? this.priceChanged,
      stockConflicts: stockConflicts ?? this.stockConflicts,
      placedOrders: clearPlacement
          ? const []
          : (placedOrders ?? this.placedOrders),
      grandTotalRial: clearPlacement
          ? null
          : (grandTotalRial ?? this.grandTotalRial),
    );
  }
}
