import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/search_strings.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/models/post/post_seller.dart';

import 'package:hywork/features/search/presentation/cubit/search_cubit.dart';
import 'package:hywork/features/search/presentation/widgets/common/search_content.dart';
import 'package:hywork/features/search/presentation/widgets/header/search_header.dart';
import 'package:hywork/features/search/presentation/widgets/results/search_tabs.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';
import 'package:hywork/features/posts/presentation/cubit/backend_posts_cubit.dart';

/// Browsing grid by default; taps into the tabbed active-search experience.
class SearchView extends StatefulWidget {
  const SearchView({
    super.key,
    required this.active,
    this.publishedServiceId,
    this.onPostSelected,
    this.emptyStateTextAlign = TextAlign.right,
  });

  final bool active;
  final TextAlign emptyStateTextAlign;
  final String? publishedServiceId;
  final void Function(PostItem post, PostSeller seller)? onPostSelected;

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;
  String? _requestedKey;

  ({List<PostItem> posts, int page, bool hasMore})? _feedSnapshot;

  SearchCubit get _search => context.read<SearchCubit>();

  @override
  void initState() {
    super.initState();
    if (widget.publishedServiceId != null) _search.submit('');
    _controller.text = SearchStrings.display(_search.state.query);
    if (widget.active) {
      _restoreFeed();
    }
  }

