import 'package:hywork/core/localization/app_string/app_string.dart';

abstract final class DashboardStrings {
  static const week = '۷ روز';
  static const month = '۳۰ روز';
  static const quarter = '۹۰ روز';
  static const year = '۱۲ ماه';
  static const asSeller = 'به‌عنوان فروشنده';
  static const asBuyer = 'به‌عنوان خریدار';
  static const sales = 'فروش';
  static const earnings = 'درآمد';
  static const commission = 'کارمزد';
  static const inProgress = 'در جریان';
  static const pendingPayout = 'در انتظار تسویه';
  static const customers = 'مشتریان';
  static const postViews = 'بازدید پست‌ها';
  static const rating = 'امتیاز';
  static const purchases = 'خریدها';
  static const toConfirm = 'در انتظار تأیید';
  static const toReview = 'در انتظار نظر';
  static const orders = 'سفارش‌ها';
  static const chart = 'فروش و خرید';
  static const topPosts = 'پست‌های برتر';
  static const noData = 'در این بازه فعالیتی نبوده است.';
  static const loadFailed = 'بارگذاری آمار ممکن نشد.';

  static const orderStatus = {
    'placed': 'ثبت‌شده',
    'shipped': 'ارسال‌شده',
    'awaiting_confirmation': 'در انتظار تأیید',
    'completed': 'تکمیل‌شده',
    'disputed': 'در اختلاف',
    'cancelled': 'لغوشده',
    'active': 'فعال',
  };

  static String money(int rial) => '${toman(rial)} ${AppStrings.tomanPersian}';

  /// An amount of [rial] as toman, in groups of three, without the unit.
  static String toman(int rial) {
    final toman = (rial / 10).round();
    final digits = toman.abs().toString();
    final grouped = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) grouped.write('٬');
      grouped.write(digits[i]);
    }
    final sign = toman < 0 ? '-' : '';
    return '$sign${AppStrings.persianDigits(grouped.toString())}';
  }

  static String number(num value) => AppStrings.persianDigits(value);

  static String sold(int value) => '${AppStrings.persianDigits(value)} فروش';

  static String views(int value) => '${AppStrings.persianDigits(value)} بازدید';
}
