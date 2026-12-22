import 'package:hywork/core/localization/app_string/app_string.dart';

abstract final class CreatePostStrings {
  static const cancel = "انصراف";
  static const done = "تأیید";
  static const add = "افزودن";
  static const close = "بستن";
  static const next = "بعدی";
  static const retry = "تلاش دوباره";
  static const tryAgain = "تلاش دوباره";
  static const createPost = "ایجاد پست";
  static const typePost = "نوع پست";
  static const backToGallery = "بازگشت به گالری";
  static const publish = "انتشار";
  static const publishing = "در حال انتشار…";
  static const postType = "نوع پست";
  static const category = 'دسته‌بندی';
  static const selectCategory = 'یک دسته‌بندی انتخاب کنید';
  static const categoryRequired =
      'قبل از انتشار، یک دسته‌بندی از پیش تعریف‌شده انتخاب کنید.';
  static const choosePredefinedCategory = 'انتخاب دسته‌بندی';
  static const noProfileCategory = 'بدون دسته‌بندی پروفایل';
  static const profileCategoriesLoading =
      'دسته‌بندی‌های پروفایل هنوز در حال بارگذاری است. دوباره تلاش کنید.';
  static const profileCategoryUnavailable =
      'دسته‌بندی انتخاب‌شده در دسترس نیست. از بخش مدیریت دسته‌بندی‌ها یک دسته‌بندی دیگر انتخاب کنید.';
  static const categoriesEmpty = 'دسته‌بندی‌ای موجود نیست. دوباره تلاش کنید.';
  static const categoriesLoadFailed =
      'بارگذاری دسته‌بندی‌ها ممکن نشد. دوباره تلاش کنید.';
  static const categoriesTimeout =
      'زمان بارگذاری دسته‌بندی‌ها به پایان رسید. دوباره تلاش کنید.';
  static const categoriesConnectionFailed =
      'اتصال برای بارگذاری دسته‌بندی‌ها برقرار نشد. دوباره تلاش کنید.';
  static const categoriesInvalid =
      'پاسخ دسته‌بندی‌ها خوانده نشد. دوباره تلاش کنید.';
  static const product = "محصول";
  static const services = "خدمات";
  static const productServiceTitle = "عنوان محصول یا خدمت";
  static const productServiceLabel = "محصول/خدمت";
  static const titleLabel = "عنوان";
  static const enterPostTitle = "عنوان پست را وارد کنید";
  static const postCaption = "توضیحات";
  static const undo = "بازگردانی";
  static const redo = "انجام دوباره";
  static const writeCaption = "توضیحات بنویسید…";
  static const altText = "متن جایگزین";
  static const altTextHelp =
      "هر پیوست را توضیح دهید تا کاربران صفحه‌خوان محتوای آن را متوجه شوند.";
  static const noAttachments = "پیوستی انتخاب نشده است.";
  static const describeAttachment = "این پیوست را توضیح دهید…";
  static const price = "قیمت";
  static const enterPrice = "قیمت";
  static const discount = "تخفیف";
  static const zeroPercent = "0%";
  static const inventoryStatus = "وضعیت موجودی";
  static const inventoryHelp = "وضعیت فعلی موجودی این کالا را انتخاب کنید.";
  static const warehouseStock = "موجودی انبار";
  static const enterStock = "موجودی انبار";
  static const stockAvailable = "موجود";
  static const stockUnavailable = "ناموجود";
  static const preOrder = "پیش‌سفارش";
  static const preparationTime = "زمان آماده‌سازی";
  static const unit = "واحد";
  static const scheduledPosts = "پست‌های زمان‌بندی‌شده";
  static const time = "زمان";
  static const calendar = "تقویم";
  static const timeFrom = "از";
  static const timeTo = "تا";
  static const removeSchedule = "حذف زمان‌بندی";
  static const scheduleHelp =
      "زمان‌ها بر اساس ساعت دستگاه است. اگر زمان پایان زودتر باشد، روز بعد پایان می‌یابد.";
  static const differentTimesRequired = "زمان شروع و پایان باید متفاوت باشند.";
  static const futureTimeRequired = "تاریخ و زمان شروعی در آینده انتخاب کنید.";
  static const schedulePassed =
      "زمان انتخاب‌شده گذشته است. زمانی در آینده انتخاب کنید.";
  static const location = "موقعیت";
  static const address = "آدرس";
  static const enterFullAddress = "آدرس کامل را وارد کنید";
  static const addAddress = "افزودن آدرس";
  static const enterAddressManually = "واردکردن دستی آدرس";
  static const city = "شهر";
  static const province = "استان";
  static const postalCode = "کد پستی";
  static const addressFieldRequired = "این فیلد الزامی است.";
  static const buildingNumber = "عدد";
  static const searchCities = "جستجوی شهر";

