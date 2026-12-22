import '../app_string/app_string.dart';

abstract final class ChatStrings {
  static const loadFailed = 'بارگذاری گفتگوها ممکن نشد. دوباره تلاش کنید.';
  static const messagesLoadFailed =
      'بارگذاری پیام‌ها ممکن نشد. دوباره تلاش کنید.';
  static const sendFailed = 'ارسال پیام ممکن نشد. دوباره تلاش کنید.';
  static const deleteFailed = 'حذف پیام ممکن نشد. دوباره تلاش کنید.';
  static const openFailed = 'باز کردن این گفتگو ممکن نشد. دوباره تلاش کنید.';
  static const markReadFailed =
      'علامت‌گذاری گفتگو به‌عنوان خوانده‌شده ممکن نشد.';
  static const markAllReadPartial =
      'برخی گفتگوها خوانده‌شده علامت نخوردند. برای بازخوانی صفحه را پایین بکشید.';
  static const signInRequired = 'برای مشاهده گفتگوها وارد شوید.';
  static const typing = 'در حال نوشتن…';
  static const unsupportedAttachment =
      'فقط عکس‌های JPG، PNG یا WebP تا ۵ مگابایت قابل ارسال هستند.';

  static const voiceUnsupported =
      'ارسال پیام صوتی هنوز پشتیبانی نمی‌شود.';
  static const messageTooLong =
      'پیام طولانی است. کمی کوتاه‌ترش کنید.';
  static const clearUnavailable = 'پاک کردن گفتگو هنوز در دسترس نیست.';

  static const deleteChatFailed = 'حذف گفتگو ممکن نشد. دوباره تلاش کنید.';
  static const deleteChatsTitle = 'حذف گفتگوها';
  static String deleteChats(int count) =>
      '${AppStrings.persianDigits(count)} گفتگو از فهرست شما حذف شود؟';
  static String selectedCount(int count) =>
      '${AppStrings.persianDigits(count)} مورد انتخاب شد';

  static const deleteMyMessageHelp = 'پیام شما از گفتگو حذف می‌شود.';
  static const deleteOthersMessageHelp =
      'پیام‌های طرف مقابل فقط برای شما حذف می‌شوند.';

  static const reply = 'پاسخ';
  static const copy = 'کپی';
  static const forward = 'بازارسال';
  static const download = 'دانلود';
  static const report = 'گزارش';
  static const reportMessage = 'گزارش پیام';
  static const retrySend = 'ارسال دوباره';
  static const cancelReply = 'لغو پاسخ';
  static const yourself = 'خودتان';
  static String replyingTo(String name) => 'پاسخ به $name';
  static String youRepliedTo(String name) => 'شما به $name پاسخ دادید';
  static const youRepliedToYourself = 'شما به خودتان پاسخ دادید';
  static String repliedToYou(String name) => '$name به شما پاسخ داد';
  static String repliedToThemselves(String name) => '$name به خودش پاسخ داد';
  static const quotedNotLoaded = 'این پیام در گفتگوی بارگذاری‌شده نیست';

  static const reactions = 'واکنش‌ها';
  static const tapToRemove = 'برای حذف بزنید';
  static const reactionFailed = 'ثبت واکنش ممکن نشد. دوباره تلاش کنید.';
  static const reactionRemoved = 'واکنش برداشته شد';
  static String reactedTo(String emoji, String quote) =>
      'واکنش $emoji به «$quote»';

  static const forwardTo = 'بازارسال به…';
  static const searchChats = 'جستجوی گفتگو';
  static const noChatFound = 'گفتگویی پیدا نشد.';
  static const send = 'ارسال';
  static const forwarded = 'ارسال شد';
  static const forwardFailed = 'بازارسال پیام ممکن نشد. دوباره تلاش کنید.';
  static const shareFailed = 'ارسال پست به همه گفتگوها ممکن نشد. دوباره تلاش کنید.';
  static const photoSaved = 'عکس در گالری ذخیره شد';
  static const photoSaveFailed = 'ذخیره عکس ممکن نشد. دوباره تلاش کنید.';

  static const sending = 'در حال ارسال…';
  static const sent = 'ارسال شد';
  static const seen = 'دیده شد';
  static const notSent = 'ارسال نشد. برای تلاش دوباره بزنید.';
  static const messageDeleted = 'پیام حذف شد';
  static const viewProfile = 'مشاهده پروفایل';
  static const scrollToNewest = 'رفتن به آخرین پیام';
  static const messageHint = 'پیام…';
  static String fromMe(String message) => '${AppStrings.you}: $message';
  static String newMessages(int count) =>
      '${AppStrings.persianDigits(count)} پیام جدید';

  static const today = 'امروز';
  static const yesterday = 'دیروز';
  static const weekdays = [
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
    'شنبه',
    'یکشنبه',
  ];
  static const now = 'اکنون';
  static String minutes(int count) => '${AppStrings.persianDigits(count)} دقیقه';
  static String hours(int count) => '${AppStrings.persianDigits(count)} ساعت';
  static String days(int count) => '${AppStrings.persianDigits(count)} روز';
  static String weeks(int count) => '${AppStrings.persianDigits(count)} هفته';
  static const cannotSendBlockedByHywork =
      'ارسال پیام به‌طور موقت توسط های‌ورک محدود شده است.';
  static const cannotSendYouBlocked =
      'شما این کاربر را مسدود کرده‌اید. برای ارسال پیام، او را از مسدودی خارج کنید.';
  static const cannotSendUserBlockedYou =
      'در حال حاضر نمی‌توانید به این کاربر پیام دهید.';
  static const cannotSendUserUnavailable =
      'این کاربر برای پیام‌رسانی در دسترس نیست.';
  static const cannotSendGeneric = 'نمی‌توانید در این گفتگو پیام ارسال کنید.';

  static String cannotSendReason(String? reason) {
    switch (reason) {
      case 'blocked_by_hywork':
        return cannotSendBlockedByHywork;
      case 'you_blocked_user':
        return cannotSendYouBlocked;
      case 'user_blocked_you':
        return cannotSendUserBlockedYou;
      case 'user_unavailable':
        return cannotSendUserUnavailable;
      default:
        return cannotSendGeneric;
    }
  }

  static String unreadConversationCount(int count) =>
      AppStrings.unreadMessageCount(count);
}
