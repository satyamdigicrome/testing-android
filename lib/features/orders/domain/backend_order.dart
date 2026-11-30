import 'package:hywork/features/cart/domain/backend_cart.dart';

/// Checkout body for `POST /orders`.
///
/// Omit [sellerIds] to order the whole cart. An empty list is rejected by the
/// repository — the server has no cart-line selection field, only sellers.
///
/// [shippingMethod] and [address] are required by the server when the cart
/// still has products. Service-only carts need neither.
///
/// [acceptPriceChanges] must stay false until the buyer explicitly confirms.
class PlaceOrdersRequest {
  const PlaceOrdersRequest({
    this.sellerIds,
    this.shippingMethod,
    this.address,
    this.buyerNote,
    this.paymentMethod = BackendOrderPaymentMethod.cashOnDelivery,
    this.acceptPriceChanges = false,
  });

  final List<String>? sellerIds;
  final String? shippingMethod;
  final BackendDeliveryAddress? address;
  final String? buyerNote;

  /// Request enum currently allows only cash on delivery.
  final BackendOrderPaymentMethod paymentMethod;
  final bool acceptPriceChanges;

  Map<String, dynamic> toJson() {
    final body = <String, dynamic>{
      'paymentMethod': paymentMethod.wire,
      'acceptPriceChanges': acceptPriceChanges,
    };
    final sellers = sellerIds;
    if (sellers != null) body['sellerIds'] = sellers;
    final shipping = shippingMethod?.trim();
    if (shipping != null && shipping.isNotEmpty) {
      body['shippingMethod'] = shipping;
    }
    if (address != null) body['address'] = address!.toJson();
    final note = buyerNote?.trim();
    if (note != null && note.isNotEmpty) body['buyerNote'] = note;
    return body;
  }
}

/// Delivery address for checkout and order detail.
class BackendDeliveryAddress {
  const BackendDeliveryAddress({
    required this.fullName,
    required this.phone,
    required this.province,
    required this.city,
    required this.address,
    this.postalCode,
    this.latitude,
    this.longitude,
  });

  final String fullName;
  final String phone;
  final String province;
  final String city;
  final String address;
  final String? postalCode;
  final num? latitude;
  final num? longitude;

  Map<String, dynamic> toJson() {
    final body = <String, dynamic>{
      'fullName': fullName,
      'phone': phone,
      'province': province,
      'city': city,
      'address': address,
    };
    final postal = postalCode?.trim();
    if (postal != null && postal.isNotEmpty) body['postalCode'] = postal;
    if (latitude != null) body['latitude'] = latitude;
    if (longitude != null) body['longitude'] = longitude;
    return body;
  }

  factory BackendDeliveryAddress.fromJson(Map<String, dynamic> json) {
    final fullName = json['fullName'];
    final phone = json['phone'];
    final province = json['province'];
    final city = json['city'];
    final address = json['address'];
    if (fullName is! String ||
        fullName.trim().isEmpty ||
        phone is! String ||
        phone.trim().isEmpty ||
        province is! String ||
        province.trim().isEmpty ||
        city is! String ||
        city.trim().isEmpty ||
        address is! String ||
        address.trim().isEmpty) {
      throw const FormatException('Invalid delivery address.');
    }
    final lat = json['latitude'];
    final lng = json['longitude'];
    if (lat != null && lat is! num) {
      throw const FormatException('Invalid delivery latitude.');
    }
    if (lng != null && lng is! num) {
      throw const FormatException('Invalid delivery longitude.');
    }
    return BackendDeliveryAddress(
      fullName: fullName.trim(),
      phone: phone.trim(),
      province: province.trim(),
      city: city.trim(),
      address: address.trim(),
      postalCode: _optionalText(json['postalCode']),
      latitude: lat as num?,
      longitude: lng as num?,
    );
  }
}

/// Result of `POST /orders`. Amounts are whole rial.
class PlaceOrdersResult {
  const PlaceOrdersResult({
    required this.orders,
    required this.ordersCount,
    required this.grandTotal,
    required this.cart,
  });

  final List<BackendOrderListItem> orders;
  final int ordersCount;

