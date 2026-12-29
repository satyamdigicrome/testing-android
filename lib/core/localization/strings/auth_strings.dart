abstract final class AuthStrings {
  static const brand = 'های‌ورک';
  static const logo = 'لوگوی های‌ورک';
  static const sessionRestoreFailed =
      'نتوانستیم نشست شما را تأیید کنیم. اتصال اینترنت را بررسی کنید و دوباره تلاش کنید.';
  static const retrySession = 'تلاش مجدد';
  static const loginTitle = 'ورود به های‌ورک';
  static const loginSubtitle =
      'شماره موبایل خود را وارد کنید تا کد تأیید برایتان ارسال شود.';
  static const emailTitle = 'ورود با ایمیل';
  static const emailSubtitle =
      'ایمیل خود را وارد کنید تا کد تأیید برایتان ارسال شود.';
  static const orContinueWith = 'یا ادامه با';
  static const google = 'گوگل';
  static const emailShort = 'ایمیل';
  static const loginWithGoogle = 'ورود با گوگل';
  static const loginWithEmail = 'ادامه با ایمیل';
  static const googleUnavailable =
      'ورود با گوگل هنوز فعال نشده است. لطفاً با شماره موبایل یا ایمیل وارد شوید.';
  static const googleFailed = 'ورود با گوگل ناموفق بود. دوباره تلاش کنید.';
  static const googleAccountConflict = 'این ایمیل به حساب گوگل دیگری متصل است.';
  static const accountSuspended = 'این حساب مسدود شده است.';
  static const email = 'آدرس ایمیل';
  static const emailRequired = 'آدرس ایمیل خود را وارد کنید.';
  static const invalidEmail = 'یک آدرس ایمیل معتبر وارد کنید.';
  static const newCodeSent = 'کد جدید ارسال شد.';
  static const mobile = 'شماره موبایل';

  static const mobileHint = 'مثلاً ۹۱۲۱۲۳۴۵۶۷';

  static const emailHint = 'example@email.com';
  static const phoneRequired = 'شماره موبایل خود را وارد کنید.';
  static const invalidPhone = 'یک شماره موبایل معتبر وارد کنید.';
  static const otpRequestFailed = 'درخواست کد ممکن نشد. دوباره تلاش کنید.';
  static const tooManyAttempts =
      'تلاش‌های زیادی انجام شده است. لطفاً بعداً دوباره تلاش کنید.';
  static const serverUnavailable =
      'سرور در دسترس نیست. لطفاً دوباره تلاش کنید.';
  static const connectionFailed = 'اتصال برقرار نشد. لطفاً دوباره تلاش کنید.';
  static const getCode = 'دریافت کد تأیید';
  static const enterOtp = 'کد تأیید را وارد کنید';
  static const continueLabel = 'ادامه';
  static const selectCountry = 'انتخاب کشور';
  static const searchCountry = 'جستجوی کشورها';
  static const noCountries = 'کشوری یافت نشد.';
  static const resendCode = 'ارسال مجدد کد';
  static const resendIn = 'ارسال مجدد کد تا ';
  static const noCode = 'کد را دریافت نکردید؟';
  static const codeExpired = 'کد منقضی شد. کد جدید بگیرید.';
  static const codeSentToPhone = 'کد ۶ رقمی به این شماره ارسال شد.';
  static const codeSentToEmail = 'کد ۶ رقمی به این ایمیل ارسال شد.';
  static const editPhone = 'ویرایش شماره';
  static const editEmail = 'ویرایش ایمیل';
  static String codeFor(String phone) => 'کد تأیید برای $phone';
}
