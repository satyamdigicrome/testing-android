import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';

class MyPostsState {
  const MyPostsState({
    this.items = const [],
    this.page = 0,
    this.hasMore = true,
    this.loading = false,
    this.refreshing = false,
    this.error = false,
  });

  final List<MyServerPost> items;

  /// Last page loaded, or 0 before the first one arrives.
  final int page;
  final bool hasMore, loading, refreshing, error;

  MyPostsState copyWith({
    List<MyServerPost>? items,
    bool? loading,
    bool? refreshing,
    bool? error,
  }) => MyPostsState(
    items: items ?? this.items,
    page: page,
    hasMore: hasMore,
    loading: loading ?? this.loading,
    refreshing: refreshing ?? this.refreshing,
    error: error ?? this.error,
  );
}

/// The account's own posts in every status, loaded page by page on scroll.
class MyPostsCubit extends Cubit<MyPostsState> {
  MyPostsCubit(this._load, {Stream<String>? deletedPosts})
    : super(const MyPostsState()) {
    _deletions = deletedPosts?.listen(
      (id) => emit(
        state.copyWith(
          items: List.unmodifiable(state.items.where((post) => post.id != id)),
        ),
      ),
    );
  }

  final Future<MyPostsPage> Function(int page) _load;
  StreamSubscription<String>? _deletions;
  int _revision = 0;
  bool _refreshFailed = false;

  Future<void> loadMore() async {
    if (isClosed || state.loading || !state.hasMore) return;
    await _run(from: state.page + 1, to: state.page + 1, keep: true);
  }

  /// Reloads everything loaded so far, so the list keeps its scroll position.
  Future<void> refresh() =>
      _run(from: 1, to: state.page < 1 ? 1 : state.page, keep: false);

  /// Repeats whichever load failed last.
  Future<void> retry() => _refreshFailed ? refresh() : loadMore();

  Future<void> _run({
    required int from,
    required int to,
    required bool keep,
  }) async {
    if (isClosed) return;
    final revision = ++_revision;
    bool current() => !isClosed && revision == _revision;
    emit(state.copyWith(loading: true, refreshing: !keep, error: false));
    try {
      final loaded = <MyServerPost>[];
      var page = from;
      late bool hasMore;
      while (true) {
        final result = await _load(page);
        if (!current()) return;
        if (result.page != page) {
          throw const FormatException('Unexpected page.');
        }
        loaded.addAll(result.items);
        hasMore = page * result.limit < result.total;
        if (page >= to || !hasMore) break;
        page++;
      }
      final seen = <String>{};
      emit(
        MyPostsState(
          items: List.unmodifiable([
            for (final post in [if (keep) ...state.items, ...loaded])
              if (seen.add(post.id)) post,
          ]),
          page: page,
          hasMore: hasMore,
        ),
      );
    } catch (_) {
      if (!current()) return;
      _refreshFailed = !keep;
      emit(state.copyWith(loading: false, refreshing: false, error: true));
    }
  }

  @override
  Future<void> close() async {
    await _deletions?.cancel();
    return super.close();
  }
}