  /// Sum of created order totals in rial.
  final int grandTotal;

  /// Remaining cart after ordered lines were removed.
  final BackendCart cart;

  factory PlaceOrdersResult.fromJson(Map<String, dynamic> json) {
    final orders = json['orders'];
    final cart = json['cart'];
    if (orders is! List || cart is! Map) {
      throw const FormatException('Invalid place-orders response.');
    }
    return PlaceOrdersResult(
      orders: List.unmodifiable([
        for (final order in orders)
          if (order is Map)
            BackendOrderListItem.fromJson(Map<String, dynamic>.from(order))
          else
            throw const FormatException('Invalid placed order.'),
      ]),
      ordersCount: _nonNegativeInt(json['ordersCount'], 'ordersCount'),
      grandTotal: _nonNegativeInt(json['grandTotal'], 'grandTotal'),
      cart: BackendCart.fromJson(Map<String, dynamic>.from(cart)),
    );
  }
}

/// Paginated buyer or seller list from `GET /orders` or `GET /orders/sales`.
class BackendOrderListPage {
  const BackendOrderListPage({
    required this.orders,
    required this.total,
    required this.page,
    required this.limit,
    required this.counts,
  });

  final List<BackendOrderListItem> orders;
  final int total;
  final int page;
  final int limit;
  final BackendOrderListCounts counts;

  factory BackendOrderListPage.fromJson(Map<String, dynamic> json) {
    // GET /orders and GET /orders/sales return `items`. `orders` is only the
    // POST /orders placement payload, parsed by [PlaceOrdersResult].
    final orders = json['items'] ?? json['orders'];
    final counts = json['counts'];
    if (orders is! List || counts is! Map) {
      throw const FormatException('Invalid order list response.');
    }
    return BackendOrderListPage(
      orders: List.unmodifiable([
        for (final order in orders)
          if (order is Map)
            BackendOrderListItem.fromJson(Map<String, dynamic>.from(order))
          else
            throw const FormatException('Invalid order list item.'),
      ]),
      total: _nonNegativeInt(json['total'], 'total'),
      page: _positiveInt(json['page'], 'page'),
      limit: _positiveInt(json['limit'], 'limit'),
      counts: BackendOrderListCounts.fromJson(
        Map<String, dynamic>.from(counts),
      ),
    );
  }
}

/// Tab and status badge counts. Ignores tab/status filters; respects postType.
class BackendOrderListCounts {
  const BackendOrderListCounts({
    required this.all,
    required this.active,
    required this.completed,
    required this.cancelled,
    required this.pendingPayment,
    required this.placed,
    required this.shipped,
    required this.awaitingConfirmation,
    required this.disputed,
    required this.refunded,
  });

  final int all;
  final int active;
  final int completed;
  final int cancelled;
  final int pendingPayment;
  final int placed;
  final int shipped;
  final int awaitingConfirmation;
  final int disputed;
  final int refunded;

  factory BackendOrderListCounts.fromJson(Map<String, dynamic> json) {
    return BackendOrderListCounts(
      all: _nonNegativeInt(json['all'], 'all'),
      active: _nonNegativeInt(json['active'], 'active'),
      completed: _nonNegativeInt(json['completed'], 'completed'),
      cancelled: _nonNegativeInt(json['cancelled'], 'cancelled'),
      pendingPayment: _nonNegativeInt(
        json['pending_payment'],
        'pending_payment',
      ),
      placed: _nonNegativeInt(json['placed'], 'placed'),
      shipped: _nonNegativeInt(json['shipped'], 'shipped'),
      awaitingConfirmation: _nonNegativeInt(
        json['awaiting_confirmation'],
        'awaiting_confirmation',
      ),
      disputed: _nonNegativeInt(json['disputed'], 'disputed'),
      refunded: _nonNegativeInt(json['refunded'], 'refunded'),
    );
  }
}

