import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/review_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/reviews/data/api_reviews_repository.dart';
import 'package:hywork/features/reviews/presentation/widgets/reviews_list.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class ReviewsScreen extends StatelessWidget {
  const ReviewsScreen.post({super.key, required String postId})
    : _postId = postId,
      _userId = null,
      title = ReviewStrings.reviews;

  const ReviewsScreen.seller({super.key, required String userId})
    : _userId = userId,
      _postId = null,
      title = ReviewStrings.reviews;

  final String? _postId;
  final String? _userId;
  final String title;

  static Future<void> open(BuildContext context, ReviewsScreen screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final api = ApiReviewsRepository.from(context.read<ApiOrdersRepository>());
    final postId = _postId;
    final userId = _userId;
    return Scaffold(
      appBar: reviewsAppBar(context, title),
      body: ReviewsList(
        api: api,
        showPost: postId == null,
        load:
            ({
              required sort,
              required page,
              required rating,
              required withPhotos,
            }) => postId != null
            ? api.forPost(
                postId,
                sort: sort,
                page: page,
                rating: rating,
                withPhotos: withPhotos,
              )
            : api.forUser(
                userId!,
                sort: sort,
                page: page,
                rating: rating,
                withPhotos: withPhotos,
              ),
      ),
    );
  }
}

class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    final api = ApiReviewsRepository.from(context.read<ApiOrdersRepository>());
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: reviewsAppBar(
          context,
          ReviewStrings.myReviews,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(kTextTabBarHeight),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: TabBar(
                tabs: [
                  Tab(text: ReviewStrings.received),
                  Tab(text: ReviewStrings.given),
                ],
              ),
            ),
          ),
        ),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: TabBarView(
            children: [
              ReviewsList(
                api: api,
                showPost: true,
                load:
                    ({
                      required sort,
                      required page,
                      required rating,
                      required withPhotos,
                    }) => api.forUser(
                      userId,
                      sort: sort,
                      page: page,
                      rating: rating,
                      withPhotos: withPhotos,
                    ),
              ),
              ReviewsList(
                api: api,
                showPost: true,
                showSummary: false,
                showFilters: false,
                load: ({
                  required sort,
                  required page,
                  required rating,
                  required withPhotos,
                }) => api.mine(sort: sort, page: page),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

PreferredSizeWidget reviewsAppBar(
  BuildContext context,
  String title, {
  PreferredSizeWidget? bottom,
}) => AppBar(
  automaticallyImplyLeading: false,
  centerTitle: false,
  title: Align(
    alignment: Alignment.centerRight,
    child: Text(
      title,
      style: AppTextStyles.pageTitle,
      textAlign: TextAlign.right,
      textDirection: TextDirection.ltr,
    ),
  ),
  actions: [
    IconButton(
      tooltip: AppStrings.back,
      icon: const AppIcon(AppIcons.backRight, size: AppIcons.backSize),
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  ],
  bottom: bottom,
);