  static const titleHint = "مثلاً کیف چرمی دست‌دوز";
  static const postTypeHint = "محصول یا خدمت";
  static const altTextHint = "تصاویر خود را توضیح دهید";
  static const inventoryStatusHint = "وضعیت موجودی را انتخاب کنید";
  static const preparationTimeHint = "زمان آماده‌سازی را انتخاب کنید";
  static const unitPickerHint = "واحد را انتخاب کنید";
  static const scheduleHint = "تاریخ و زمان را انتخاب کنید";
  static const locationHint = "موقعیت را انتخاب کنید";
  static const featuresHint = "ویژگی‌هایی مثل رنگ یا اندازه اضافه کنید";
  static const tagsHint = "برچسب و کلیدواژه اضافه کنید";
  static const priceHint = "مثلاً ۲۵۰۰۰۰";
  static const discountHint = "مثلاً ۱۰";
  static const warehouseStockHint = "مثلاً ۵۰";
  static const altTextTitle = "توضیح تصویر";
  static const featureHint = "مثلاً رنگ";
  static const featureValueHint = "مثلاً مشکی";
  static const cityHint = "شهر را انتخاب کنید";
  static const provinceHint = "استان را انتخاب کنید";
  static const streetAddressHint = "خیابان، کوچه، نشانی";
  static const buildingNumberHint = "مثلاً ۱۲";
  static const unitHint = "مثلاً ۳";
  static const postalCodeHint = "کد پستی ۱۰ رقمی";
  static const searchProvinces = "جستجوی استان";
  static const noLocationsFound = "موقعیتی پیدا نشد.";
  static const addressRequired = "آدرس کامل را وارد کنید.";
  static const findingAddress = "در حال یافتن آدرس این موقعیت…";
  static const addressLookupFailed =
      "آدرسی برای این نقطه پیدا نشد. آدرس را دستی وارد کنید یا موقعیت دیگری انتخاب کنید.";
  static const addressPinRequired =
      "آدرس شما وارد شد. روی نقشه بزنید تا موقعیت آن مشخص شود، سپس تأیید را بزنید.";
  static const chooseMapLocation =
      "روی نقشه بزنید تا آدرس خودکار پر شود. می‌توانید آدرس را تایپ یا ویرایش کنید. نقشه در ابتدا روی تهران است.";
  static const zoomIn = "بزرگ‌نمایی";
  static const zoomOut = "کوچک‌نمایی";
  static const mapUnavailable =
      "نقشه در دسترس نیست. اتصال اینترنت را بررسی کنید.";
  static const mapAttribution = "© OpenStreetMap contributors";
  static const feature = "ویژگی";
  static const featureValue = "مقدار";
  static const addFeature = "افزودن ویژگی";
  static const saveFeature = "ذخیره ویژگی";
  static const featureAndValueRequired = "نام و مقدار ویژگی را وارد کنید.";
  static const featureExists =
      "این ویژگی از قبل وجود دارد. برای ویرایش روی آن بزنید.";
  static const firstFeatureHelp = "اولین ویژگی را از بالا اضافه کنید.";
  static const featuresHeading = "ویژگی‌ها";
  static const tagsKeywords = "برچسب و کلیدواژه";
  static const keywords = "کلیدواژه‌ها";
  static const separateTags = "برچسب‌ها را با ویرگول جدا کنید";
  static const addTags = "افزودن برچسب";
  static const galleryAccessRequired = "به گالری عکس‌ها دسترسی بدهید.";
  static const limitedGalleryAccess =
      "فقط عکس‌ها و ویدیوهای مجاز نمایش داده می‌شوند.";
  static const selectMoreMedia = "انتخاب رسانه بیشتر";
  static const fullGalleryAccess = "دسترسی کامل در تنظیمات";
  static const refreshGallery = "بازخوانی گالری";
  static const filesPickerHelp =
      "برای انتخاب فایل از دستگاه، روی افزودن فایل بزنید.";
  static const openSettings = "باز کردن تنظیمات";
  static const galleryLoadFailed = "بارگذاری گالری ممکن نشد.";
  static const yourGalleryLoadFailed = "بارگذاری گالری شما ممکن نشد.";
  static const filesSelectionFailed = "انتخاب فایل ممکن نشد.";
  static const noVideos = "ویدیویی پیدا نشد.";
  static const noPhotos = "عکسی پیدا نشد.";
  static const addFiles = "افزودن فایل";
  static const photo = "عکس";
  static const video = "ویدیو";
  static const file = "فایل";
  static const genericFile = "فایل";
  static const selectItemRequired = "حداقل یک مورد انتخاب کنید.";
  static const selectAttachmentRequired = "حداقل یک پیوست انتخاب کنید.";
  static const selectPostTypeRequired = "نوع پست را انتخاب کنید.";
  static const titleRequired = "عنوان را وارد کنید.";
  static const captionRequired = "توضیحات را وارد کنید.";
  static const publishFailed = "انتشار ممکن نشد. دوباره تلاش کنید.";
  static const invalidPrice = "قیمت معتبر وارد کنید.";
  static const invalidDiscount = "تخفیف باید بین ۰ تا ۱۰۰ باشد.";
  static const invalidStock =
      "موجودی باید عددی صحیح و بزرگ‌تر یا مساوی صفر باشد.";
  static const publishDetailsRequired =
      "قبل از انتشار، رسانه، نوع پست، عنوان و توضیحات را اضافه کنید.";
  static const mediaUnavailable =
      "یکی از عکس‌ها یا ویدیوهای انتخاب‌شده در دسترس نیست. دوباره انتخاب کنید.";
  static const storagePluginUnavailable =
      "حافظه یا گالری آماده نیست. برنامه را دوباره باز کنید. پیش‌نویس شما حفظ شده است.";
  static const mediaExportFailed =
      "دریافت رسانه انتخاب‌شده ممکن نشد. آن را در گالری باز کنید تا دانلود شود و دوباره تلاش کنید. پیش‌نویس شما حفظ شده است.";
  static const savePostFailed =
      "ذخیره پست ممکن نشد. پیش‌نویس شما حفظ شده است. دوباره تلاش کنید.";