/// Card summary for list and place-order responses. Amounts are whole rial.
class BackendOrderListItem {
  const BackendOrderListItem({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.unknownStatus,
    required this.postType,
    required this.seller,
    required this.buyer,
    required this.items,
    required this.itemsCount,
    required this.quantity,
    required this.itemsAmount,
    required this.shippingCost,
    required this.finalAmount,
    required this.paymentMethod,
    required this.unknownPaymentMethod,
    required this.shippingMethod,
    required this.trackingCode,
    required this.city,
    required this.dispute,
    required this.placedAt,
    required this.shippedAt,
    required this.deliveredAt,
    required this.completedAt,
    required this.cancelledAt,
  });

  final String id;
  final String orderNumber;
  final BackendOrderStatus? status;
  final String? unknownStatus;
  final BackendCartListingType postType;

  /// Present on buyer lists and place-order results.
  final BackendOrderParty? seller;

  /// Present on seller sales lists.
  final BackendOrderParty? buyer;

  /// Up to three preview rows; [itemsCount] is the full count.
  final List<BackendOrderListPreviewItem> items;
  final int itemsCount;
  final int quantity;
  final int itemsAmount;
  final int shippingCost;
  final int finalAmount;
  final BackendOrderPaymentMethod? paymentMethod;
  final String? unknownPaymentMethod;
  final String? shippingMethod;
  final String? trackingCode;
  final String? city;
  final BackendOrderDisputeRef? dispute;
  final DateTime placedAt;
  final DateTime? shippedAt;
  final DateTime? deliveredAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;

  factory BackendOrderListItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final orderNumber = json['orderNumber'];
    final items = json['items'];
    final placedAt = _dateTime(json['placedAt'], 'placedAt');
    if (id is! String ||
        id.isEmpty ||
        orderNumber is! String ||
        orderNumber.isEmpty ||
        items is! List) {
      throw const FormatException('Invalid order list item.');
    }
    final status = _statusPair(json['status']);
    final payment = _paymentPair(json['paymentMethod']);
    return BackendOrderListItem(
      id: id,
      orderNumber: orderNumber,
      status: status.$1,
      unknownStatus: status.$2,
      postType: BackendCartListingType.parse(json['postType']),
      seller: _optionalParty(json['seller']),
      buyer: _optionalParty(json['buyer']),
      items: List.unmodifiable([
        for (final item in items)
          if (item is Map)
            BackendOrderListPreviewItem.fromJson(
              Map<String, dynamic>.from(item),
            )
          else
            throw const FormatException('Invalid order preview item.'),
      ]),
      itemsCount: _nonNegativeInt(json['itemsCount'], 'itemsCount'),
      quantity: _nonNegativeInt(json['quantity'], 'quantity'),
      itemsAmount: _nonNegativeInt(json['itemsAmount'], 'itemsAmount'),
      shippingCost: _nonNegativeInt(json['shippingCost'], 'shippingCost'),
      finalAmount: _nonNegativeInt(json['finalAmount'], 'finalAmount'),
      paymentMethod: payment.$1,
      unknownPaymentMethod: payment.$2,
      shippingMethod: _optionalText(json['shippingMethod']),
      trackingCode: _optionalText(json['trackingCode']),
      city: _optionalText(json['city']),
      dispute: _optionalDisputeRef(json['dispute']),
      placedAt: placedAt,
      shippedAt: _optionalDateTime(json['shippedAt'], 'shippedAt'),
      deliveredAt: _optionalDateTime(json['deliveredAt'], 'deliveredAt'),
      completedAt: _optionalDateTime(json['completedAt'], 'completedAt'),
      cancelledAt: _optionalDateTime(json['cancelledAt'], 'cancelledAt'),
    );
  }
}

class BackendOrderListPreviewItem {
  const BackendOrderListPreviewItem({
    required this.postId,
    required this.title,
    required this.image,
    required this.quantity,
    required this.unitPrice,
  });

  final String? postId;
  final String title;
  final String? image;
  final int quantity;

  /// Snapshot unit price in rial.
  final int unitPrice;

