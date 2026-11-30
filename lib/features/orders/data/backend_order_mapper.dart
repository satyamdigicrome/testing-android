import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/features/cart/models/cart_order.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';
import 'package:hywork/features/payment/models/order_customer_details.dart';
import 'package:hywork/features/payment/models/payment_method.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/models/post/post_unit.dart';

/// Maps backend buyer orders into existing history and invoice widgets.
///
/// Monetary amounts stay in rial on the item until presentation via
/// [tomanHundredthsFromRial]. Do not treat COD placement as online payment.
CartOrder cartOrderFromListItem(
  BackendOrderListItem order, {
  required String buyerUserId,
}) {
  final seller = order.seller;
  final items = [
    for (final item in order.items)
      _previewItem(
        item,
        isService: order.postType == BackendCartListingType.service,
        seller: seller,
      ),
  ];
  return CartOrder(
    id: order.id,
    createdAt: order.placedAt,
    items: items,
    method: _paymentMethod(order.paymentMethod, order.unknownPaymentMethod),
    charges: tomanHundredthsFromRial(order.shippingCost),
    status: cartOrderStatusFromBackend(order.status, order.unknownStatus),
    seller: seller == null ? null : _party(seller),
    customerId: buyerUserId,
    invoiceId: order.orderNumber,
    address: order.city,
    isBackendOrder: true,
    itemsAmountRial: order.itemsAmount,
    totalRial: order.finalAmount,
    timeline: _timeline(order),
  );
}

/// Seller sales card from `GET /orders/sales`. Buyer is the counterparty.
CartOrder cartOrderFromSalesListItem(
  BackendOrderListItem order, {
  required String sellerUserId,
}) {
  final buyer = order.buyer;
  final sellerParty =
      order.seller ??
      BackendOrderParty(
        id: sellerUserId,
        name: null,
        username: null,
        avatarUrl: null,
        verified: false,
      );
  final items = [
    for (final item in order.items)
      _previewItem(
        item,
        isService: order.postType == BackendCartListingType.service,
        seller: sellerParty,
      ),
  ];
  return CartOrder(
    id: order.id,
    createdAt: order.placedAt,
    items: items,
    method: _paymentMethod(order.paymentMethod, order.unknownPaymentMethod),
    charges: tomanHundredthsFromRial(order.shippingCost),
    status: cartOrderStatusFromBackend(order.status, order.unknownStatus),
    seller: _party(sellerParty),
    buyer: buyer == null ? null : _party(buyer),
    customerId: buyer?.id,
    invoiceId: order.orderNumber,
    address: order.city,
    isBackendOrder: true,
    itemsAmountRial: order.itemsAmount,
    totalRial: order.finalAmount,
    timeline: _timeline(order),
  );
}

CartOrder cartOrderFromDetail(BackendOrderDetail order) {
  final seller = _party(order.seller);
  final buyer = _party(order.buyer);
  final address = order.address;
  return CartOrder(
    id: order.id,
    createdAt: order.placedAt,
    items: [
      for (final item in order.items)
        _detailItem(
          item,
          isService: order.postType == BackendCartListingType.service,
          seller: seller,
        ),
    ],
    method: _paymentMethod(order.paymentMethod, order.unknownPaymentMethod),
    charges: tomanHundredthsFromRial(order.shippingCost),
    status: cartOrderStatusFromBackend(order.status, order.unknownStatus),
    seller: seller,
    buyer: buyer,
    customerId: order.buyer.id,
    invoiceId: order.orderNumber,
    address: address?.address ?? order.shippingMethod,
    phone: address?.phone,
    customer: address == null
        ? null
        : OrderCustomerDetails(
            name: address.fullName,
            surname: '',
            mobile: address.phone,
            city: address.city,
            province: address.province,
            address: address.address,
            postalCode: address.postalCode ?? '',
          ),
    isBackendOrder: true,
    itemsAmountRial: order.itemsAmount,
    totalRial: order.finalAmount,
    timeline: {
      for (final entry in order.timeline)
        ?cartOrderStatusFromBackend(entry.status, entry.unknownStatus):
            entry.at,
      if (order.shippedAt != null) CartOrderStatus.shipped: order.shippedAt!,
      if (order.deliveredAt != null)
        CartOrderStatus.awaitingConfirmation: order.deliveredAt!,
      if (order.completedAt != null)
        CartOrderStatus.completed: order.completedAt!,
      if (order.cancelledAt != null)
        CartOrderStatus.canceled: order.cancelledAt!,
    },
  );
}

