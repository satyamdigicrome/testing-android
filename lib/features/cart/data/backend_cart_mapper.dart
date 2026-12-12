import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/models/post/post_unit.dart';

List<CartItem> cartItemsFromBackend(BackendCart cart) {
  final items = <CartItem>[];
  for (final group in cart.sellers) {
    for (final line in group.items) {
      items.add(_line(line, group));
    }
  }
  return items;
}

CartItem _line(BackendCartItem line, BackendCartSellerGroup group) {
  final seller = group.seller;
  final stock = line.stock;
  final cap = stock == null ? 99 : stock.clamp(0, 99);
  return CartItem(
    id: line.postId,
    cartLineId: line.id,
    title: line.title,
    category: '',
    unitPrice: 0,
    discountPerUnit: 0,
    quantity: line.quantity * 100,
    maxQuantity: cap * 100,
    imageUrl: line.image,
    isService: line.isService,
    seller: PostSeller(
      id: seller.id,
      name: seller.name ?? '',
      avatarAsset: seller.avatarUrl ?? '',
      username: seller.username ?? '',
    ),
    payable: !line.hasProblem,
    listPriceRial: line.price,
    finalPriceRial: line.finalPrice,
    lineTotalRial: line.lineTotal,
    priceWhenAddedRial: line.priceWhenAdded,
    sellerItemsTotalRial: group.itemsTotal,
    stockUnits: stock,
    backendUnit: _unitLabel(line.unit),
    priceChanged: line.priceChanged,
  );
}

String? _unitLabel(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return null;
  return PostUnit.fromName(text)?.label ?? text;
}