  factory BackendOrderListPreviewItem.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    if (title is! String || title.isEmpty) {
      throw const FormatException('Invalid order preview item.');
    }
    final postId = json['postId'];
    if (postId != null && postId is! String) {
      throw const FormatException('Invalid order preview post id.');
    }
    return BackendOrderListPreviewItem(
      postId: postId is String && postId.isNotEmpty ? postId : null,
      title: title,
      image: _optionalText(json['image']),
      quantity: _positiveInt(json['quantity'], 'quantity'),
      unitPrice: _nonNegativeInt(json['unitPrice'], 'unitPrice'),
    );
  }
}

/// Full order from detail and mutation responses. Amounts are whole rial.
class BackendOrderDetail {
  const BackendOrderDetail({
    required this.id,
    required this.orderNumber,
    required this.role,
    required this.status,
    required this.unknownStatus,
    required this.postType,
    required this.buyer,
    required this.seller,
    required this.items,
    required this.itemsCount,
    required this.quantity,
    required this.itemsAmount,
    required this.shippingCost,
    required this.finalAmount,
    required this.commission,
    required this.paymentMethod,
    required this.unknownPaymentMethod,
    required this.shippingMethod,
    required this.shippingMethodKey,
    required this.trackingCode,
    required this.address,
    required this.buyerNote,
    required this.cancelReason,
    required this.cancelledBy,
    required this.unknownCancelledBy,
    required this.dispute,
    required this.actions,
    required this.autoCompleteAt,
    required this.timeline,
    required this.placedAt,
    required this.shippedAt,
    required this.deliveredAt,
    required this.completedAt,
    required this.cancelledAt,
  });

  final String id;
  final String orderNumber;
  final BackendOrderRole role;
  final BackendOrderStatus? status;
  final String? unknownStatus;
  final BackendCartListingType postType;
  final BackendOrderParty buyer;
  final BackendOrderParty seller;

  /// Historical line snapshots. Do not replace with live catalog prices.
  final List<BackendOrderDetailItem> items;
  final int itemsCount;
  final int quantity;
  final int itemsAmount;
  final int shippingCost;
  final int finalAmount;
  final BackendOrderCommission? commission;
  final BackendOrderPaymentMethod? paymentMethod;
  final String? unknownPaymentMethod;
  final String? shippingMethod;
  final String? shippingMethodKey;
  final String? trackingCode;
  final BackendDeliveryAddress? address;
  final String? buyerNote;
  final String? cancelReason;
  final BackendOrderActor? cancelledBy;
  final String? unknownCancelledBy;
  final BackendOrderDisputeRef? dispute;
  final BackendOrderActions actions;
  final DateTime? autoCompleteAt;
  final List<BackendOrderTimelineEntry> timeline;
  final DateTime placedAt;
  final DateTime? shippedAt;
  final DateTime? deliveredAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;

