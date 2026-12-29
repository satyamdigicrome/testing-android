import '../app_string/app_string.dart';

abstract final class TeamStrings {
  static const teamName = 'نام تیم';
  static const teamNameHint = 'مثلاً تیم طراحی';
  static const description = 'توضیحات';
  static const teamDescriptionHint = 'این تیم روی چه کاری کار می‌کند؟';
  static const requestTitle = 'عنوان';
  static const requestTitleHint = 'مثلاً به عکاس محصول نیاز دارم';
  static const requestDescriptionHint = 'کار و افراد مورد نیاز را توضیح دهید';
  static const projectLocation = 'محل پروژه';
  static const projectLocationHint = 'محل پروژه را انتخاب کنید';
  static const projectTimeFrame = 'بازه زمانی پروژه';
  static const projectTimeFrameHint = 'تاریخ شروع و پایان را انتخاب کنید';
  static const filesAndPictures = 'فایل‌ها و تصاویر';
  static const uploadHint = 'بارگذاری فایل و تصویر';
  static const teamMembers = 'اعضای تیم';
  static const startDate = 'تاریخ شروع';
  static const startDateHint = 'تاریخ شروع را انتخاب کنید';

  static String requestProviders(int count) =>
      'درخواست از فروشندگان انتخاب‌شده (${AppStrings.persianDigits(count)})';
  static String peopleCount(int count) =>
      'افراد (${AppStrings.persianDigits(count)})';
  static String duration(Duration value) => value.inDays > 0
      ? '${AppStrings.persianDigits(value.inDays)} روز'
      : '${AppStrings.persianDigits(value.inHours)} ساعت';
  static String selectedFileSize(int? bytes) => bytes == null
      ? 'انتخاب‌شده'
      : 'انتخاب‌شده · ${AppStrings.persianDigits((bytes / 1024).toStringAsFixed(1))} کیلوبایت';

  static const selectMembers = 'اعضای تیم را انتخاب کنید';

  static const messagingUnavailable = 'هنوز در دسترس نیست';

  static const postUnavailable =
      'این پست قیمت یا موجودی ندارد و به تیم اضافه نمی‌شود.';
  static const checkout = 'پرداخت';

  static String done(int count) => '${AppStrings.done} ($count)';
  static String addMember(String name) => 'افزودن $name به تیم';
  static String removeMember(String name) => 'حذف $name از تیم';
}
