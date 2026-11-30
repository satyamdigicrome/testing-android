// dart format width=100
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/models/post/post_unit.dart';

/// Stable stored names; the menu filters these values without changing orders.
enum CartOrderStatus {
  paid(CartStrings.paid),
  pendingApproval(CartStrings.pendingApproval),
  canceled(CartStrings.canceled),
  unsuccessful(CartStrings.unsuccessful),
  pendingPay(CartStrings.pendingPay),
  failed(CartStrings.failed),
  refunded(CartStrings.refunded),
  accepted(CartStrings.accepted),
  scheduled(CartStrings.scheduled),
  returned(CartStrings.returned),
  disputed(CartStrings.disputed),
  completed(CartStrings.completed),
  preparing(CartStrings.preparing),
  shipped(CartStrings.shipped),
  inProgress(CartStrings.inProgress),

  /// Backend `placed` (COD order created; not paid online).
  placed(CartStrings.placed),

  /// Backend `awaiting_confirmation`.
  awaitingConfirmation(CartStrings.awaitingConfirmation),

  /// Unknown future backend status — not treated as paid or completed.
  unknown(CartStrings.orderStatusUnknown);

  const CartOrderStatus(this.label);
  final String label;
  static CartOrderStatus? fromName(String? name) {
    for (final status in values) {
      if (status.name == name) return status;
    }
    return null;
  }
}

/// Prices are whole toman; quantities use hundredths (250 means 2.5 units).
/// Totals therefore stay exact integer hundredths of a toman.
class CartItem {
  const CartItem({
    required this.id,
    required this.title,
    required this.category,
    this.unit,
    required this.unitPrice,
    this.quantity = 100,
    this.discountPerUnit = 0,
    this.maxQuantity = 999900,
    this.imageUrl,
    this.isPreOrder = false,
    this.isService = false,
    this.status = CartOrderStatus.pendingPay,
    this.seller,
    this.cartLineId,
    this.payable = true,
    this.listPriceRial,
    this.finalPriceRial,
    this.lineTotalRial,
    this.priceWhenAddedRial,
    this.sellerItemsTotalRial,
    this.stockUnits,
    this.backendUnit,
    this.priceChanged = false,
  });
  final String id, title, category;
  final PostUnit? unit;
  final int unitPrice, quantity, discountPerUnit, maxQuantity;
  final String? imageUrl;
  final bool isPreOrder;
  final bool isService;
  final CartOrderStatus? status;
  final PostSeller? seller;

  /// Backend cart row id. Quantity and delete use this. [id] stays the post id
  /// so existing screens can match a listing without a layout change.
  final String? cartLineId;

  /// Problem lines stay visible but are left out of the payable total.
  final bool payable;

  /// Authoritative rial amounts from the cart API. Null on local preview lines.
  final int? listPriceRial, finalPriceRial, lineTotalRial, priceWhenAddedRial, sellerItemsTotalRial;

  /// Product stock when the server sent it. Null means unknown, not zero.
  final int? stockUnits;

  /// Exact backend unit label. Null means the server sent no usable unit.
  final String? backendUnit;
  final bool priceChanged;
  bool get wholeUnits {
    if (lineTotalRial != null) return true;
    final current = unit;
    if (current == null) return true;
    return current != PostUnit.kilogram &&
        current != PostUnit.hour &&
        current != PostUnit.meter &&
        current != PostUnit.centimeter &&
        current != PostUnit.day;
  }

  int get subtotal {
    final line = lineTotalRial;
    final list = listPriceRial;
    if (line != null && list != null && quantity % 100 == 0) {
      final gross = tomanHundredthsFromRial(list * (quantity ~/ 100));
      final net = tomanHundredthsFromRial(line);
      return gross > net ? gross : net;
    }
    if (line != null) return tomanHundredthsFromRial(line);
    return unitPrice * quantity;
  }

  int get discount {
    final line = lineTotalRial;
    if (line != null) {
      final gap = subtotal - tomanHundredthsFromRial(line);
      return gap > 0 ? gap : 0;
    }
    return discountPerUnit * quantity;
  }

  int get total {
    final line = lineTotalRial;
    if (line != null) return tomanHundredthsFromRial(line);
    return subtotal - discount;
  }

  bool accepts(int value) => value > 0 && value <= maxQuantity && (!wholeUnits || value % 100 == 0);

  CartItem withQuantity(int value, {PostSeller? seller}) => CartItem(
    id: id,
    title: title,
    category: category,
    unit: unit,
    unitPrice: unitPrice,
    quantity: value,
    discountPerUnit: discountPerUnit,
    maxQuantity: maxQuantity,
    imageUrl: imageUrl,
    isPreOrder: isPreOrder,
    isService: isService,
    status: status,
    seller: seller ?? this.seller,
    cartLineId: cartLineId,
    payable: payable,
    listPriceRial: listPriceRial,
    finalPriceRial: finalPriceRial,
    lineTotalRial: lineTotalRial,
    priceWhenAddedRial: priceWhenAddedRial,
    sellerItemsTotalRial: sellerItemsTotalRial,
    stockUnits: stockUnits,
    backendUnit: backendUnit,
    priceChanged: priceChanged,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'unit': unit?.name,
    'unitPrice': unitPrice,
    'quantity': quantity,
    'discountPerUnit': discountPerUnit,
    'maxQuantity': maxQuantity,
    'imageUrl': imageUrl,
    'isPreOrder': isPreOrder,
    'isService': isService,
    'status': status?.name,
    if (seller != null) 'seller': seller!.toJson(),
    if (cartLineId != null) 'cartLineId': cartLineId,
    'payable': payable,
  };
  factory CartItem.fromJson(Map<String, dynamic> json) {
    final unit = PostUnit.fromName(json['unit'] as String?);
    if (unit == null) throw const FormatException('Unknown cart unit');
    final item = CartItem(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      unit: unit,
      unitPrice: json['unitPrice'] as int,
      quantity: json['quantity'] as int,
      discountPerUnit: json['discountPerUnit'] as int,
      maxQuantity: json['maxQuantity'] as int,
      imageUrl: json['imageUrl'] as String?,
      isPreOrder: json['isPreOrder'] as bool,
      // Older local carts predate the explicit type flag. Only known service
      // categories are migrated; unit labels alone never imply a service.
      isService:
          json['isService'] as bool? ??
          const {
            'services',
            'service',
            'خدمات',
            'خدمات لوله‌کشی',
            'plumbing services',
          }.contains((json['category'] as String).trim().toLowerCase()),
      status: json.containsKey('status')
          ? CartOrderStatus.fromName(json['status'] as String?)
          : CartOrderStatus.pendingPay,
      seller: json['seller'] == null
          ? null
          : PostSeller.fromJson(Map<String, dynamic>.from(json['seller'] as Map)),
      cartLineId: json['cartLineId'] as String?,
      payable: json['payable'] as bool? ?? true,
    );
    if (!item.accepts(item.quantity) ||
        item.unitPrice < 0 ||
        item.discountPerUnit < 0 ||
        item.discountPerUnit > item.unitPrice) {
      throw const FormatException('Invalid cart item');
    }
    return item;
  }
}
