class ReviewAuthor {
  const ReviewAuthor({
    required this.id,
    this.name,
    this.username,
    this.avatarUrl,
    this.verified = false,
  });

  final String id;
  final String? name;
  final String? username;
  final String? avatarUrl;
  final bool verified;

  String get displayName => name ?? username ?? '';

  factory ReviewAuthor.fromJson(Map<String, dynamic> json) => ReviewAuthor(
    id: json['id'] as String? ?? '',
    name: _text(json['name']),
    username: _text(json['username']),
    avatarUrl: _text(json['avatarUrl']),
    verified: json['verified'] == true,
  );
}

class ReviewPost {
  const ReviewPost({required this.id, required this.title, this.thumbnailUrl});

  final String id;
  final String title;
  final String? thumbnailUrl;

  factory ReviewPost.fromJson(Map<String, dynamic> json) => ReviewPost(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    thumbnailUrl: _text(json['thumbnailUrl']),
  );
}

class SellerReply {
  const SellerReply({required this.text, required this.repliedAt});

  final String text;
  final DateTime? repliedAt;

  factory SellerReply.fromJson(Map<String, dynamic> json) => SellerReply(
    text: json['text'] as String? ?? '',
    repliedAt: DateTime.tryParse(json['repliedAt'] as String? ?? ''),
  );
}

class Review {
  const Review({
    required this.id,
    required this.rating,
    required this.text,
    required this.photos,
    required this.author,
    required this.post,
    required this.sellerReply,
    required this.isMine,
    required this.canReply,
    required this.verifiedPurchase,
    required this.createdAt,
    required this.editedAt,
  });

  final String id;
  final int rating;
  final String? text;
  final List<String> photos;
  final ReviewAuthor author;
  final ReviewPost? post;
  final SellerReply? sellerReply;
  final bool isMine;
  final bool canReply;
  final bool verifiedPurchase;
  final DateTime createdAt;
  final DateTime? editedAt;

  factory Review.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final rating = json['rating'];
    if (id is! String || id.isEmpty || rating is! int) {
      throw const FormatException('Invalid review.');
    }
    final author = json['author'];
    final post = json['post'];
    final reply = json['sellerReply'];
    final photos = json['photos'];
    return Review(
      id: id,
      rating: rating.clamp(1, 5),
      text: _text(json['text']),
      photos: [
        if (photos is List)
          for (final photo in photos)
            if (photo is String && photo.trim().isNotEmpty) photo.trim(),
      ],
      author: author is Map
          ? ReviewAuthor.fromJson(Map<String, dynamic>.from(author))
          : const ReviewAuthor(id: ''),
      post: post is Map
          ? ReviewPost.fromJson(Map<String, dynamic>.from(post))
          : null,
      sellerReply: reply is Map
          ? SellerReply.fromJson(Map<String, dynamic>.from(reply))
          : null,
      isMine: json['isMine'] == true,
      canReply: json['canReply'] == true,
      verifiedPurchase: json['verifiedPurchase'] == true,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      editedAt: DateTime.tryParse(json['editedAt'] as String? ?? ''),
    );
  }
}

class ReviewSummary {
  const ReviewSummary({
    required this.average,
    required this.count,
    required this.distribution,
  });

  final double average;
  final int count;
  final Map<int, int> distribution;

  factory ReviewSummary.fromJson(Map<String, dynamic> json) {
    final raw = json['distribution'];
    return ReviewSummary(
      average: (json['average'] as num?)?.toDouble() ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
      distribution: {
        for (var star = 1; star <= 5; star++)
          star: raw is Map ? (raw['$star'] as num?)?.toInt() ?? 0 : 0,
      },
    );
  }
}

class ReviewsPage {
  const ReviewsPage({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    this.summary,
  });

  final List<Review> items;
  final int total;
  final int page;
  final int limit;
  final ReviewSummary? summary;

  bool get hasMore => page * limit < total;

  factory ReviewsPage.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    final summary = json['summary'];
    return ReviewsPage(
      items: [
        if (items is List)
          for (final item in items)
            if (item is Map) Review.fromJson(Map<String, dynamic>.from(item)),
      ],
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      summary: summary is Map
          ? ReviewSummary.fromJson(Map<String, dynamic>.from(summary))
          : null,
    );
  }
}

enum ReviewSort {
  newest,
  highest,
  lowest;

  String get wire => name;
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
