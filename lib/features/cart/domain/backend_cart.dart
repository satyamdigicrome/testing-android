/// Hundredths of a toman for the existing cart formatter.
/// 10 rial = 1 toman, so 1 rial becomes 10 hundredths and nothing is dropped.
int tomanHundredthsFromRial(int rial) => rial * 10;

/// Server cart from `GET/DELETE /cart` and cart item mutations.
///
/// Amounts are whole rial. Totals are the server values: items with a
/// `problem` are already excluded. This model does not recompute them.
class BackendCart {
  const BackendCart({
    required this.sellers,
    required this.itemsCount,
    required this.itemsTotal,
    required this.problems,
    required this.lines,
  });

  final List<BackendCartSellerGroup> sellers;

  /// Total quantity of items without a problem.
  final int itemsCount;

  /// Payable total in rial, excluding problem items.
  final int itemsTotal;

  /// Count of cart rows that have a problem.
  final int problems;

  /// Cart rows, including problem items. Used for the badge.
  final int lines;

  bool get isEmpty => lines == 0;

  factory BackendCart.fromJson(Map<String, dynamic> json) {
    final sellers = json['sellers'];
    final itemsCount = _nonNegativeInt(json['itemsCount'], 'itemsCount');
    final itemsTotal = _nonNegativeInt(json['itemsTotal'], 'itemsTotal');
    final problems = _nonNegativeInt(json['problems'], 'problems');
    final lines = _nonNegativeInt(json['lines'], 'lines');
    if (sellers is! List) {
      throw const FormatException('Invalid cart sellers.');
    }
    return BackendCart(
      sellers: List.unmodifiable([
        for (final group in sellers)
          if (group is Map)
            BackendCartSellerGroup.fromJson(Map<String, dynamic>.from(group))
          else
            throw const FormatException('Invalid cart seller group.'),
      ]),
      itemsCount: itemsCount,
      itemsTotal: itemsTotal,
      problems: problems,
      lines: lines,
    );
  }
}

class BackendCartSellerGroup {
  const BackendCartSellerGroup({
    required this.seller,
    required this.itemsTotal,
    required this.hasProblems,
    required this.items,
  });

  final BackendCartSeller seller;

  /// Rial, excluding this group's problem items.
  final int itemsTotal;
  final bool hasProblems;
  final List<BackendCartItem> items;

  factory BackendCartSellerGroup.fromJson(Map<String, dynamic> json) {
    final seller = json['seller'];
    final items = json['items'];
    if (seller is! Map || items is! List || json['hasProblems'] is! bool) {
      throw const FormatException('Invalid cart seller group.');
    }
    return BackendCartSellerGroup(
      seller: BackendCartSeller.fromJson(Map<String, dynamic>.from(seller)),
      itemsTotal: _nonNegativeInt(json['itemsTotal'], 'itemsTotal'),
      hasProblems: json['hasProblems'] as bool,
      items: List.unmodifiable([
        for (final item in items)
          if (item is Map)
            BackendCartItem.fromJson(Map<String, dynamic>.from(item))
          else
            throw const FormatException('Invalid cart item.'),
      ]),
    );
  }
}

class BackendCartSeller {
  const BackendCartSeller({
    required this.id,
    this.name,
    this.username,
    this.avatarUrl,
    this.verified,
  });

  final String id;
  final String? name;
  final String? username;
  final String? avatarUrl;
  final bool? verified;

  factory BackendCartSeller.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Invalid cart seller.');
    }
    return BackendCartSeller(
      id: id,
      name: _optionalText(json['name']),
      username: _optionalText(json['username']),
      avatarUrl: _optionalText(json['avatarUrl']),
      verified: json['verified'] is bool ? json['verified'] as bool : null,
    );
  }
}

/// `product` or `service`. The cart uses the same item shape for both.
enum BackendCartListingType {
  product,
  service;

  static BackendCartListingType parse(Object? value) {
    return switch (value) {
      'product' => product,
      'service' => service,
      _ => throw const FormatException('Invalid cart listing type.'),
    };
  }
}

/// Documented problem values. Unknown strings are kept and are not treated
/// as a healthy line.
enum BackendCartProblem {
  unavailable,
  outOfStock,
  notEnoughStock;