  static String descriptionCount(int count) => '$count توضیح';
  static String featureCount(int count) => '$count ویژگی';
  static String removeFeature(String name) => 'حذف $name';
  static String mapPin(double latitude, double longitude) =>
      'مختصات: ${latitude.toStringAsFixed(5)}، ${longitude.toStringAsFixed(5)}';
  static String fileTypeLabel(String extension) =>
      switch (extension.toUpperCase()) {
        'PDF' || 'DOC' || 'DOCX' || 'TXT' || 'RTF' || 'ODT' => 'سند',
        'JPG' ||
        'JPEG' ||
        'PNG' ||
        'GIF' ||
        'HEIC' ||
        'HEIF' ||
        'WEBP' ||
        'BMP' ||
        'SVG' => 'عکس',
        'MP4' || 'MKV' || 'MOV' || 'AVI' || 'WEBM' || 'M4V' => 'ویدیو',
        'M4A' || 'AAC' || 'MP3' || 'WAV' || 'OGG' || 'FLAC' => 'صوت',
        'ZIP' || 'RAR' || '7Z' || 'TAR' || 'GZ' => 'فایل فشرده',
        'XLS' || 'XLSX' || 'CSV' || 'ODS' => 'صفحه‌گسترده',
        'PPT' || 'PPTX' || 'ODP' => 'اسلاید',
        _ => 'فایل',
      };

  static String optionLabel(Enum value) => switch (value.name) {
    'none' => 'بدون آماده‌سازی',
    'sameDay' => 'همان روز',
    'oneDay' => '۱ روز',
    'twoDays' => '۲ روز',
    'threeDays' => '۳ روز',
    'fiveDays' => '۵ روز',
    'sevenDays' => '۷ روز',
    'tenDays' => '۱۰ روز',
    'fourteenDays' => '۱۴ روز',
    'thirtyDays' => '۳۰ روز',
    'inStock' => stockAvailable,
    'outOfStock' => stockUnavailable,
    'preOrder' => preOrder,
    'piece' => 'عدد',
    'item' => 'قلم',
    'hour' => 'ساعت',
    'day' => 'روز',
    'session' => 'جلسه',
    'project' => 'پروژه',
    'meter' => 'متر',
    'centimeter' => 'سانتی‌متر',
    'kilogram' => 'کیلوگرم',
    'set' => 'دست',
    _ => value.name,
  };

  static String errorMessage(String message) => switch (message) {
    AppStrings.galleryLoadFailed => galleryLoadFailed,
    AppStrings.yourGalleryLoadFailed => yourGalleryLoadFailed,
    AppStrings.filesSelectionFailed => filesSelectionFailed,
    AppStrings.invalidPrice => invalidPrice,
    AppStrings.invalidDiscount => invalidDiscount,
    AppStrings.invalidStock => invalidStock,
    AppStrings.publishDetailsRequired => publishDetailsRequired,
    AppStrings.mediaUnavailable => mediaUnavailable,
    AppStrings.storagePluginUnavailable => storagePluginUnavailable,
    AppStrings.mediaExportFailed => mediaExportFailed,
    AppStrings.savePostFailed => savePostFailed,
    AppStrings.publishFailed => publishFailed,
    AppStrings.schedulePassed => schedulePassed,
    _ => message,
  };
}
