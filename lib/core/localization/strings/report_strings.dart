import 'package:hywork/features/reports/data/api_reports_repository.dart';

abstract final class ReportStrings {
  static const report = 'گزارش';
  static const reportUser = 'گزارش کاربر';
  static const reportPost = 'گزارش پست';
  static const chooseReason = 'دلیل را انتخاب کنید';
  static const noteOptional = 'توضیحات بیشتر (اختیاری)';
  static const noteHint = 'اطلاعات بیشتری اضافه کنید…';
  static const submit = 'ثبت گزارش';
  static const submitting = 'در حال ثبت…';
  static const success = 'گزارش ثبت شد.';
  static const failed = 'ثبت گزارش ممکن نشد. دوباره تلاش کنید.';
  static const signInRequired = 'برای گزارش دادن وارد شوید.';
  static const ownAccount = 'نمی‌توانید حساب خودتان را گزارش کنید.';
  static const ownPost = 'نمی‌توانید پست خودتان را گزارش کنید.';
  static const reasonRequired = 'قبل از ثبت، دلیل را انتخاب کنید.';

  static const reasons = <String, String>{
    ReportReason.spam: 'هرزنامه',
    ReportReason.abusive: 'توهین‌آمیز',
    ReportReason.inappropriateContent: 'محتوای نامناسب',
    ReportReason.fraud: 'کلاهبرداری',
    ReportReason.prohibitedItem: 'کالای ممنوع',
    ReportReason.other: 'سایر',
  };
}