  @override
  void didUpdateWidget(covariant SearchView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.publishedServiceId != null &&
        widget.publishedServiceId != oldWidget.publishedServiceId) {
      _exitActiveSearch();
    }
    if (!widget.active) {
      _focusNode.unfocus();
      _debounce?.cancel();
    }
    if (!oldWidget.active && widget.active && _search.state.isBrowsing) {
      _restoreFeed(refresh: true);
    }
  }

  void _snapshotFeed(BackendPostsCubit results) {
    if (_requestedKey != null && _requestedKey != 'feed:') return;
    final state = results.state;
    if (state.posts.isEmpty) return;
    _feedSnapshot = (
      posts: List.unmodifiable(state.posts),
      page: state.page,
      hasMore: state.hasMore,
    );
  }

  void _restoreFeed({bool refresh = false}) {
    final results = context.read<BackendPostsCubit?>();
    final repository = context.read<ApiPostsRepository?>();
    if (results == null || repository == null) return;
    final key = 'feed:';
    if (_requestedKey == key && !refresh) return;
    _search.clearUsers();
    final snapshot = _feedSnapshot;
    _requestedKey = key;
    if (snapshot != null && snapshot.posts.isNotEmpty && !refresh) {
      results.restore(
        posts: snapshot.posts,
        page: snapshot.page,
        hasMore: snapshot.hasMore,
        load: (page) => repository.loadFeed(page: page),
      );
      return;
    }
    results.refresh(
      preserve: false,
      load: (page) => repository.loadFeed(page: page),
    );
  }

  void _loadPosts(String query, {String? tag}) {
    final results = context.read<BackendPostsCubit?>();
    final repository = context.read<ApiPostsRepository?>();
    if (results == null || repository == null) return;
    _snapshotFeed(results);
    final key = tag != null ? 'tag:$tag' : 'posts:$query';
    if (_requestedKey == key) return;
    _requestedKey = key;
    results.refresh(
      preserve: false,
      load: (page) {
        if (tag != null) {
          return repository.explore(tag: tag, page: page);
        }
        return repository.search(query: query, page: page);
      },
    );
  }

  void _enterActive() {
    if (_search.state.isActive) {
      _focusNode.requestFocus();
      return;
    }
    final results = context.read<BackendPostsCubit?>();
    if (results != null) _snapshotFeed(results);
    _search.enterActive();
    _prepareEmptyTab(_search.state.tab);
    _focusNode.requestFocus();
  }

  /// Empty-query content for the selected tab (never shared chips + feed).
  void _prepareEmptyTab(SearchTab tab) {
    switch (tab) {
      case SearchTab.posts:
        _search.loadDiscovery();
      case SearchTab.accounts:
        unawaited(_search.loadAccountDiscovery());
      case SearchTab.tags:
        unawaited(_search.loadTagDiscovery());
      case SearchTab.location:
        // Explore page enriched with PublicPost coordinates (not nearby search).
        unawaited(_search.refreshLocation(''));
    }
  }

  void _exitActiveSearch() {
    _debounce?.cancel();
    _focusNode.unfocus();
    _controller.clear();
    _search.exitActive();
    _requestedKey = null;
    _restoreFeed();
  }

  void _onTabSelected(SearchTab tab) {
    _debounce?.cancel();
    _search.selectTab(tab);
    final query = _controller.text.trim();
    if (query.isEmpty) {
      _prepareEmptyTab(tab);
      return;
    }
    // selectTab resets showPostResults — load live tab content for the query.
    _runForTab(tab, query, committed: false);
  }

  void _runForTab(SearchTab tab, String query, {required bool committed}) {
    switch (tab) {
      case SearchTab.posts:
        if (committed) {
          _search.submit(query, showPostResults: true);
          _loadPosts(query);
        } else {
          _search.applyLiveQuery(query);
          unawaited(_search.loadSuggestions(query));
        }
      case SearchTab.accounts:
        _search.applyLiveQuery(query);
        unawaited(_search.refreshUsers(query));
      case SearchTab.tags:
        if (committed && _search.state.selectedTag != null) {
          _loadPosts(query, tag: _search.state.selectedTag);
        } else if (committed) {
          final tag = query.replaceFirst(RegExp(r'^#+'), '');
          _search.submit(query, showPostResults: true, tag: tag);
          _loadPosts(query, tag: tag);
        } else {
          _search.applyLiveQuery(query);
          unawaited(_search.loadTagSuggestions(query));
        }
      case SearchTab.location:
        _search.applyLiveQuery(query);
        unawaited(_search.refreshLocation(query));
    }
  }

  void _editQuery(String query) {
    _debounce?.cancel();
    setState(() {});
    if (!_search.state.isActive) _search.enterActive();

    if (query.trim().isEmpty) {
      _search.clearQueryResults();
      // Keep feed snapshot warm for browsing restore, but show tab content.
      _restoreFeed();
      _prepareEmptyTab(_search.state.tab);
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      final current = _controller.text.trim();
      if (current.isEmpty) {
        _search.clearQueryResults();
        _restoreFeed();
        _prepareEmptyTab(_search.state.tab);
        return;
      }
      _runForTab(_search.state.tab, current, committed: false);
    });
  }

  void _submit(String query) {
    _debounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _controller.clear();
      _search.clearQueryResults();
      _requestedKey = null;
      _restoreFeed();
      return;
    }
    if (!_search.state.isActive) _search.enterActive();
    _updateField(trimmed);
    final tab = _search.state.tab;
    switch (tab) {
      case SearchTab.posts:
        _search.submit(trimmed, showPostResults: true);
        _loadPosts(trimmed);
      case SearchTab.accounts:
        _search.submit(trimmed, showPostResults: false);
        unawaited(_search.refreshUsers(trimmed));
      case SearchTab.tags:
        final tag = trimmed.replaceFirst(RegExp(r'^#+'), '');
        _search.submit(trimmed, showPostResults: true, tag: tag);
        _loadPosts(trimmed, tag: tag);
      case SearchTab.location:
        _search.submit(trimmed, showPostResults: false);
        unawaited(_search.refreshLocation(trimmed));
    }
    _focusNode.unfocus();
  }

  void _selectSuggestion(String term) {
    _controller.value = TextEditingValue(
      text: term,
      selection: TextSelection.collapsed(offset: term.length),
    );
    _submit(term);
  }

  void _selectTag(String tag) {
    final cleaned = tag.replaceFirst(RegExp(r'^#+'), '').trim();
    if (cleaned.isEmpty) return;
    _controller.value = TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cleaned.length),
    );
    // Exact filter via GET /explore?tag=… (verified), not keyword search.
    _search.submit(cleaned, showPostResults: true, tag: cleaned);
    _loadPosts(cleaned, tag: cleaned);
    _focusNode.unfocus();
  }

  void _updateField(String query) {
    final text = SearchStrings.display(query);
    if (_controller.text == text) return;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _clearQuery() {
    _debounce?.cancel();
    _controller.clear();
    _search.clearQueryResults();
    _requestedKey = null;
    // Restore browsing feed data; active UI uses tab-specific empty content.
    _restoreFeed();
    if (_search.state.isActive) {
      _prepareEmptyTab(_search.state.tab);
    }
    setState(() {});
  }

  void _selectCity(String city) {
    _debounce?.cancel();
    _search.selectCity(city);
    _updateField(_search.state.query);
    if (_search.state.isBrowsing || _controller.text.trim().isEmpty) {
      _requestedKey = null;
      _restoreFeed(refresh: true);
    } else {
      _submit(_controller.text);
    }
  }

  void _toggleCities() {
    _focusNode.unfocus();
    _search.toggleCities();
  }

  void _onBack(bool didPop, Object? result) {
    if (didPop || !widget.active) return;
    if (_search.state.panel == SearchPanel.cities) {
      _search.closePanel();
      return;
    }
    if (_search.state.isActive) {
      _exitActiveSearch();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        final citiesOpen = state.panel == SearchPanel.cities;
        final blockPop = citiesOpen || state.isActive;
        return PopScope(
          canPop: !widget.active || !blockPop,
          onPopInvokedWithResult: _onBack,
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  children: [
                    SearchHeader(
                      controller: _controller,
                      focusNode: _focusNode,
                      city: state.city,
                      showCity: state.isBrowsing || citiesOpen,
                      showClose: state.isActive || citiesOpen,
                      onClose: citiesOpen
                          ? _search.closePanel
                          : _exitActiveSearch,
                      onChanged: _editQuery,
                      onTap: _enterActive,
                      onSearch: () => _submit(_controller.text),
                      onClear: _clearQuery,
                      onCityPressed: _toggleCities,
                    ),
                    if (state.isActive && !citiesOpen)
                      SearchTabs(
                        selected: state.tab,
                        onSelected: _onTabSelected,
                      ),
                    Expanded(
                      child: SearchContent(
                        key: ValueKey(widget.publishedServiceId),
                        state: state,
                        fieldText: _controller.text,
                        onCitySelected: _selectCity,
                        onQuerySelected: _selectSuggestion,
                        onTagSelected: _selectTag,
                        onLoadMoreUsers: _search.loadMoreUsers,
                        onRetryUsers: () =>
                            _search.refreshUsers(_controller.text.trim()),
                        onRetryLocation: () =>
                            _search.refreshLocation(_controller.text.trim()),
                        onLoadMoreLocation: _search.loadMoreLocation,
                        onPostSelected: widget.onPostSelected,
                        emptyStateTextAlign: widget.emptyStateTextAlign,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