  factory BackendOrderDetail.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final orderNumber = json['orderNumber'];
    final buyer = json['buyer'];
    final seller = json['seller'];
    final items = json['items'];
    final actions = json['actions'];
    final timeline = json['timeline'];
    final placedAt = _dateTime(json['placedAt'], 'placedAt');
    if (id is! String ||
        id.isEmpty ||
        orderNumber is! String ||
        orderNumber.isEmpty ||
        buyer is! Map ||
        seller is! Map ||
        items is! List ||
        actions is! Map ||
        timeline is! List) {
      throw const FormatException('Invalid order detail.');
    }
    final status = _statusPair(json['status']);
    final payment = _paymentPair(json['paymentMethod']);
    final cancelled = _actorPair(json['cancelledBy']);
    final address = json['address'];
    final commission = json['commission'];
    return BackendOrderDetail(
      id: id,
      orderNumber: orderNumber,
      role: BackendOrderRole.parse(json['role']),
      status: status.$1,
      unknownStatus: status.$2,
      postType: BackendCartListingType.parse(json['postType']),
      buyer: BackendOrderParty.fromJson(Map<String, dynamic>.from(buyer)),
      seller: BackendOrderParty.fromJson(Map<String, dynamic>.from(seller)),
      items: List.unmodifiable([
        for (final item in items)
          if (item is Map)
            BackendOrderDetailItem.fromJson(Map<String, dynamic>.from(item))
          else
            throw const FormatException('Invalid order item.'),
      ]),
      itemsCount: _nonNegativeInt(json['itemsCount'], 'itemsCount'),
      quantity: _nonNegativeInt(json['quantity'], 'quantity'),
      itemsAmount: _nonNegativeInt(json['itemsAmount'], 'itemsAmount'),
      shippingCost: _nonNegativeInt(json['shippingCost'], 'shippingCost'),
      finalAmount: _nonNegativeInt(json['finalAmount'], 'finalAmount'),
      commission: commission == null
          ? null
          : commission is Map
          ? BackendOrderCommission.fromJson(
              Map<String, dynamic>.from(commission),
            )
          : throw const FormatException('Invalid order commission.'),
      paymentMethod: payment.$1,
      unknownPaymentMethod: payment.$2,
      shippingMethod: _optionalText(json['shippingMethod']),
      shippingMethodKey: _optionalText(json['shippingMethodKey']),
      trackingCode: _optionalText(json['trackingCode']),
      address: address == null
          ? null
          : address is Map
          ? BackendDeliveryAddress.fromJson(Map<String, dynamic>.from(address))
          : throw const FormatException('Invalid order address.'),
      buyerNote: _optionalText(json['buyerNote']),
      cancelReason: _optionalText(json['cancelReason']),
      cancelledBy: cancelled.$1,
      unknownCancelledBy: cancelled.$2,
      dispute: _optionalDisputeRef(json['dispute']),
      actions: BackendOrderActions.fromJson(Map<String, dynamic>.from(actions)),
      autoCompleteAt: _optionalDateTime(
        json['autoCompleteAt'],
        'autoCompleteAt',
      ),
      timeline: List.unmodifiable([
        for (final entry in timeline)
          if (entry is Map)
            BackendOrderTimelineEntry.fromJson(Map<String, dynamic>.from(entry))
          else
            throw const FormatException('Invalid order timeline entry.'),
      ]),
      placedAt: placedAt,
      shippedAt: _optionalDateTime(json['shippedAt'], 'shippedAt'),
      deliveredAt: _optionalDateTime(json['deliveredAt'], 'deliveredAt'),
      completedAt: _optionalDateTime(json['completedAt'], 'completedAt'),
      cancelledAt: _optionalDateTime(json['cancelledAt'], 'cancelledAt'),
    );
  }
}

class BackendOrderDetailItem {
  const BackendOrderDetailItem({
    required this.id,
    required this.postId,
    required this.title,
    required this.image,
    required this.unit,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    required this.review,
    required this.canReview,
  });

  final String id;
  final String? postId;
  final String title;
  final String? image;
  final String? unit;

  /// Snapshot unit price in rial.
  final int unitPrice;
  final int quantity;

  /// Snapshot line total in rial.
  final int lineTotal;
  final BackendOrderItemReview? review;
  final bool canReview;

  factory BackendOrderDetailItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    if (id is! String || id.isEmpty || title is! String || title.isEmpty) {
      throw const FormatException('Invalid order item.');
    }
    if (json['canReview'] is! bool) {
      throw const FormatException('Invalid order item review flag.');
    }
    final postId = json['postId'];
    if (postId != null && postId is! String) {
      throw const FormatException('Invalid order item post id.');
    }
    final review = json['review'];
    return BackendOrderDetailItem(
      id: id,
      postId: postId is String && postId.isNotEmpty ? postId : null,
      title: title,
      image: _optionalText(json['image']),
      unit: _optionalText(json['unit']),
      unitPrice: _nonNegativeInt(json['unitPrice'], 'unitPrice'),
      quantity: _positiveInt(json['quantity'], 'quantity'),
      lineTotal: _nonNegativeInt(json['lineTotal'], 'lineTotal'),
      review: review == null
          ? null
          : review is Map
          ? BackendOrderItemReview.fromJson(Map<String, dynamic>.from(review))
          : throw const FormatException('Invalid order item review.'),
      canReview: json['canReview'] as bool,
    );
  }
}

class BackendOrderItemReview {
  const BackendOrderItemReview({required this.id, required this.rating});

  final String id;
  final int rating;

