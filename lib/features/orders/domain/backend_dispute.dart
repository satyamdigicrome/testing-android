/// Dispute opened by `POST /orders/{id}/dispute`.
///
/// Message threads and `GET /disputes/{id}` belong to the Disputes module and
/// are not fetched here.
class BackendDisputeDetail {
  const BackendDisputeDetail({
    required this.id,
    required this.role,
    required this.status,
    required this.unknownStatus,
    required this.openedBy,
    required this.opener,
    required this.reason,
    required this.photos,
    required this.decision,
    required this.unknownDecision,
    required this.decisionNote,
    required this.refundAmount,
    required this.resolvedAt,
    required this.openedAt,
    required this.canReply,
    required this.order,
    required this.messages,
  });

  final String id;
  final BackendDisputeRole role;
  final BackendDisputeStatus? status;
  final String? unknownStatus;
  final BackendDisputeRole openedBy;
  final BackendDisputeParty opener;
  final String reason;
  final List<String> photos;
  final BackendDisputeDecision? decision;
  final String? unknownDecision;
  final String? decisionNote;

  /// Refund amount in rial when the server supplies one.
  final int? refundAmount;
  final DateTime? resolvedAt;
  final DateTime openedAt;
  final bool canReply;
  final BackendDisputeOrderSummary order;
  final List<BackendDisputeMessage> messages;

  factory BackendDisputeDetail.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final reason = json['reason'];
    final photos = json['photos'];
    final opener = json['opener'];
    final order = json['order'];
    final messages = json['messages'];
    final openedAt = _dateTime(json['openedAt'], 'openedAt');
    if (id is! String ||
        id.isEmpty ||
        reason is! String ||
        reason.isEmpty ||
        photos is! List ||
        opener is! Map ||
        order is! Map ||
        messages is! List ||
        json['canReply'] is! bool) {
      throw const FormatException('Invalid dispute detail.');
    }
    final status = _statusPair(json['status']);
    final decision = _decisionPair(json['decision']);
    final refund = json['refundAmount'];
    if (refund != null && (refund is! int || refund < 0)) {
      throw const FormatException('Invalid dispute refund amount.');
    }
    return BackendDisputeDetail(
      id: id,
      role: BackendDisputeRole.parse(json['role']),
      status: status.$1,
      unknownStatus: status.$2,
      openedBy: BackendDisputeRole.parse(json['openedBy']),
      opener: BackendDisputeParty.fromJson(Map<String, dynamic>.from(opener)),
      reason: reason,
      photos: List.unmodifiable([
        for (final photo in photos)
          if (photo is String && photo.trim().isNotEmpty)
            photo.trim()
          else
            throw const FormatException('Invalid dispute photo.'),
      ]),
      decision: decision.$1,
      unknownDecision: decision.$2,
      decisionNote: _optionalText(json['decisionNote']),
      refundAmount: refund as int?,
      resolvedAt: _optionalDateTime(json['resolvedAt'], 'resolvedAt'),
      openedAt: openedAt,
      canReply: json['canReply'] as bool,
      order: BackendDisputeOrderSummary.fromJson(
        Map<String, dynamic>.from(order),
      ),
      messages: List.unmodifiable([
        for (final message in messages)
          if (message is Map)
            BackendDisputeMessage.fromJson(Map<String, dynamic>.from(message))
          else
            throw const FormatException('Invalid dispute message.'),
      ]),
    );
  }
}

class BackendDisputeOrderSummary {
  const BackendDisputeOrderSummary({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.statusBeforeDispute,
    required this.postType,
    required this.title,
    required this.image,
    required this.itemsCount,
    required this.finalAmount,
    required this.buyer,
    required this.seller,
  });

  final String id;
  final String orderNumber;
  final String status;
  final String statusBeforeDispute;
  final String postType;
  final String? title;
  final String? image;
  final int itemsCount;

  /// Order total in rial.
  final int finalAmount;
  final BackendDisputeParty buyer;
  final BackendDisputeParty seller;

  factory BackendDisputeOrderSummary.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final orderNumber = json['orderNumber'];
    final status = json['status'];
    final before = json['statusBeforeDispute'];
    final postType = json['postType'];
    final buyer = json['buyer'];
    final seller = json['seller'];
    if (id is! String ||
        id.isEmpty ||
        orderNumber is! String ||
        orderNumber.isEmpty ||
        status is! String ||
        status.isEmpty ||
        before is! String ||
        before.isEmpty ||
        postType is! String ||
        postType.isEmpty ||
        buyer is! Map ||
        seller is! Map) {
      throw const FormatException('Invalid dispute order summary.');
    }
    return BackendDisputeOrderSummary(
      id: id,
      orderNumber: orderNumber,
      status: status,
      statusBeforeDispute: before,
      postType: postType,
      title: _optionalText(json['title']),
      image: _optionalText(json['image']),
      itemsCount: _nonNegativeInt(json['itemsCount'], 'itemsCount'),
      finalAmount: _nonNegativeInt(json['finalAmount'], 'finalAmount'),
      buyer: BackendDisputeParty.fromJson(Map<String, dynamic>.from(buyer)),
      seller: BackendDisputeParty.fromJson(Map<String, dynamic>.from(seller)),
    );
  }
}

