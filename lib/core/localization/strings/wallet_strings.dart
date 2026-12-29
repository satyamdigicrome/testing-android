import 'package:hywork/core/localization/strings/dashboard_strings.dart';

abstract final class WalletStrings {
  static const balanceLabel = "موجودی کیف پول";
  static const more = "بیشتر";
  static const received = "دریافتی";
  static const paid = "پرداختی";
  static const pending = "در انتظار";
  static const all = "همه";
  static const seeAll = "مشاهده همه";
  static const updating = "در حال به‌روزرسانی…";
  static const updateFailed = "به‌روز نشد؛ تلاش دوباره";
  static const showAmounts = "نمایش مبالغ";
  static const hideAmounts = "پنهان کردن مبالغ";
  static const amountHidden = "مبلغ پنهان است";
  static const incomeReport = "گزارش درآمد";
  static const howItWorks = "موجودی چطور حساب می‌شود؟";
  static const howItWorksBody =
      "موجودی کیف پول، درآمد خالص شما از سفارش‌های تکمیل‌شده است؛ یعنی مبلغ فروش منهای کارمزد هایورک.\n\nمبلغ سفارش‌های در جریان پس از تکمیل سفارش به موجودی اضافه می‌شود.\n\nدریافتی و پرداختی، درآمد خالص فروش‌ها و مبلغ خریدهای شما در بازه‌ای است که انتخاب کرده‌اید.";
  static const noTransactions = "هنوز تراکنشی ندارید";
  static const noTransactionsHint =
      "فروش‌ها و خریدهای شما اینجا نمایش داده می‌شود.";
  static const nothingInFilter = "تراکنشی در این بخش نیست.";
  static const transactionsFailed = "بارگذاری تراکنش‌ها ممکن نشد.";
  static const transactionDetails = "جزئیات تراکنش";
  static const type = "نوع";
  static const sale = "فروش";
  static const purchase = "خرید";
  static const buyer = "خریدار";
  static const seller = "فروشنده";
  static const status = "وضعیت";
  static const orderNumber = "شماره سفارش";
  static const date = "تاریخ";
  static const commission = "کارمزد هایورک";
  static const viewOrder = "مشاهده سفارش";
  static const copyOrderNumber = "کپی شماره سفارش";
  static const orderNumberCopied = "شماره سفارش کپی شد.";
  static const review = "بررسی درخواست";
  static const balanceAfter = "موجودی پس از برداشت";
  static const balanceAfterTopUp = "موجودی پس از افزایش";
  static const understood = "متوجه شدم";
  static const notEnough = "این مبلغ بیشتر از موجودی شماست.";
  static const emptyBalance = "موجودی شما برای برداشت کافی نیست.";
  static const balanceUnknown =
      "موجودی هنوز بارگذاری نشده است. دوباره تلاش کنید.";

  /// The server has neither withdrawals nor online payments yet.
  static const withdrawNotLive =
      "برداشت از داخل برنامه هنوز فعال نشده است و فعلاً پولی جابه‌جا نمی‌شود. تسویه با شما بیرون از برنامه انجام می‌شود.";
  static const topUpNotLive =
      "افزایش موجودی از داخل برنامه هنوز فعال نشده است و فعلاً مبلغی از حساب بانکی شما کم نمی‌شود.";

  static String updated(String time) => "به‌روز شد $time";
  static String inProgress(int rial) =>
      "${DashboardStrings.money(rial)} در جریان سفارش‌ها";
  static String from(String name) => "از $name";
  static String to(String name) => "به $name";
  static String orderStatus(String wire) => switch (wire) {
    'pending_payment' => "در انتظار پرداخت",
    'refunded' => "بازپرداخت‌شده",
    _ => DashboardStrings.orderStatus[wire] ?? wire,
  };

  static const wallet = "کیف پول";
  static const withdraw = "برداشت";
  static const balance = "موجودی";
  static const topUp = "افزایش موجودی";
  static const topUpTitle = topUp;
  static const chargeAmount = "مبلغ افزایش موجودی";
  static const paymentMethod = "روش پرداخت";
  static const transfer = "انتقال";
  static const request = "درخواست";
  static const transactions = "تراکنش‌ها";
  static const today = "امروز";
  static const yesterday = "دیروز";
  static const withdrawalAmount = "مبلغ برداشت";
  static const pendingAmount = "مبلغ در انتظار برداشت";
  static const accountNumber = "شماره حساب";
  static const accountHint = '1234-5678-9012-3456';
  static const password = "رمز یک‌بارمصرف";
  static const otp = "رمز پویا";

  static const passwordHint = "رمز یک‌بارمصرف را وارد کنید";
  static const verificationCode = "کد تأیید";
  static const verificationCodeHint = "کد ارسال‌شده را وارد کنید";
  static const securityHelp = "برای امنیت شما، این برداشت باید تأیید شود.";
  static const withdrawAmountHint =
      "مبلغی که می‌خواهید برداشت کنید را وارد کنید.";
  static const enterValidAmount = "مبلغی معتبر و بیشتر از صفر وارد کنید.";
  static const done = "تأیید";
  static const illustration = "تصویر برداشت";

  static String bankName(String bank) => switch (bank) {
    'melli' => 'بانک ملی',
    'mellat' => 'بانک ملت',
    'saman' => 'بانک سامان',
    _ => bank,
  };
}