  factory BackendOrderItemReview.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final rating = json['rating'];
    if (id is! String || id.isEmpty || rating is! int) {
      throw const FormatException('Invalid order item review.');
    }
    return BackendOrderItemReview(id: id, rating: rating);
  }
}

class BackendOrderCommission {
  const BackendOrderCommission({
    required this.rate,
    required this.amount,
    required this.status,
  });

  final num rate;

  /// Commission amount in rial. Seller-only.
  final int amount;
  final String status;

  factory BackendOrderCommission.fromJson(Map<String, dynamic> json) {
    final rate = json['rate'];
    final status = json['status'];
    if (rate is! num || !rate.isFinite || status is! String || status.isEmpty) {
      throw const FormatException('Invalid order commission.');
    }
    return BackendOrderCommission(
      rate: rate,
      amount: _nonNegativeInt(json['amount'], 'amount'),
      status: status,
    );
  }
}

/// Permissions from order detail. Unknown future flags are ignored.
class BackendOrderActions {
  const BackendOrderActions({
    required this.canShip,
    required this.canMarkDelivered,
    required this.canConfirm,
    required this.canCancel,
    this.canDispute,
  });

  final bool canShip;
  final bool canMarkDelivered;
  final bool canConfirm;
  final bool canCancel;

  /// Present in the Disputes tag description; not yet in the OrderDetail schema.
  /// Null means the server omitted it — do not treat that as permission.
  final bool? canDispute;

  factory BackendOrderActions.fromJson(Map<String, dynamic> json) {
    bool flag(String key) {
      final value = json[key];
      if (value == null) return false;
      if (value is! bool) {
        throw FormatException('Invalid order action $key.');
      }
      return value;
    }

    final dispute = json['canDispute'];
    if (dispute != null && dispute is! bool) {
      throw const FormatException('Invalid order action canDispute.');
    }
    return BackendOrderActions(
      canShip: flag('canShip'),
      canMarkDelivered: flag('canMarkDelivered'),
      canConfirm: flag('canConfirm'),
      canCancel: flag('canCancel'),
      canDispute: dispute as bool?,
    );
  }
}

class BackendOrderTimelineEntry {
  const BackendOrderTimelineEntry({
    required this.status,
    required this.unknownStatus,
    required this.from,
    required this.by,
    required this.unknownBy,
    required this.note,
    required this.at,
  });

  final BackendOrderStatus? status;
  final String? unknownStatus;
  final String? from;
  final BackendOrderActor? by;
  final String? unknownBy;
  final String? note;
  final DateTime at;

  factory BackendOrderTimelineEntry.fromJson(Map<String, dynamic> json) {
    final status = _statusPair(json['status']);
    final by = _actorPair(json['by'], required: true);
    return BackendOrderTimelineEntry(
      status: status.$1,
      unknownStatus: status.$2,
      from: _optionalText(json['from']),
      by: by.$1,
      unknownBy: by.$2,
      note: _optionalText(json['note']),
      at: _dateTime(json['at'], 'at'),
    );
  }
}

class BackendOrderParty {
  const BackendOrderParty({
    required this.id,
    this.name,
    this.username,
    this.avatarUrl,
    required this.verified,
  });

  final String id;
  final String? name;
  final String? username;
  final String? avatarUrl;
  final bool verified;

  factory BackendOrderParty.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty || json['verified'] is! bool) {
      throw const FormatException('Invalid order party.');
    }
    return BackendOrderParty(
      id: id,
      name: _optionalText(json['name']),
      username: _optionalText(json['username']),
      avatarUrl: _optionalText(json['avatarUrl']),
      verified: json['verified'] as bool,
    );
  }
}

class BackendOrderDisputeRef {
  const BackendOrderDisputeRef({required this.id, required this.status});

  final String id;
  final String status;

  factory BackendOrderDisputeRef.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final status = json['status'];
    if (id is! String || id.isEmpty || status is! String || status.isEmpty) {
      throw const FormatException('Invalid order dispute reference.');
    }
    return BackendOrderDisputeRef(id: id, status: status);
  }
}

enum BackendOrderStatus {
  pendingPayment,
  placed,
  shipped,
  awaitingConfirmation,
  completed,
  disputed,
  cancelled,
  refunded;

