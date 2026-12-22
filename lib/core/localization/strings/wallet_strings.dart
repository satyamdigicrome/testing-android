abstract final class WalletStrings {
  static const wallet = "کیف پول";
  static const withdraw = "برداشت";
  static const balance = "موجودی";
  static const topUp = "افزایش موجودی";
  static const topUpTitle = topUp;
  static const chargeAmount = "مبلغ افزایش موجودی";
  static const paymentMethod = "روش پرداخت";
  static const transfer = "انتقال";
  static const request = "درخواست";
  static const payment = "پرداخت";
  static const transactions = "تراکنش‌ها";
  static const today = "امروز";
  static const yesterday = "دیروز";
  static const withdrawalAmount = "مبلغ برداشت";
  static const pendingAmount = "مبلغ در انتظار برداشت";
  static const accountNumber = "شماره حساب";
  static const accountHint = '1234-5678-9012-3456';
  static const password = "رمز یک‌بارمصرف";
  static const otp = "رمز پویا";

  static const amountHint = "مثلاً ۵۰۰۰۰۰";
  static const passwordHint = "رمز یک‌بارمصرف را وارد کنید";
  static const verificationCode = "کد تأیید";
  static const verificationCodeHint = "کد ارسال‌شده را وارد کنید";
  static const securityHelp = "برای امنیت شما، این برداشت باید تأیید شود.";
  static const withdrawAmountHint =
      "مبلغی که می‌خواهید برداشت کنید را وارد کنید.";
  static const reviewCarefully = "لطفاً با دقت بررسی کنید";
  static const withdrawalReview =
      "پس از درخواست برداشت، مبلغ از موجودی شما رزرو می‌شود. پس از شروع پردازش ممکن است امکان لغو نباشد.";
  static const withdrawalComplete = "برداشت با موفقیت انجام شد.";
  static const previewOnly = "فقط پیش‌نمایش آزمایشی";
  static const enterValidAmount = "مبلغی معتبر و بیشتر از صفر وارد کنید.";
  static const done = "تأیید";
  static const illustration = "تصویر برداشت";

  static String bankName(String bank) => switch (bank) {
    'melli' => 'بانک ملی',
    'mellat' => 'بانک ملت',
    'saman' => 'بانک سامان',
    _ => bank,
  };
  static String transactionTitle(String title) =>
      title == 'Home Cleaning' ? 'Home Cleaning' : title;
  static String transactionDate(String value) => value;

  static String ownerLabel(String owner) =>
      owner == 'Mojtaba.z' ? 'Mojtaba.z' : owner;
}
