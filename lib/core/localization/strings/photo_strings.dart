import 'package:hywork/core/localization/app_string/app_string.dart';

abstract final class PhotoStrings {
  static const add = 'افزودن عکس';
  static const remove = 'حذف عکس';
  static const pickFailed = 'انتخاب عکس ممکن نشد. دوباره تلاش کنید.';
  static const missing = 'فایل عکس پیدا نشد.';
  static const tooLarge = 'حجم هر عکس باید حداکثر ۵ مگابایت باشد.';
  static const unsupported = 'فقط عکس‌های JPG، PNG یا WebP مجاز است.';

  static String limit(int max) =>
      'حداکثر ${AppStrings.persianDigits(max)} عکس می‌توانید اضافه کنید.';
}
