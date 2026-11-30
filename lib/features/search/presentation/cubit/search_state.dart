import 'package:hywork/core/localization/strings/search_strings.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';
import 'package:hywork/shared/models/post/post_item.dart';

enum SearchPanel { results, cities, suggestions }

/// Default browsing grid vs the tabbed active-search experience.
enum SearchPresentation { browsing, active }

/// Active-search tabs (design order: Location | Tags | Accounts | Posts).
enum SearchTab { location, tags, accounts, posts }

class SearchState {
  const SearchState({
    this.presentation = SearchPresentation.browsing,
    this.tab = SearchTab.posts,
    this.query = '',
    this.submittedQuery = '',
    this.city = SearchStrings.tehran,
    this.citySelected = false,
    this.panel = SearchPanel.results,
    this.suggestions = const [],
    this.suggestionItems = const [],
    this.tagSuggestions = const [],
    this.tagsLoading = false,
    this.tagsError = false,
    this.popular = const [],
    this.trending = const [],
    this.suggestionsLoading = false,
    this.suggestionsError = false,
    this.popularLoading = false,
    this.trendingLoading = false,
    this.popularLoaded = false,
    this.trendingLoaded = false,
    this.users = const [],
    this.usersLoading = false,
    this.usersError = false,
    this.usersHasMore = false,
    this.usersPage = 0,
    this.showPostResults = false,
    this.selectedTag,
    this.locationPosts = const [],
    this.locationLoading = false,
    this.locationError = false,
    this.locationHasMore = false,
    this.locationPage = 0,
    this.locationSelectedId,
    this.locationWithoutCoords = 0,
  });

  final SearchPresentation presentation;
  final SearchTab tab;
  final String query;
  final String submittedQuery;
  final String city;
  final bool citySelected;
  final SearchPanel panel;
  final List<String> suggestions, popular, trending;
  final List<SearchSuggestionItem> suggestionItems;

  /// Confirmed tags only (`source=tag` and/or tags on matching posts).
  final List<SearchTagHit> tagSuggestions;
  final bool tagsLoading, tagsError;
  final bool suggestionsLoading,
      suggestionsError,
      popularLoading,
      trendingLoading,
      popularLoaded,
      trendingLoaded;
  final List<SearchUserHit> users;
  final bool usersLoading, usersError, usersHasMore;
  final int usersPage;

  /// Posts/Tags tab: false = suggestion list while typing; true = results grid.
  final bool showPostResults;
  final String? selectedTag;

  /// Location tab: posts with verified PublicPost coordinates.
  final List<PostItem> locationPosts;
  final bool locationLoading, locationError, locationHasMore;
  final int locationPage;

  /// Backend ID of the selected map/carousel item.
  final String? locationSelectedId;

  /// List hits on the latest page that matched search but lacked public coords.
  final int locationWithoutCoords;

  bool get isActive => presentation == SearchPresentation.active;
  bool get isBrowsing => presentation == SearchPresentation.browsing;

  SearchState copyWith({
    SearchPresentation? presentation,
    SearchTab? tab,
    String? query,
    String? submittedQuery,
    String? city,
    bool? citySelected,
    SearchPanel? panel,
    List<String>? suggestions,
    List<SearchSuggestionItem>? suggestionItems,
    List<SearchTagHit>? tagSuggestions,
    bool? tagsLoading,
    bool? tagsError,
    List<String>? popular,
    List<String>? trending,
    bool? suggestionsLoading,
    bool? suggestionsError,
    bool? popularLoading,
    bool? trendingLoading,
    bool? popularLoaded,
    bool? trendingLoaded,
    List<SearchUserHit>? users,
    bool? usersLoading,
    bool? usersError,
    bool? usersHasMore,
    int? usersPage,
    bool? showPostResults,
    String? selectedTag,
    bool clearSelectedTag = false,
    List<PostItem>? locationPosts,
    bool? locationLoading,
    bool? locationError,
    bool? locationHasMore,
    int? locationPage,
    String? locationSelectedId,
    bool clearLocationSelectedId = false,
    int? locationWithoutCoords,
  }) {
    return SearchState(
      presentation: presentation ?? this.presentation,
      tab: tab ?? this.tab,
      query: query ?? this.query,
      submittedQuery: submittedQuery ?? this.submittedQuery,
      city: city ?? this.city,
      citySelected: citySelected ?? this.citySelected,
      panel: panel ?? this.panel,
      suggestions: suggestions ?? this.suggestions,
      suggestionItems: suggestionItems ?? this.suggestionItems,
      tagSuggestions: tagSuggestions ?? this.tagSuggestions,
      tagsLoading: tagsLoading ?? this.tagsLoading,
      tagsError: tagsError ?? this.tagsError,
      popular: popular ?? this.popular,
      trending: trending ?? this.trending,
      suggestionsLoading: suggestionsLoading ?? this.suggestionsLoading,
      suggestionsError: suggestionsError ?? this.suggestionsError,
      popularLoading: popularLoading ?? this.popularLoading,
      trendingLoading: trendingLoading ?? this.trendingLoading,
      popularLoaded: popularLoaded ?? this.popularLoaded,
      trendingLoaded: trendingLoaded ?? this.trendingLoaded,
      users: users ?? this.users,
      usersLoading: usersLoading ?? this.usersLoading,
      usersError: usersError ?? this.usersError,
      usersHasMore: usersHasMore ?? this.usersHasMore,
      usersPage: usersPage ?? this.usersPage,
      showPostResults: showPostResults ?? this.showPostResults,
      selectedTag: clearSelectedTag ? null : (selectedTag ?? this.selectedTag),
      locationPosts: locationPosts ?? this.locationPosts,
      locationLoading: locationLoading ?? this.locationLoading,
      locationError: locationError ?? this.locationError,
      locationHasMore: locationHasMore ?? this.locationHasMore,
      locationPage: locationPage ?? this.locationPage,
      locationSelectedId: clearLocationSelectedId
          ? null
          : (locationSelectedId ?? this.locationSelectedId),
      locationWithoutCoords:
          locationWithoutCoords ?? this.locationWithoutCoords,
    );
  }
}
