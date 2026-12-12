import 'package:hywork/core/localization/app_string/app_string.dart';

abstract final class LocationStrings {
  static const title = "موقعیت‌ها";
  static const label = "عنوان";
  static const labelHint = "مثلاً خانه، محل کار";
  static const address = "…خیابان، تهران";
  static const add = "افزودن موقعیت";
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
