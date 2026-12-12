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
  static const typingFa = 'در حال نوشتن…';
  static const unsupportedAttachment =
      'فقط عکس‌های JPG، PNG یا WebP تا ۵ مگابایت قابل ارسال هستند.';

  static String typingLabel({required bool english}) =>
      english ? typing : typingFa;
  static const clearUnavailable = 'پاک کردن گفتگو هنوز در دسترس نیست.';

  static const deleteChatFailed = 'حذف گفتگو ممکن نشد. دوباره تلاش کنید.';
  static const deleteChatsTitle = 'حذف گفتگوها';
  static String deleteChats(int count) =>
      '${AppStrings.persianDigits(count)} گفتگو از فهرست شما حذف شود؟';
  static String selectedCount(int count) =>
      '${AppStrings.persianDigits(count)} مورد انتخاب شد';

  static const deleteMyMessageHelp = 'پیام شما از گفتگو حذف می‌شود.';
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
