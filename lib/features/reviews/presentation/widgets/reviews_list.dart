import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/review_strings.dart';
import 'package:hywork/features/reviews/data/api_reviews_repository.dart';
import 'package:hywork/features/reviews/domain/review.dart';
import 'package:hywork/features/reviews/presentation/widgets/review_sheets.dart';
import 'package:hywork/features/reviews/presentation/widgets/review_summary_header.dart';
import 'package:hywork/features/reviews/presentation/widgets/review_tile.dart';

typedef ReviewsLoader = Future<ReviewsPage> Function({
  required ReviewSort sort,
  required int page,
  required int? rating,
  required bool withPhotos,
});

class ReviewsList extends StatefulWidget {
  const ReviewsList({
    super.key,
    required this.api,
    required this.load,
    this.showPost = false,
    this.showSummary = true,
    this.showFilters = true,
  });

  final ApiReviewsRepository api;
  final ReviewsLoader load;
  final bool showPost;
  final bool showSummary;
  final bool showFilters;

  @override
  State<ReviewsList> createState() => _ReviewsListState();
}

class _ReviewsListState extends State<ReviewsList> {
  final _items = <Review>[];
  ReviewSummary? _summary;
  ReviewSort _sort = ReviewSort.newest;
  int? _rating;
  bool _withPhotos = false;
  int _page = 0;
  bool _hasMore = true, _loading = false, _error = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    _generation++;
    setState(() {
      _loading = false;
      _items.clear();
      _page = 0;
      _hasMore = true;
      _error = false;
    });
    await _more();
  }

  Future<void> _more() async {
    if (_loading || !_hasMore) return;
    final generation = _generation;
    setState(() => _loading = true);
    try {
      final page = await widget.load(
        sort: _sort,
        page: _page + 1,
        rating: _rating,
        withPhotos: _withPhotos,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _items.addAll(page.items);
        _summary = page.summary ?? _summary;
        _page = page.page;
        _hasMore = page.hasMore && page.items.isNotEmpty;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = _items.isEmpty;
        _hasMore = false;
      });
    }
  }

  void _replace(Review updated) {
    final index = _items.indexWhere((item) => item.id == updated.id);
    if (index >= 0) setState(() => _items[index] = updated);
  }

  Future<void> _reply(Review review) async {
    final updated = await showReviewReplySheet(
      context,
      api: widget.api,
      review: review,
    );
    if (updated != null) _replace(updated);
  }

  Future<void> _edit(Review review) async {
    final updated = await showReviewEditorSheet(
      context,
      api: widget.api,
      subject: review.post?.title ?? ReviewStrings.editReview,
      subjectImage: review.post?.thumbnailUrl,
      initialRating: review.rating,
      initialText: review.text,
      initialPhotos: review.photos,
      editing: true,
      onSubmit: (rating, text, photos) => widget.api.update(
        review.id,
        rating: rating,
        text: text,
        photos: photos,
      ),
    );
    if (updated != null) _replace(updated);
  }

  @override
  Widget build(BuildContext context) {
    if (_error) {
      return Center(
        child: TextButton(
          onPressed: _reload,
          child: const Text(
            '${ReviewStrings.loadFailed} ${AppStrings.retry}',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }
    final summary = _summary;
    return RefreshIndicator(
      onRefresh: _reload,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 400) _more();
          return false;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (widget.showSummary && summary != null && summary.count > 0)
              ReviewSummaryHeader(summary: summary),
            _SortBar(
              value: _sort,
              onChanged: (sort) {
                if (sort == _sort) return;
                _sort = sort;
                _reload();
              },
            ),
            if (widget.showFilters)
              _FilterBar(
                rating: _rating,
                withPhotos: _withPhotos,
                onRating: (rating) {
                  if (rating == _rating) return;
                  _rating = rating;
                  _reload();
                },
                onWithPhotos: (value) {
                  _withPhotos = value;
                  _reload();
                },
              ),
            if (_items.isEmpty && !_loading)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Text(
                  _rating != null || _withPhotos
                      ? ReviewStrings.noMatches
                      : ReviewStrings.noReviews,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
              ),
            for (final review in _items) ...[
              ReviewTile(
                review: review,
                showPost: widget.showPost,
                onReply: review.canReply ? () => _reply(review) : null,
                onEdit: review.isMine ? () => _edit(review) : null,
              ),
              const Divider(height: 1),
            ],
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}

class _SortBar extends StatelessWidget {
  const _SortBar({required this.value, required this.onChanged});

  final ReviewSort value;
  final ValueChanged<ReviewSort> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = {
      ReviewSort.newest: ReviewStrings.sortNewest,
      ReviewSort.highest: ReviewStrings.sortHighest,
      ReviewSort.lowest: ReviewStrings.sortLowest,
    };
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            for (final sort in ReviewSort.values)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(labels[sort]!),
                  selected: value == sort,
                  onSelected: (_) => onChanged(sort),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.rating,
    required this.withPhotos,
    required this.onRating,
    required this.onWithPhotos,
  });

  final int? rating;
  final bool withPhotos;
  final ValueChanged<int?> onRating;
  final ValueChanged<bool> onWithPhotos;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Row(
        children: [
          _chip(
            ReviewStrings.withPhotos,
            selected: withPhotos,
            onSelected: onWithPhotos,
          ),
          _chip(
            ReviewStrings.allStars,
            selected: rating == null,
            onSelected: (_) => onRating(null),
          ),
          for (var star = 5; star >= 1; star--)
            _chip(
              ReviewStrings.stars(star),
              selected: rating == star,
              onSelected: (_) => onRating(star),
            ),
        ],
      ),
    ),
  );

  Widget _chip(
    String label, {
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: ChoiceChip(
      label: Text(label, textDirection: TextDirection.rtl),
      selected: selected,
      onSelected: onSelected,
    ),
  );
}