class BackendDisputeMessage {
  const BackendDisputeMessage({
    required this.id,
    required this.sender,
    required this.unknownSender,
    required this.isMine,
    required this.user,
    required this.message,
    required this.photos,
    required this.createdAt,
  });

  final String id;
  final BackendDisputeSender? sender;
  final String? unknownSender;
  final bool isMine;
  final BackendDisputeParty? user;
  final String message;
  final List<String> photos;
  final DateTime createdAt;

  factory BackendDisputeMessage.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final message = json['message'];
    final photos = json['photos'];
    if (id is! String ||
        id.isEmpty ||
        message is! String ||
        photos is! List ||
        json['isMine'] is! bool) {
      throw const FormatException('Invalid dispute message.');
    }
    final sender = _senderPair(json['sender']);
    final user = json['user'];
    return BackendDisputeMessage(
      id: id,
      sender: sender.$1,
      unknownSender: sender.$2,
      isMine: json['isMine'] as bool,
      user: user == null
          ? null
          : user is Map
          ? BackendDisputeParty.fromJson(Map<String, dynamic>.from(user))
          : throw const FormatException('Invalid dispute message user.'),
      message: message,
      photos: List.unmodifiable([
        for (final photo in photos)
          if (photo is String && photo.trim().isNotEmpty)
            photo.trim()
          else
            throw const FormatException('Invalid dispute message photo.'),
      ]),
      createdAt: _dateTime(json['createdAt'], 'createdAt'),
    );
  }
}

class BackendDisputeParty {
  const BackendDisputeParty({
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

  factory BackendDisputeParty.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty || json['verified'] is! bool) {
      throw const FormatException('Invalid dispute party.');
    }
    return BackendDisputeParty(
      id: id,
      name: _optionalText(json['name']),
      username: _optionalText(json['username']),
      avatarUrl: _optionalText(json['avatarUrl']),
      verified: json['verified'] as bool,
    );
  }
}

enum BackendDisputeRole {
  buyer,
  seller;

  static BackendDisputeRole parse(Object? value) => switch (value) {
    'buyer' => buyer,
    'seller' => seller,
    _ => throw const FormatException('Invalid dispute role.'),
  };
}

enum BackendDisputeStatus {
  open,
  waitingForInfo,
  resolved;

  static BackendDisputeStatus? known(String value) => switch (value) {
    'open' => open,
    'waiting_for_info' => waitingForInfo,
    'resolved' => resolved,
    _ => null,
  };
}

enum BackendDisputeDecision {
  complete,
  cancel;

  static BackendDisputeDecision? known(String value) => switch (value) {
    'complete' => complete,
    'cancel' => cancel,
    _ => null,
  };
}

enum BackendDisputeSender {
  buyer,
  seller,
  admin;

  static BackendDisputeSender? known(String value) => switch (value) {
    'buyer' => buyer,
    'seller' => seller,
    'admin' => admin,
    _ => null,
  };
}

(BackendDisputeStatus?, String?) _statusPair(Object? value) {
  if (value is! String || value.isEmpty) {
    throw const FormatException('Invalid dispute status.');
  }
  final known = BackendDisputeStatus.known(value);
  return (known, known == null ? value : null);
}

(BackendDisputeDecision?, String?) _decisionPair(Object? value) {
  if (value == null) return (null, null);
  if (value is! String || value.isEmpty) {
    throw const FormatException('Invalid dispute decision.');
  }
  final known = BackendDisputeDecision.known(value);
  return (known, known == null ? value : null);
}

(BackendDisputeSender?, String?) _senderPair(Object? value) {
  if (value is! String || value.isEmpty) {
    throw const FormatException('Invalid dispute sender.');
  }
  final known = BackendDisputeSender.known(value);
  return (known, known == null ? value : null);
}

DateTime _dateTime(Object? value, String field) {
  if (value is! String) throw FormatException('Invalid dispute $field.');
  final parsed = DateTime.tryParse(value);
  if (parsed == null) throw FormatException('Invalid dispute $field.');
  return parsed;
}

DateTime? _optionalDateTime(Object? value, String field) {
  if (value == null) return null;
  return _dateTime(value, field);
}

int _nonNegativeInt(Object? value, String field) {
  if (value is! int || value < 0) {
    throw FormatException('Invalid dispute $field.');
  }
  return value;
}

String? _optionalText(Object? value) {
  if (value == null) return null;
  if (value is! String) throw const FormatException('Invalid dispute text.');
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
