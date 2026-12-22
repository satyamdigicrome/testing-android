import 'package:hywork/core/localization/app_string/app_string.dart';

abstract final class LocationStrings {
  static const title = "موقعیت‌ها";
  static const label = "عنوان";
  static const labelHint = "مثلاً خانه، محل کار";
  static const addressHint = "روی نقشه بزنید تا آدرس پر شود";
  static const add = "افزودن موقعیت";
  static const labelNeeded = "ابتدا یک عنوان بنویسید.";
  static const addressNeeded = "روی نقشه بزنید یا آدرس را بنویسید.";
  static const saveFailed = "ذخیره موقعیت ممکن نشد. دوباره تلاش کنید.";
  static String saved(String label) => "«$label» در موقعیت‌ها ذخیره شد.";
  static const mapUnavailable = "برای مشاهده نقشه به اینترنت متصل شوید.";
  static const initialLabels = ['خانه', 'محل کار', 'موقعیت ۳', 'موقعیت ۴'];
  static const permissionQuestion =
      "به ${AppStrings.appName} اجازه دسترسی به موقعیت این دستگاه داده شود؟";
  static const permissionHint = "اجازه را در پنجره دستگاه تأیید کنید.";
  static const allowOnce = "فقط این بار";
  static const allowWhileUsing = "هنگام استفاده از برنامه";
  static const allowAlways = "همیشه";
  static const doNotAllow = "اجازه نده";
  static const permissionUnavailable =
      "درخواست دسترسی به موقعیت ممکن نشد. دوباره تلاش کنید.";
}
