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
  static const viewDispute = 'View dispute';
  static const problemHeading = 'I have a problem.';
  static const describeProblem = 'Describe your problem.';
  static const descriptionRequired = 'Describe the problem before submitting.';
  static const disputeSaved = 'Dispute saved on this device.';
  static const disputeLocalNotice =
      'Disputes are saved locally. Support delivery is not connected yet.';
  static const disputeOpened = 'Dispute sent. Support will review it.';
  static const disputeReasonLength =
      'Describe the problem in 10 to 2000 characters.';
  static const disputeOpen = 'Open';
  static const disputeWaiting = 'Waiting for info';
  static const disputeResolved = 'Resolved';
  static String disputeOrder(String number) => 'Order $number';
  static const disputeReason = 'Reason';
  static const disputeDecisionComplete = 'Decision: order completed';
  static const disputeDecisionCancel = 'Decision: order cancelled';
  static const disputeSupport = 'HyWork support';
  static const disputeYou = 'You';
  static const disputeBuyer = 'Buyer';
  static const disputeSeller = 'Seller';
  static const disputeNoMessages = 'No messages yet.';
  static const disputeMessageHint = 'Write a message';
  static const disputeSend = 'Send';
  static const disputeSendFailed = 'Could not send the message. Try again.';
  static const disputeClosed = 'This dispute is closed.';
  static const disputeReplyClosed = 'Replies are closed for this dispute.';
  static const disputeLoadFailed = 'Could not load the dispute.';
  static const saveFailed = 'Could not save your changes. Please try again.';
  static const file = 'File';
  static const image = 'Image';
  static const attach = 'Attach a file or image';
  static const removeAttachment = 'Remove attachment';
  static const attachFailed = 'Could not attach that file. Please try again.';
  static const unavailable = 'This saved order is unavailable.';
  static String moreItems(int count) => '+ $count more';
}