  static const _wire = {
    'unavailable': unavailable,
    'out_of_stock': outOfStock,
    'not_enough_stock': notEnoughStock,
  };

  static BackendCartProblem? known(String value) => _wire[value];

  String get wire => switch (this) {
    unavailable => 'unavailable',
    outOfStock => 'out_of_stock',
    notEnoughStock => 'not_enough_stock',
  };
}

class BackendCartItem {
  const BackendCartItem({
    required this.id,
    required this.postId,
    required this.quantity,
    required this.title,
    required this.listingType,
    required this.image,
    required this.unit,
    required this.price,
    required this.finalPrice,
    required this.lineTotal,
    required this.stock,
    required this.problem,
    required this.unknownProblem,
    required this.priceChanged,
    required this.priceWhenAdded,
    required this.addedAt,
  });

  /// Cart row id. Quantity and delete use this, not [postId].
  final String id;
  final String postId;
  final int quantity;
  final String title;
  final BackendCartListingType listingType;
  final String? image;

  /// Seller-defined unit text. Null when the listing has none.
  final String? unit;

  /// Current list price in rial.
  final int price;

  /// Current payable unit price in rial.
  final int finalPrice;

  /// Server line total in rial.
  final int lineTotal;

  /// Product stock when the server sends it. Null means not provided
  /// (typical for services). Never treat null as zero.
  final int? stock;

  /// Known problem, if any. Problem lines are excluded from server totals.
  final BackendCartProblem? problem;

  /// Non-null when the server sent a problem value this client does not know.
  /// The line stays in the cart and is not treated as valid.
  final String? unknownProblem;

  final bool priceChanged;

  /// Unit price in rial at the time the line was added.
  final int priceWhenAdded;
  final DateTime addedAt;

  bool get isService => listingType == BackendCartListingType.service;
  bool get isProduct => listingType == BackendCartListingType.product;
  bool get hasProblem => problem != null || unknownProblem != null;

  factory BackendCartItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final postId = json['postId'];
    final title = json['title'];
    final added = json['addedAt'];
    final addedAt = added is String ? DateTime.tryParse(added) : null;
    if (id is! String ||
        id.isEmpty ||
        postId is! String ||
        postId.isEmpty ||
        title is! String ||
        json['priceChanged'] is! bool ||
        addedAt == null) {
      throw const FormatException('Invalid cart item.');
    }
    final quantity = _positiveInt(json['quantity'], 'quantity');
    BackendCartProblem? problem;
    String? unknownProblem;
    final rawProblem = json['problem'];
    if (rawProblem != null) {
      if (rawProblem is! String || rawProblem.isEmpty) {
        throw const FormatException('Invalid cart item problem.');
      }
      problem = BackendCartProblem.known(rawProblem);
      if (problem == null) unknownProblem = rawProblem;
    }
    return BackendCartItem(
      id: id,
      postId: postId,
      quantity: quantity,
      title: title,
      listingType: BackendCartListingType.parse(json['postType']),
      image: _optionalText(json['image']),
      unit: _optionalText(json['unit']),
      price: _nonNegativeInt(json['price'], 'price'),
      finalPrice: _nonNegativeInt(json['finalPrice'], 'finalPrice'),
      lineTotal: _nonNegativeInt(json['lineTotal'], 'lineTotal'),
      stock: _optionalNonNegativeInt(json['stock'], 'stock'),
      problem: problem,
      unknownProblem: unknownProblem,
      priceChanged: json['priceChanged'] as bool,
      priceWhenAdded: _nonNegativeInt(json['priceWhenAdded'], 'priceWhenAdded'),
      addedAt: addedAt,
    );
  }
}

int _nonNegativeInt(Object? value, String field) {
  if (value is! int || value < 0) {
    throw FormatException('Invalid cart $field.');
  }
  return value;
}

int _positiveInt(Object? value, String field) {
  if (value is! int || value < 1) {
    throw FormatException('Invalid cart $field.');
  }
  return value;
}

int? _optionalNonNegativeInt(Object? value, String field) {
  if (value == null) return null;
  return _nonNegativeInt(value, field);
}

String? _optionalText(Object? value) {
  if (value == null) return null;
  if (value is! String) throw const FormatException('Invalid cart text.');
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
