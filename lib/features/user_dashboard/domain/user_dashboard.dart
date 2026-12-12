enum DashboardPeriod {
  week('7d'),
  month('30d'),
  quarter('90d'),
  year('12m');

  const DashboardPeriod(this.wire);

  final String wire;
}

class DashboardTopPost {
  const DashboardTopPost({
    required this.postId,
    required this.title,
    required this.image,
    required this.sold,
    required this.salesAmount,
    required this.views,
  });

  final String postId;
  final String title;
  final String? image;
  final int sold;
  final int salesAmount;
  final int views;

  factory DashboardTopPost.fromJson(Map<String, dynamic> json) =>
      DashboardTopPost(
        postId: json['postId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        image: json['image'] as String?,
        sold: _int(json['sold']),
        salesAmount: _int(json['salesAmount']),
        views: _int(json['views']),
      );
}

class SellerDashboard {
  const SellerDashboard({
    required this.salesAmount,
    required this.commission,
    required this.earnings,
    required this.inProgressAmount,
    required this.pendingPayout,
    required this.orders,
    required this.customersCount,
    required this.postViews,
    required this.ratingAverage,
    required this.ratingCount,
    required this.topPosts,
  });

  final int salesAmount;
  final int commission;
  final int earnings;
  final int inProgressAmount;
  final int pendingPayout;
  final Map<String, int> orders;
  final int customersCount;
  final int postViews;
  final double ratingAverage;
  final int ratingCount;
  final List<DashboardTopPost> topPosts;

  factory SellerDashboard.fromJson(Map<String, dynamic> json) {
    final rating = _map(json['rating']);
    final top = json['topPosts'];
    return SellerDashboard(
      salesAmount: _int(json['salesAmount']),
      commission: _int(json['commission']),
      earnings: _int(json['earnings']),
      inProgressAmount: _int(json['inProgressAmount']),
      pendingPayout: _int(json['pendingPayout']),
      orders: _counts(json['orders']),
      customersCount: _int(json['customersCount']),
      postViews: _int(json['postViews']),
      ratingAverage: (rating['average'] as num?)?.toDouble() ?? 0,
      ratingCount: _int(rating['count']),
      topPosts: [
        if (top is List)
          for (final item in top)
            if (item is Map)
              DashboardTopPost.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }
}

class BuyerDashboard {
  const BuyerDashboard({
    required this.purchasesAmount,
    required this.orders,
    required this.toConfirm,
    required this.toReview,
  });

  final int purchasesAmount;
  final Map<String, int> orders;
  final int toConfirm;
  final int toReview;

  factory BuyerDashboard.fromJson(Map<String, dynamic> json) => BuyerDashboard(
    purchasesAmount: _int(json['purchasesAmount']),
    orders: _counts(json['orders']),
    toConfirm: _int(json['toConfirm']),
    toReview: _int(json['toReview']),
  );
}

class DashboardPoint {
  const DashboardPoint({
    required this.date,
    required this.sales,
    required this.purchases,
    required this.orders,
  });

  final DateTime date;
  final int sales;
  final int purchases;
  final int orders;

  factory DashboardPoint.fromJson(Map<String, dynamic> json) => DashboardPoint(
    date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    sales: _int(json['sales']),
    purchases: _int(json['purchases']),
    orders: _int(json['orders']),
  );
}

class UserDashboard {
  const UserDashboard({
    required this.seller,
    required this.buyer,
    required this.chart,
  });

  final SellerDashboard seller;
  final BuyerDashboard buyer;
  final List<DashboardPoint> chart;

  factory UserDashboard.fromJson(Map<String, dynamic> json) {
    final chart = json['chart'];
    return UserDashboard(
      seller: SellerDashboard.fromJson(_map(json['seller'])),
      buyer: BuyerDashboard.fromJson(_map(json['buyer'])),
      chart: [
        if (chart is List)
          for (final point in chart)
            if (point is Map)
              DashboardPoint.fromJson(Map<String, dynamic>.from(point)),
      ],
    );
  }
}

int _int(Object? value) => value is num ? value.toInt() : 0;

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

Map<String, int> _counts(Object? value) => {
  if (value is Map)
    for (final entry in value.entries)
      if (entry.key is String) entry.key as String: _int(entry.value),
};