CartOrderStatus? cartOrderStatusFromBackend(
  BackendOrderStatus? status,
  String? unknownStatus,
) {
  if (status != null) {
    return switch (status) {
      BackendOrderStatus.pendingPayment => CartOrderStatus.pendingPay,
      BackendOrderStatus.placed => CartOrderStatus.placed,
      BackendOrderStatus.shipped => CartOrderStatus.shipped,
      BackendOrderStatus.awaitingConfirmation =>
        CartOrderStatus.awaitingConfirmation,
      BackendOrderStatus.completed => CartOrderStatus.completed,
      BackendOrderStatus.disputed => CartOrderStatus.disputed,
      BackendOrderStatus.cancelled => CartOrderStatus.canceled,
      BackendOrderStatus.refunded => CartOrderStatus.refunded,
    };
  }
  // Neutral label for unknown future statuses — never paid/completed/cancelled.
  if (unknownStatus != null && unknownStatus.isNotEmpty) {
    return CartOrderStatus.unknown;
  }
  return null;
}

CartItem _previewItem(
  BackendOrderListPreviewItem item, {
  required bool isService,
  required BackendOrderParty? seller,
}) {
  final lineTotal = item.unitPrice * item.quantity;
  return CartItem(
    id: item.postId ?? 'preview-${item.title.hashCode}',
    title: item.title,
    category: '',
    unitPrice: 0,
    discountPerUnit: 0,
    quantity: item.quantity * 100,
    imageUrl: item.image,
    isService: isService,
    seller: seller == null ? null : _party(seller),
    payable: true,
    listPriceRial: item.unitPrice,
    finalPriceRial: item.unitPrice,
    lineTotalRial: lineTotal,
    backendUnit: null,
  );
}

CartItem _detailItem(
  BackendOrderDetailItem item, {
  required bool isService,
  required PostSeller seller,
}) {
  return CartItem(
    id: item.postId ?? item.id,
    title: item.title,
    category: '',
    unit: null,
    unitPrice: 0,
    discountPerUnit: 0,
    quantity: item.quantity * 100,
    imageUrl: item.image,
    isService: isService,
    seller: seller,
    payable: true,
    listPriceRial: item.unitPrice,
    finalPriceRial: item.unitPrice,
    lineTotalRial: item.lineTotal,
    backendUnit: _unitLabel(item.unit),
  );
}

PaymentMethod _paymentMethod(
  BackendOrderPaymentMethod? method,
  String? unknownPaymentMethod,
) {
  if (method != null) {
    return switch (method) {
      BackendOrderPaymentMethod.cashOnDelivery => PaymentMethod.cashOnDelivery,
      BackendOrderPaymentMethod.online => PaymentMethod.online,
    };
  }
  // Do not invent COD or a bank when the server omitted / sent an unknown value.
  if (unknownPaymentMethod != null && unknownPaymentMethod.isNotEmpty) {
    return PaymentMethod.unknown;
  }
  return PaymentMethod.unknown;
}

PostSeller _party(BackendOrderParty party) => PostSeller(
  id: party.id,
  name: party.name ?? '',
  avatarAsset: party.avatarUrl ?? '',
  username: party.username ?? '',
);

Map<CartOrderStatus, DateTime> _timeline(BackendOrderListItem order) => {
  if (order.status != null)
    ?cartOrderStatusFromBackend(order.status, order.unknownStatus):
        order.placedAt,
  if (order.shippedAt != null) CartOrderStatus.shipped: order.shippedAt!,
  if (order.deliveredAt != null)
    CartOrderStatus.awaitingConfirmation: order.deliveredAt!,
  if (order.completedAt != null) CartOrderStatus.completed: order.completedAt!,
  if (order.cancelledAt != null) CartOrderStatus.canceled: order.cancelledAt!,
};

String? _unitLabel(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return null;
  return PostUnit.fromName(text)?.label ?? text;
}
