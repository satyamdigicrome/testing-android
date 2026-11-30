import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/orders/cubit/checkout_state.dart';

/// Resolves UI [checkoutIds] into a backend-safe placement plan.
///
/// Returns null when the selection is not the whole payable cart and not one
/// or more complete seller groups. Never expands a single line into a seller.
CheckoutPlacementPlan? resolveCheckoutPlacement({
  required List<CartItem> items,
  required Set<String> checkoutIds,
}) {
  if (checkoutIds.isEmpty) return null;

  for (final id in checkoutIds) {
    final match = items.where((item) => item.id == id);
    if (match.isEmpty) return null;
    if (!match.first.payable) return null;
  }

  final payable = [
    for (final item in items)
      if (item.payable) item,
  ];
  if (payable.isEmpty) return null;

  final payableIds = {for (final item in payable) item.id};
  if (checkoutIds.length == payableIds.length &&
      checkoutIds.containsAll(payableIds)) {
    return CheckoutPlacementPlan(items: payable, sellerIds: null);
  }

  final bySeller = <String, List<CartItem>>{};
  for (final item in payable) {
    final sellerId = item.seller?.id;
    if (sellerId == null || sellerId.isEmpty) return null;
    bySeller.putIfAbsent(sellerId, () => []).add(item);
  }

  final selectedSellers = <String>{};
  for (final id in checkoutIds) {
    final item = payable.firstWhere((entry) => entry.id == id);
    final sellerId = item.seller?.id;
    if (sellerId == null || sellerId.isEmpty) return null;
    selectedSellers.add(sellerId);
  }

  final expectedIds = <String>{};
  for (final sellerId in selectedSellers) {
    final group = bySeller[sellerId];
    if (group == null || group.isEmpty) return null;
    for (final item in group) {
      expectedIds.add(item.id);
      if (!checkoutIds.contains(item.id)) return null;
    }
  }

  if (expectedIds.length != checkoutIds.length ||
      !expectedIds.containsAll(checkoutIds)) {
    return null;
  }

  final selectedItems = [
    for (final item in payable)
      if (checkoutIds.contains(item.id)) item,
  ];
  return CheckoutPlacementPlan(
    items: selectedItems,
    sellerIds: selectedSellers.toList(growable: false),
  );
}
