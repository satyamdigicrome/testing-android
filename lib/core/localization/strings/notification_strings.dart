import '../app_string/app_string.dart';

abstract final class NotificationStrings {
  static const title = "اعلان‌ها";
  static const search = "جستجوی اعلان‌ها";
  static const clearSearch = "پاک کردن جستجو";
  static const noResults = "اعلانی با جستجوی شما پیدا نشد.";
  static const empty = "هنوز اعلانی ندارید.";
  static const now = "اکنون";
  static String minutesAgo(int count) =>
      '${AppStrings.persianDigits(count)} دقیقه پیش';
  static String hoursAgo(int count) =>
      '${AppStrings.persianDigits(count)} ساعت پیش';
  static String daysAgo(int count) =>
      '${AppStrings.persianDigits(count)} روز پیش';
  static const loadFailed = "بارگذاری اعلان‌ها ممکن نشد. دوباره تلاش کنید.";
  static const markReadFailed =
      "علامت‌گذاری اعلان به‌عنوان خوانده‌شده ممکن نشد.";
  static const signInRequired = "برای مشاهده اعلان‌ها وارد شوید.";
  static const openFailed = "مقصد این اعلان در دسترس نیست.";
  static const openUnsupported = "این نوع اعلان هنوز قابل باز شدن نیست.";
  static const deleteTitle = "حذف اعلان";
  static const deleteMessagesTitle = "حذف اعلان‌ها";
  static const deleteMessage = "این اعلان حذف شود؟";
  static String deleteMessages(int count) =>
      '${AppStrings.persianDigits(count)} اعلان حذف شود؟';
  static String selectedCount(int count) =>
      '${AppStrings.persianDigits(count)} مورد انتخاب شد';
}
