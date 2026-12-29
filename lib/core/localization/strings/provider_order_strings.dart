abstract final class ProviderOrderStrings {
  static const accept = 'پذیرفتن';
  static const reject = 'رد کردن';
  static const accepted = 'سفارش پذیرفته شد.';
  static const messageBuyer = 'پیام به خریدار';
  static const messageProvider = 'پیام به فروشنده';
  static const unavailable = 'این سفارش برای پروفایل شما در دسترس نیست.';
  static const cancellation = 'لغو سفارش';
  static const cancellationHeading = 'چرا این سفارش را لغو می‌کنید؟';
  static const cancellationHint = 'دلیل لغو را توضیح دهید.';
  static const reasonRequired = 'دلیل لغو را وارد کنید.';
  static const reasonLength = 'دلیل لغو را در ۳ تا ۵۰۰ نویسه بنویسید.';
  static const cancelOrder = 'ثبت لغو';
  static const cancelled = 'سفارش لغو شد. دلیل روی دستگاه ذخیره شد.';
  static const cancellationReason = 'لغو توسط فروشنده';
  static const localNotice =
      'روی این دستگاه ذخیره شد. بازپرداخت یا اعلان خودکاری ارسال نمی‌شود.';
  static const startPreparing = 'شروع آماده‌سازی';
  static const markShipped = 'ثبت ارسال';
  static const markDelivered = 'ثبت تحویل';
  static const markWorkDone = 'ثبت انجام کار';
  static const schedule = 'ثبت زمان‌بندی';
  static const startService = 'شروع خدمت';
  static const updated = 'وضعیت سفارش به‌روز شد.';
  static const shippedNotice = 'سفارش ارسال‌شده ثبت شد.';
  static const cancelledRemote = 'سفارش لغو شد.';
  static const awaitingProvider = 'در انتظار پذیرش سفارش توسط فروشنده.';
  static const awaitingFulfillment =
      'پس از ارسال محصول یا شروع خدمت توسط فروشنده، تأیید تکمیل فعال می‌شود.';
  static const awaitingDelivery =
      'پس از دریافت محصول یا خدمت، تکمیل سفارش را تأیید کنید.';
  static const buyerDispute = 'خریدار مشکلی در این سفارش گزارش کرده است.';
  static const acceptedNotice = 'سفارش شما پذیرفته شد.';
  static const placedNotice = 'سفارش شما ثبت شد. پرداخت موفق بود.';
  static const completedNotice = 'سفارش شما تکمیل شد.';
  static const buyerCompletedNotice = 'خریدار تکمیل سفارش را تأیید کرد.';
  static const manageSale = 'مدیریت فروش';
  static const buyerInvoice = 'مشاهده فاکتور خریدار';
  static const viewFullOrderDetails = 'مشاهده جزئیات کامل سفارش';
  static const awaitingBuyerConfirm =
      'در انتظار تأیید خریدار. خریدار باید تکمیل را تأیید کند.';
  static const canceledNotice = 'فروشنده سفارش شما را لغو کرد.';
  static String statusNotice(String status) => 'وضعیت سفارش: $status';
}