  static const _wire = {
    'pending_payment': pendingPayment,
    'placed': placed,
    'shipped': shipped,
    'awaiting_confirmation': awaitingConfirmation,
    'completed': completed,
    'disputed': disputed,
    'cancelled': cancelled,
    'refunded': refunded,
  };

  String get wire => switch (this) {
    pendingPayment => 'pending_payment',
    placed => 'placed',
    shipped => 'shipped',
    awaitingConfirmation => 'awaiting_confirmation',
    completed => 'completed',
    disputed => 'disputed',
    cancelled => 'cancelled',
    refunded => 'refunded',
  };

  static BackendOrderStatus? known(String value) => _wire[value];
}

enum BackendOrderRole {
  buyer,
  seller;

  static BackendOrderRole parse(Object? value) => switch (value) {
    'buyer' => buyer,
    'seller' => seller,
    _ => throw const FormatException('Invalid order role.'),
  };

  String get wire => name;
}

enum BackendOrderActor {
  buyer,
  seller,
  admin,
  system;

  static BackendOrderActor? known(String value) => switch (value) {
    'buyer' => buyer,
    'seller' => seller,
    'admin' => admin,
    'system' => system,
    _ => null,
  };

  String get wire => name;
}

/// Values accepted by place-order today. List/detail may also return `online`.
enum BackendOrderPaymentMethod {
  cashOnDelivery,
  online;

  static BackendOrderPaymentMethod? known(String value) => switch (value) {
    'cash_on_delivery' => cashOnDelivery,
    'online' => online,
    _ => null,
  };

  String get wire => switch (this) {
    cashOnDelivery => 'cash_on_delivery',
    online => 'online',
  };
}

enum BackendOrderListTab {
  all,
  active,
  completed,
  cancelled;

  String get wire => name;
}

(BackendOrderStatus?, String?) _statusPair(Object? value) {
  if (value is! String || value.isEmpty) {
    throw const FormatException('Invalid order status.');
  }
  final known = BackendOrderStatus.known(value);
  return (known, known == null ? value : null);
}

(BackendOrderPaymentMethod?, String?) _paymentPair(Object? value) {
  if (value is! String || value.isEmpty) {
    throw const FormatException('Invalid payment method.');
  }
  final known = BackendOrderPaymentMethod.known(value);
  return (known, known == null ? value : null);
}

(BackendOrderActor?, String?) _actorPair(
  Object? value, {
  bool required = false,
}) {
  if (value == null) {
    if (required) throw const FormatException('Invalid order actor.');
    return (null, null);
  }
  if (value is! String || value.isEmpty) {
    throw const FormatException('Invalid order actor.');
  }
  final known = BackendOrderActor.known(value);
  return (known, known == null ? value : null);
}

BackendOrderParty? _optionalParty(Object? value) {
  if (value == null) return null;
  if (value is! Map) throw const FormatException('Invalid order party.');
  return BackendOrderParty.fromJson(Map<String, dynamic>.from(value));
}

BackendOrderDisputeRef? _optionalDisputeRef(Object? value) {
  if (value == null) return null;
  if (value is! Map) throw const FormatException('Invalid order dispute.');
  return BackendOrderDisputeRef.fromJson(Map<String, dynamic>.from(value));
}

DateTime _dateTime(Object? value, String field) {
  if (value is! String) throw FormatException('Invalid order $field.');
  final parsed = DateTime.tryParse(value);
  if (parsed == null) throw FormatException('Invalid order $field.');
  return parsed;
}

DateTime? _optionalDateTime(Object? value, String field) {
  if (value == null) return null;
  return _dateTime(value, field);
}

int _nonNegativeInt(Object? value, String field) {
  if (value is! int || value < 0) {
    throw FormatException('Invalid order $field.');
  }
  return value;
}

int _positiveInt(Object? value, String field) {
  if (value is! int || value < 1) {
    throw FormatException('Invalid order $field.');
  }
  return value;
}

String? _optionalText(Object? value) {
  if (value == null) return null;
  if (value is! String) throw const FormatException('Invalid order text.');
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
