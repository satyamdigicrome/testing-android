import 'package:hywork/core/localization/app_string/app_string.dart';

abstract final class DashboardStrings {
  static const week = '7 days';
  static const month = '30 days';
  static const quarter = '90 days';
  static const year = '12 months';
  static const asSeller = 'As a seller';
  static const asBuyer = 'As a buyer';
  static const sales = 'Sales';
  static const earnings = 'Earnings';
  static const commission = 'Commission';
  static const inProgress = 'In progress';
  static const pendingPayout = 'Pending payout';
  static const customers = 'Customers';
  static const postViews = 'Post views';
  static const rating = 'Rating';
  static const purchases = 'Purchases';
  static const toConfirm = 'To confirm';
  static const toReview = 'To review';
  static const orders = 'Orders';
  static const chart = 'Sales and purchases';
  static const topPosts = 'Top posts';
  static const noData = 'No activity in this period.';
  static const loadFailed = 'Could not load your dashboard.';

  static const orderStatus = {
    'placed': 'Placed',
    'shipped': 'Shipped',
    'awaiting_confirmation': 'Awaiting confirmation',
    'completed': 'Completed',
    'disputed': 'Disputed',
    'cancelled': 'Cancelled',
    'active': 'Active',
  };

  static String money(int rial) {
    final toman = (rial / 10).round();
    final digits = toman.abs().toString();
    final grouped = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) grouped.write('٬');
      grouped.write(digits[i]);
    }
    final sign = toman < 0 ? '-' : '';
    return '$sign${AppStrings.persianDigits(grouped.toString())} ${AppStrings.tomanPersian}';
  }

  static String number(num value) => AppStrings.persianDigits(value);

  static String sold(int value) => '${AppStrings.persianDigits(value)} sold';

  static String views(int value) => '${AppStrings.persianDigits(value)} views';
}
