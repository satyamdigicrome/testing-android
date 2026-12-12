import 'package:hywork/core/localization/app_string/app_string.dart';

abstract final class ReviewStrings {
  static const reviews = 'Reviews';
  static const myReviews = 'My reviews';
  static const given = 'Given';
  static const received = 'Received';
  static const seeAll = 'See all reviews';
  static const noReviews = 'No reviews yet.';
  static const loadFailed = 'Could not load reviews.';
  static const rateOrder = 'Rate order';
  static const rateTitle = 'Rate your purchase';
  static const editReview = 'Edit review';
  static const reviewHint = 'Share your experience (optional)';
  static const submit = 'Submit';
  static const save = 'Save';
  static const pickRating = 'Choose a rating first.';
  static const saved = 'Thanks! Your review was saved.';
  static const saveFailed = 'Could not save your review. Try again.';
  static const reply = 'Reply';
  static const replyTitle = 'Reply to review';
  static const replyHint = 'Write your reply';
  static const replySaved = 'Reply saved.';
  static const sellerReply = 'Seller reply';
  static const verifiedPurchase = 'Verified purchase';
  static const edited = 'Edited';
  static const sortNewest = 'Newest';
  static const sortHighest = 'Highest rating';
  static const sortLowest = 'Lowest rating';
  static const reviewed = 'Reviewed';

  static String count(int value) =>
      '${AppStrings.persianDigits(value)} reviews';

  static String average(double value) =>
      AppStrings.persianDigits(value.toStringAsFixed(1));

  static String stars(int value) => '${AppStrings.persianDigits(value)} stars';
}
