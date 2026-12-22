import 'package:hywork/core/localization/app_string/app_string.dart';

abstract final class ReviewStrings {
  static const reviews = 'نظرات';
  static const myReviews = 'نظرات من';
  static const given = 'ثبت‌شده';
  static const received = 'دریافتی';
  static const seeAll = 'مشاهده همه نظرات';
  static const noReviews = 'هنوز نظری ثبت نشده است.';
  static const loadFailed = 'بارگذاری نظرات ممکن نشد.';
  static const rateOrder = 'امتیاز به سفارش';
  static const rateHint =
      'امتیاز بدهید و به دیگران کمک کنید از خدمات باکیفیت لذت ببرند!';
  static const commentHint = 'نظر بنویسید تا دیگران از تجربه شما بهره ببرند.';
  static const editReview = 'ویرایش نظر';
  static const reviewHint = 'تجربه خود را بنویسید (اختیاری)';
  static const submit = 'ثبت';
  static const save = 'ذخیره';
  static const pickRating = 'ابتدا امتیاز را انتخاب کنید.';
  static const saved = 'ممنون! نظر شما ثبت شد.';
  static const saveFailed = 'ثبت نظر ممکن نشد. دوباره تلاش کنید.';
  static const reply = 'پاسخ';
  static const replyTitle = 'پاسخ به نظر';
  static const replyHint = 'پاسخ خود را بنویسید';
  static const replySaved = 'پاسخ ثبت شد.';
  static const sellerReply = 'پاسخ فروشنده';
  static const verifiedPurchase = 'خرید تأییدشده';
  static const edited = 'ویرایش‌شده';
  static const sortNewest = 'جدیدترین';
  static const sortHighest = 'بیشترین امتیاز';
  static const sortLowest = 'کمترین امتیاز';
  static const reviewed = 'نظر ثبت شد';
  static const withPhotos = 'عکس‌دار';
  static const allStars = 'همه امتیازها';
  static const noMatches = 'نظری با این فیلتر پیدا نشد.';

  static String count(int value) => '${AppStrings.persianDigits(value)} نظر';

  static String average(double value) =>
      AppStrings.persianDigits(value.toStringAsFixed(1));

  static String stars(int value) => '${AppStrings.persianDigits(value)} ستاره';
}
