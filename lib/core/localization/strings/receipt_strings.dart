abstract final class ReceiptStrings {
  static const demoPayment = 'Demo payment';
  static const demoNotice = 'Demo only. No money has been charged.';
  static const completeDemoPayment = 'Complete demo payment';
  static const paymentDone = 'Payment done';
  static const paymentSuccessful = 'Payment successful';
  static const paymentNotSaved =
      'Could not save this payment. Your Cart has been kept. Please try again.';
  static const backToCart = 'Back to Cart';
  static const backToMyTeam = 'Back to My Team';
  static const viewInvoice = 'View invoice';
  static const invoice = 'Invoice';
  static const invoiceDate = 'Invoice Date';
  static const orderId = 'Order ID';
  static const transactionId = 'Transaction ID';
  static const paymentMethod = 'Payment Method';
  static const paymentDate = 'Payment Date';
  static const paymentTime = 'Payment Time';
  static const currency = 'Currency';
  static const copied = 'Invoice number copied';
  static const problem = 'Problem';
  static const confirm = 'Confirm';
  static const confirmReceipt = 'Confirm receipt';
  static const confirmCompletion = 'Confirm completion';
  static const confirmCompletionHelp =
      'Confirm that you received the products or that the services were completed.';
  static const completed = 'Order marked completed on this device.';
  static const dispute = 'Dispute';
  static const viewDispute = 'مشاهده اختلاف';
  static const problemHeading = 'I have a problem.';
  static const describeProblem = 'Describe your problem.';
  static const descriptionRequired = 'Describe the problem before submitting.';
  static const disputeSaved = 'Dispute saved on this device.';
  static const disputeLocalNotice =
      'Disputes are saved locally. Support delivery is not connected yet.';
  static const disputeOpened = 'اختلاف ثبت شد. پشتیبانی آن را بررسی می‌کند.';
  static const disputeReasonLength =
      'مشکل را در ۱۰ تا ۲۰۰۰ نویسه توضیح دهید.';
  static const disputeOpen = 'باز';
  static const disputeWaiting = 'در انتظار اطلاعات';
  static const disputeResolved = 'حل‌شده';
  static String disputeOrder(String number) => 'سفارش $number';
  static const disputeReason = 'دلیل';
  static const disputeDecisionComplete = 'نتیجه: سفارش تکمیل شد';
  static const disputeDecisionCancel = 'نتیجه: سفارش لغو شد';
  static const disputeSupport = 'پشتیبانی های‌ورک';
  static const disputeYou = 'شما';
  static const disputeBuyer = 'خریدار';
  static const disputeSeller = 'فروشنده';
  static const disputeNoMessages = 'هنوز پیامی نیست.';
  static const disputeMessageHint = 'پیام بنویسید';
  static const disputeSend = 'ارسال';
  static const disputeSendFailed = 'ارسال پیام ممکن نشد. دوباره تلاش کنید.';
  static const disputeClosed = 'این اختلاف بسته شده است.';
  static const disputeReplyClosed = 'پاسخ‌دادن به این اختلاف بسته شده است.';
  static const disputeLoadFailed = 'بارگذاری اختلاف ممکن نشد.';
  static const saveFailed = 'Could not save your changes. Please try again.';
  static const file = 'File';
  static const image = 'Image';
  static const attach = 'Attach a file or image';
  static const removeAttachment = 'Remove attachment';
  static const attachFailed = 'Could not attach that file. Please try again.';
  static const unavailable = 'This saved order is unavailable.';
  static String moreItems(int count) => '+ $count more';
}
