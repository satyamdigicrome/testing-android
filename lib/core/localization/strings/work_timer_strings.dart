import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/shared/models/post/post_unit.dart';
import 'package:hywork/shared/widgets/calendar/app_calendar.dart';

abstract final class WorkTimerStrings {
  static const notStarted = 'شروع نشده';
  static const running = 'در حال کار';
  static const paused = 'توقف موقت';
  static const stopped = 'متوقف شده';
  static const finished = 'کار تمام شد';

  static const start = 'شروع زمان‌سنج';
  static const pause = 'توقف';
  static const resume = 'ادامه';
  static const tapToResume = 'برای ادامه بزنید';
  static const finish = 'پایان کار';
  static const finishAndInvoice = 'پایان کار و صدور فاکتور';
  static const issueInvoice = 'صدور فاکتور';
  static const keepWorking = 'ادامه کار';

  static const providerHint =
      'با شروع کار روی دایره بزنید. مشتری زمان و هزینه را همزمان در فاکتور خود می‌بیند.';
  static const customerHint =
      'با شروع کار، زمان و هزینه همین‌جا زنده نمایش داده می‌شود.';
  static const seenLive = 'مشتری زنده می‌بیند';
  static const live = 'به‌روزرسانی زنده';
  static const waitingToSend = 'در انتظار اینترنت برای نمایش به مشتری';
  static const notReachable = 'نمایش زنده برای این مشتری ممکن نیست';
  static const invoiceIssued = 'کار پایان یافت و فاکتور صادر شد.';

  static const costSoFar = 'هزینه تا این لحظه';
  static const fixedPrice = 'قیمت ثابت سفارش';
  static const rate = 'نرخ';
  static const prepaid = 'پیش‌پرداخت';
  static const extraTime = 'زمان اضافه';

  static const report = 'گزارش کار';
  static const workTime = 'مدت کار';
  static const startTime = 'شروع';
  static const endTime = 'پایان';
  static const breaks = 'توقف‌ها';
  static const workCost = 'هزینه کار';
  static const orderedCost = 'مبلغ زمان سفارش';
  static const finalAmount = 'مبلغ نهایی';

  static String extra(String time) => 'زمان اضافه ($time)';
  static String refund(String time) => 'بازگشت به مشتری ($time کمتر)';
  static String unused(String time) => 'زمان استفاده‌نشده ($time)';

  static const _notAutomatic =
      'انتقال خودکار این مبلغ هنوز فعال نیست؛ آن را مستقیم با هم تسویه کنید.';
  static String payCash(String amount) =>
      'مبلغ نهایی $amount تومان را نقدی به ارائه‌دهنده بپردازید.';
  static String collectCash(String amount) =>
      'مبلغ نهایی $amount تومان را نقدی از مشتری دریافت کنید.';
  static String payExtra(String amount) =>
      'بابت زمان اضافه باید $amount تومان دیگر بپردازید. $_notAutomatic';
  static String collectExtra(String amount) =>
      'مشتری باید بابت زمان اضافه $amount تومان دیگر بپردازد. $_notAutomatic';
  static String getBack(String amount) =>
      '$amount تومان از پیش‌پرداخت به شما برمی‌گردد. $_notAutomatic';
  static String giveBack(String amount) =>
      '$amount تومان از فاکتور شما کم می‌شود و باید به مشتری برگردد. $_notAutomatic';
  static String confirmBill(String time, String amount) =>
      'مدت کار $time و مبلغ نهایی $amount تومان است. انجام کار را تأیید می‌کنید؟';

  static String jobStarted(String order) => 'کار سفارش $order شروع شد';
  static String jobPaused(String order) => 'کار سفارش $order موقتاً متوقف شد';
  static String jobResumed(String order) => 'کار سفارش $order ادامه یافت';
  static String jobFinished(String order) => 'کار سفارش $order تمام شد';

  static String unit(PostUnit unit) => unit.label;
  static String perUnit(String amount, PostUnit unit) =>
      '$amount برای هر ${unit.label}';
  static String remainingOf(int count, PostUnit unit) =>
      'مانده از ${amountOf(count, unit)}';

  static String amountOf(int count, PostUnit unit) =>
      '${AppStrings.persianDigits(count)} ${unit.label}';

  /// As a stopwatch shows it: `01:05:00`.
  static String clock(Duration time) => [
    time.inHours,
    time.inMinutes % 60,
    time.inSeconds % 60,
  ].map((part) => part.toString().padLeft(2, '0')).join(':');

  /// In words: `۱ ساعت و ۵ دقیقه`.
  static String words(Duration time) {
    final parts = [
      if (time.inHours > 0) amountOf(time.inHours, PostUnit.hour),
      if (time.inMinutes % 60 > 0)
        amountOf(time.inMinutes % 60, PostUnit.minute),
      if (time.inSeconds % 60 > 0 || time.inSeconds == 0)
        amountOf(time.inSeconds % 60, PostUnit.second),
    ];
    return parts.join(' و ');
  }

  static String breakCount(int count, Duration time) =>
      '${AppStrings.persianDigits(count)} بار، ${words(time)}';

  /// A time of day with its seconds.
  static String timeOfDay(DateTime time) {
    final local = time.toLocal();
    return AppStrings.persianDigits(
      '${formatClockTime(TimeOfDay.fromDateTime(local))}:'
      '${local.second.toString().padLeft(2, '0')}',
    );
  }

  static String dayAndTime(DateTime time) =>
      '${AppStrings.persianDigits(formatSolarDate(time.toLocal()))}، ${timeOfDay(time)}';
}
