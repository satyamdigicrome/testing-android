import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';
import 'package:hywork/shared/models/post/post_item.dart';

import 'search_state.dart';

export 'search_state.dart';

/// Search query, presentation mode, tabs, suggestions, and people results.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit([this.repository]) : super(const SearchState());
  final ApiPostsRepository? repository;
  int _suggestionRevision = 0;
  int _usersRevision = 0;
  String _usersQuery = '';
  int _locationRevision = 0;
  String _locationQuery = '';

  void enterActive() {
    emit(
      state.copyWith(
        presentation: SearchPresentation.active,
        panel: SearchPanel.results,
        tab: SearchTab.posts,
      ),
    );
  }

  void exitActive() {
    _suggestionRevision++;
    _usersRevision++;
    _locationRevision++;
    _usersQuery = '';
    _locationQuery = '';
    emit(
      state.copyWith(
        presentation: SearchPresentation.browsing,
        panel: SearchPanel.results,
        query: '',
        submittedQuery: '',
        suggestions: const [],
        suggestionItems: const [],
        suggestionsLoading: false,
        suggestionsError: false,
        tagSuggestions: const [],
        tagsLoading: false,
        tagsError: false,
        users: const [],
        usersLoading: false,
        usersError: false,
        usersHasMore: false,
        usersPage: 0,
        showPostResults: false,
        clearSelectedTag: true,
        locationPosts: const [],
        locationLoading: false,
        locationError: false,
        locationHasMore: false,
        locationPage: 0,
        clearLocationSelectedId: true,
        locationWithoutCoords: 0,
      ),
    );
  }

  void selectTab(SearchTab tab) {
    if (state.tab == tab) return;
    _suggestionRevision++;
    emit(
      state.copyWith(
        tab: tab,
        showPostResults: false,
        clearSelectedTag: true,
        suggestions: const [],
        suggestionItems: const [],
        suggestionsLoading: false,
        suggestionsError: false,
        tagSuggestions: const [],
        tagsLoading: false,
        tagsError: false,
      ),
    );
  }

  /// Posts tab live suggestions (post/product/service only — not accounts).
  Future<void> loadSuggestions(String query) async {
    final repo = repository;
    final trimmed = query.trim();
    if (repo == null || trimmed.isEmpty) return;
    final revision = ++_suggestionRevision;
    emit(state.copyWith(suggestionsLoading: true, suggestionsError: false));
    try {
      final items = await repo.searchPostSuggestionItems(trimmed);
      if (!isClosed && revision == _suggestionRevision) {
        emit(
          state.copyWith(
            suggestionItems: items,
            suggestions: [for (final item in items) item.text],
            suggestionsLoading: false,
            suggestionsError: false,
            showPostResults: false,
          ),
        );
      }
    } catch (_) {
      if (!isClosed && revision == _suggestionRevision) {
        emit(
          state.copyWith(
            suggestionItems: const [],
            suggestions: const [],
            suggestionsLoading: false,
            suggestionsError: true,
          ),
        );
      }
    }
  }

  /// Empty Tags tab: tags from explore posts, then authoritative explore totals.
  Future<void> loadTagDiscovery() async {
    final repo = repository;
    if (repo == null) return;
    final revision = ++_suggestionRevision;
    emit(
      state.copyWith(
        tagsLoading: true,
        tagsError: false,
        tagSuggestions: const [],
        showPostResults: false,
        clearSelectedTag: true,
      ),
    );
    try {
      final tags = await repo.discoverExploreTags();
      if (isClosed || revision != _suggestionRevision) return;
      emit(
        state.copyWith(
          tagSuggestions: tags,
          tagsLoading: false,
          tagsError: false,
        ),
      );
      await _enrichVisibleTagCounts(tags, revision: revision);
    } catch (_) {
      if (!isClosed && revision == _suggestionRevision) {
        emit(
          state.copyWith(
            tagSuggestions: const [],
            tagsLoading: false,
            tagsError: true,
          ),
        );
      }
    }
  }

  /// Tags tab: only backend-identified tags (suggestion `source=tag` and/or
  /// tags on matching posts). Never promotes generic suggestion terms.
  Future<void> loadTagSuggestions(String query) async {
    final repo = repository;
    final trimmed = query.trim();
    if (repo == null || trimmed.isEmpty) {
      await loadTagDiscovery();
      return;
    }
    final revision = ++_suggestionRevision;
    emit(
      state.copyWith(
        tagsLoading: true,
        tagsError: false,
        showPostResults: false,
        clearSelectedTag: true,
      ),
    );
    try {
      final tags = await repo.searchMatchingTags(trimmed);
      if (isClosed || revision != _suggestionRevision) return;
      emit(
        state.copyWith(
          tagSuggestions: tags,
          tagsLoading: false,
          tagsError: false,
        ),
      );
      await _enrichVisibleTagCounts(tags, revision: revision);
    } catch (_) {
      if (!isClosed && revision == _suggestionRevision) {
        emit(
          state.copyWith(
            tagSuggestions: const [],
            tagsLoading: false,
            tagsError: true,
          ),
        );
      }
    }
  }

  Future<void> _enrichVisibleTagCounts(
    List<SearchTagHit> tags, {
    required int revision,
  }) async {
    final repo = repository;
    if (repo == null || tags.isEmpty) return;
    await repo.enrichTagCounts(
      tags,
      onUpdated: (hit) {
        if (isClosed || revision != _suggestionRevision) return;
        final current = state.tagSuggestions;
        final index = current.indexWhere(
          (item) => item.tag.toLowerCase() == hit.tag.toLowerCase(),
        );
        if (index < 0) return;
        final next = [...current];
        next[index] = hit;
        emit(state.copyWith(tagSuggestions: List.unmodifiable(next)));
      },
    );
  }

  /// Empty Posts tab: explore listing titles (not unclassified popular/trending).
  Future<void> loadPostDiscovery() async {
    final repo = repository;
    if (repo == null) return;
    final revision = ++_suggestionRevision;
    emit(
      state.copyWith(
        suggestionsLoading: true,
        suggestionsError: false,
        suggestionItems: const [],
        suggestions: const [],
        showPostResults: false,
      ),
    );
    try {
      final items = await repo.postDiscoverySuggestionItems();
      if (!isClosed && revision == _suggestionRevision) {
        emit(
          state.copyWith(
            suggestionItems: items,
            suggestions: [for (final item in items) item.text],
            suggestionsLoading: false,
            suggestionsError: false,
            // Keep legacy flags so older UI paths stay coherent.
            popularLoaded: true,
            trendingLoaded: true,
            popularLoading: false,
            trendingLoading: false,
          ),
        );
      }
    } catch (_) {
      if (!isClosed && revision == _suggestionRevision) {
        emit(
          state.copyWith(
            suggestionItems: const [],
            suggestions: const [],
            suggestionsLoading: false,
            suggestionsError: true,
            popularLoaded: true,
            trendingLoaded: true,
            popularLoading: false,
            trendingLoading: false,
          ),
        );
      }
    }
  }

  /// Posts empty-tab discovery entry point (explore titles).
  void loadDiscovery() {
    loadPostDiscovery();
  }

  void toggleCities() {
    if (state.panel == SearchPanel.cities) {
      closePanel();
      return;
    }
    emit(state.copyWith(panel: SearchPanel.cities));
  }

  void selectCity(String city) {
    _suggestionRevision++;
    emit(
      state.copyWith(
        city: city,
        citySelected: true,
        query: state.submittedQuery,
        panel: SearchPanel.results,
      ),
    );
  }

  void submit(String query, {bool showPostResults = true, String? tag}) {
    _suggestionRevision++;
    final submittedQuery = query.trim();
    emit(
      state.copyWith(
        query: submittedQuery,
        submittedQuery: submittedQuery,
        panel: SearchPanel.results,
        suggestions: const [],
        suggestionItems: const [],
        suggestionsLoading: false,
        suggestionsError: false,
        tagSuggestions: const [],
        tagsLoading: false,
        tagsError: false,
        showPostResults: showPostResults,
        selectedTag: tag,
        clearSelectedTag: tag == null,
      ),
    );
  }

  void applyLiveQuery(String query) {
    emit(
      state.copyWith(
        query: query,
        showPostResults: false,
        clearSelectedTag: true,
      ),
    );
  }

  void closePanel() {
    _suggestionRevision++;
    emit(
      state.copyWith(query: state.submittedQuery, panel: SearchPanel.results),
    );
  }

  int clearUsers() {
    final revision = ++_usersRevision;
    _usersQuery = '';
    emit(
      state.copyWith(
        users: const [],
        usersLoading: false,
        usersError: false,
        usersHasMore: false,
        usersPage: 0,
      ),
    );
    return revision;
  }

  void applyUsersPage(BackendUsersPage page, {required int revision}) {
    if (isClosed || revision != _usersRevision) return;
    emit(
      state.copyWith(
        users: List.unmodifiable(page.items),
        usersLoading: false,
        usersError: false,
        usersPage: page.page,
        usersHasMore: page.page * page.limit < page.total,
      ),
    );
  }

  /// Empty Accounts tab: request `GET /search?type=users` with an empty query.
  /// A 400 means the server requires search text; other failures surface as retry.
  Future<void> loadAccountDiscovery() async {
    final repo = repository;
    if (repo == null) {
      clearUsers();
      return;
    }
    final revision = ++_usersRevision;
    _usersQuery = '';
    emit(
      state.copyWith(
        users: const [],
        usersLoading: true,
        usersError: false,
        usersHasMore: false,
        usersPage: 0,
      ),
    );
    try {
      final page = await repo.discoverUsers(page: 1);
      if (isClosed || revision != _usersRevision) return;
      if (page == null) {
        emit(
          state.copyWith(
            users: const [],
            usersLoading: false,
            usersError: false,
            usersHasMore: false,
            usersPage: 0,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          users: List.unmodifiable(page.items),
          usersLoading: false,
          usersError: false,
          usersPage: page.page,
          usersHasMore: page.page * page.limit < page.total,
        ),
      );
    } catch (_) {
      if (!isClosed && revision == _usersRevision) {
        emit(
          state.copyWith(
            users: const [],
            usersLoading: false,
            usersError: true,
            usersHasMore: false,
            usersPage: 0,
          ),
        );
      }
    }
  }

  Future<void> refreshUsers(String query) async {
    final repo = repository;
    final trimmed = query.trim();
    if (repo == null) {
      clearUsers();
      return;
    }
    if (trimmed.isEmpty) {
      await loadAccountDiscovery();
      return;
    }
    final revision = ++_usersRevision;
    _usersQuery = trimmed;
    emit(
      state.copyWith(
        users: const [],
        usersLoading: true,
        usersError: false,
        usersHasMore: false,
        usersPage: 0,
      ),
    );
    try {
      final result = await repo.searchResults(
        query: trimmed,
        type: 'users',
        page: 1,
      );
      if (isClosed || revision != _usersRevision) return;
      emit(
        state.copyWith(
          users: List.unmodifiable(result.users.items),
          usersLoading: false,
          usersError: false,
          usersPage: result.users.page,
          usersHasMore:
              result.users.page * result.users.limit < result.users.total,
        ),
      );
    } catch (_) {
      if (!isClosed && revision == _usersRevision) {
        emit(
          state.copyWith(
            users: const [],
            usersLoading: false,
            usersError: true,
            usersHasMore: false,
            usersPage: 0,
          ),
        );
      }
    }
  }

  Future<void> loadMoreUsers() async {
    final repo = repository;
    if (repo == null || state.usersLoading || !state.usersHasMore) {
      return;
    }
    final discovery = _usersQuery.isEmpty;

    final revision = _usersRevision;
    final nextPage = state.usersPage + 1;
    emit(state.copyWith(usersLoading: true, usersError: false));
    try {
      final BackendUsersPage page;
      if (discovery) {
        final discovered = await repo.discoverUsers(page: nextPage);
        if (discovered == null) {
          throw const FormatException('Account discovery is unavailable.');
        }
        page = discovered;
      } else {
        final result = await repo.searchResults(
          query: _usersQuery,
          type: 'users',
          page: nextPage,
        );
        page = result.users;
      }
      if (isClosed || revision != _usersRevision) return;
      if (page.page != nextPage) {
        throw const FormatException('Unexpected users page.');
      }
      final seen = <String>{for (final user in state.users) user.id};
      final merged = [
        ...state.users,
        for (final user in page.items)
          if (seen.add(user.id)) user,
      ];
      emit(
        state.copyWith(
          users: List.unmodifiable(merged),
          usersLoading: false,
          usersError: false,
          usersPage: page.page,
          usersHasMore: page.page * page.limit < page.total,
        ),
      );
    } catch (_) {
      if (!isClosed && revision == _usersRevision) {
        emit(state.copyWith(usersLoading: false, usersError: true));
      }
    }
  }

  int clearLocationResults() {
    final revision = ++_locationRevision;
    _locationQuery = '';
    emit(
      state.copyWith(
        locationPosts: const [],
        locationLoading: false,
        locationError: false,
        locationHasMore: false,
        locationPage: 0,
        clearLocationSelectedId: true,
        locationWithoutCoords: 0,
      ),
    );
    return revision;
  }

  void selectLocationPost(String? id) {
    if (id == state.locationSelectedId) return;
    if (id == null) {
      emit(state.copyWith(clearLocationSelectedId: true));
      return;
    }
    if (!state.locationPosts.any((post) => post.id == id)) return;
    emit(state.copyWith(locationSelectedId: id));
  }

  /// Loads explore (empty query) or keyword search posts, then keeps only those
  /// with verified PublicPost coordinates. Not viewport/radius search.
  Future<void> refreshLocation(String query) async {
    final repo = repository;
    if (repo == null) {
      clearLocationResults();
      return;
    }
    final trimmed = query.trim();
    final revision = ++_locationRevision;
    _locationQuery = trimmed;
    emit(
      state.copyWith(
        locationPosts: const [],
        locationLoading: true,
        locationError: false,
        locationHasMore: false,
        locationPage: 0,
        clearLocationSelectedId: true,
        locationWithoutCoords: 0,
      ),
    );
    try {
      final page = await repo.loadLocationSearchPage(query: trimmed, page: 1);
      if (isClosed || revision != _locationRevision) return;
      final selected = page.items.isEmpty ? null : page.items.first.id;
      emit(
        state.copyWith(
          locationPosts: List.unmodifiable(page.items),
          locationLoading: false,
          locationError: false,
          locationPage: page.page,
          locationHasMore: page.hasMore,
          locationSelectedId: selected,
          clearLocationSelectedId: selected == null,
          locationWithoutCoords: page.scannedWithoutCoords,
        ),
      );
    } catch (_) {
      if (!isClosed && revision == _locationRevision) {
        emit(
          state.copyWith(
            locationPosts: const [],
            locationLoading: false,
            locationError: true,
            locationHasMore: false,
            locationPage: 0,
            clearLocationSelectedId: true,
            locationWithoutCoords: 0,
          ),
        );
      }
    }
  }

  Future<void> loadMoreLocation() async {
    final repo = repository;
    if (repo == null ||
        state.locationLoading ||
        !state.locationHasMore ||
        state.tab != SearchTab.location) {
      return;
    }
    final revision = _locationRevision;
    final nextPage = state.locationPage + 1;
    emit(state.copyWith(locationLoading: true, locationError: false));
    try {
      final page = await repo.loadLocationSearchPage(
        query: _locationQuery,
        page: nextPage,
      );
      if (isClosed || revision != _locationRevision) return;
      if (page.page != nextPage) {
        throw const FormatException('Unexpected location page.');
      }
      final seen = <String>{for (final post in state.locationPosts) post.id};
      final merged = <PostItem>[
        ...state.locationPosts,
        for (final post in page.items)
          if (seen.add(post.id)) post,
      ];
      final selected = state.locationSelectedId;
      final stillSelected =
          selected != null && merged.any((post) => post.id == selected);
      emit(
        state.copyWith(
          locationPosts: List.unmodifiable(merged),
          locationLoading: false,
          locationError: false,
          locationPage: page.page,
          locationHasMore: page.hasMore,
          locationSelectedId: stillSelected ? selected : null,
          clearLocationSelectedId: !stillSelected,
          locationWithoutCoords:
              state.locationWithoutCoords + page.scannedWithoutCoords,
        ),
      );
    } catch (_) {
      if (!isClosed && revision == _locationRevision) {
        emit(state.copyWith(locationLoading: false, locationError: true));
      }
    }
  }

  void clearQueryResults() {
    _suggestionRevision++;
    _usersRevision++;
    _locationRevision++;
    _usersQuery = '';
    _locationQuery = '';
    emit(
      state.copyWith(
        query: '',
        submittedQuery: '',
        suggestions: const [],
        suggestionItems: const [],
        suggestionsLoading: false,
        suggestionsError: false,
        tagSuggestions: const [],
        tagsLoading: false,
        tagsError: false,
        users: const [],
        usersLoading: false,
        usersError: false,
        usersHasMore: false,
        usersPage: 0,
        showPostResults: false,
        clearSelectedTag: true,
        locationPosts: const [],
        locationLoading: false,
        locationError: false,
        locationHasMore: false,
        locationPage: 0,
        clearLocationSelectedId: true,
        locationWithoutCoords: 0,
      ),
    );
  }
}
