abstract final class OrderInformationStrings {
  static const title = 'اطلاعات سفارش';
  static const amountPayable = 'مبلغ قابل پرداخت';
  static const personalInformation = 'اطلاعات شخصی';
  static const name = 'نام';
  static const surname = 'نام خانوادگی';
  static const mobile = 'شماره موبایل';
  static const city = 'شهر';
  static const province = 'استان';
  static const address = 'آدرس';
  static const postalCode = 'کد پستی';
  static const chooseAddress = 'انتخاب آدرس روی نقشه';

  static const nameHint = 'نام خود را وارد کنید';
  static const surnameHint = 'نام خانوادگی خود را وارد کنید';
  static const mobileHint = 'مثلاً ۰۹۱۲۱۲۳۴۵۶۷';
  static const cityHint = 'مثلاً تهران';
  static const provinceHint = 'مثلاً تهران';
  static const addressHint = 'خیابان، کوچه، ساختمان، واحد';
  static const postalCodeHint = 'کد پستی ۱۰ رقمی';
  static const invalidMobile = 'شماره موبایل معتبر وارد کنید.';
  static const invalidPostalCode = 'کد پستی معتبر وارد کنید.';
  static const cartChanged =
      'سبد خرید شما تغییر کرد. به اطلاعات سفارش برگردید و مبلغ کل را بررسی کنید.';
  static const emptyCheckout = 'موردی برای پرداخت انتخاب نشده است.';
  static const shippingMethod = 'روش ارسال';
  static const selectShipping = 'انتخاب روش ارسال';
  static const checkoutBlockedPartial =
      'فعلاً امکان پرداخت تک‌تک اقلام نیست. همه اقلام یک فروشنده یا کل سبد را انتخاب کنید.';
  static const checkoutBlockedShipping =
      'قبل از ثبت سفارش محصول، روش ارسال را انتخاب کنید.';
  static const checkoutBlockedCod =
      'برای ثبت این سفارش، پرداخت در محل را انتخاب کنید.';
  static const checkoutBlockedPayment =
      'پرداخت در محل در تنظیمات برنامه فعال نیست.';
  static const checkoutBlockedSettings =
      'بارگذاری تنظیمات پرداخت ممکن نشد. دوباره تلاش کنید.';
  static const checkoutBlockedUnresolved =
      'ثبت سفارش قبلی هنوز مشخص نشده است. قبل از تلاش دوباره، تاریخچه سفارش‌ها را بررسی کنید.';
  static const checkoutBlockedProblems =
      'قبل از پرداخت، اقلام ناموجود را از سبد حذف کنید.';
  static const checkoutPriceChanged =
      'قیمت‌های سبد تغییر کرد. قبل از تأیید، مبلغ جدید را بررسی کنید.';
  static const orderPlaced = 'سفارش ثبت شد.';
  static String requiredField(String label) => '${label} را وارد کنید.';
}
