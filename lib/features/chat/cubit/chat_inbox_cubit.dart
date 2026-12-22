import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/network/realtime/realtime_events.dart';
import 'package:hywork/core/network/realtime/realtime_socket_client.dart';
import 'package:hywork/features/chat/data/api_chats_repository.dart';
import 'package:hywork/features/chat/data/dismissed_chats_store.dart';
import 'package:hywork/features/chat/models/backend_chat.dart';
import 'package:hywork/features/chat/data/backend_chat_mapper.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/models/chat_message.dart';
import 'package:hywork/features/chat/utils/chat_message_labels.dart';
import 'package:hywork/features/chat/utils/chat_sync.dart';

class ChatInboxState {
  const ChatInboxState({
    this.conversations = const [],
    this.typing = const {},
    this.query = '',
    this.unreadOnly = false,
    this.loading = false,
    this.refreshing = false,
    this.loadingMore = false,
    this.page = 0,
    this.hasMore = false,
    this.error,
  });

  final List<ChatConversation> conversations;

  /// The chats whose other person is writing right now.
  final Set<String> typing;
  final String query;
  final bool unreadOnly;
  final bool loading;
  final bool refreshing;
  final bool loadingMore;
  final int page;
  final bool hasMore;
  final String? error;

  List<ChatConversation> get filteredConversations {
    if (!unreadOnly) return conversations;
    return conversations
        .where((conversation) => conversation.unreadCount > 0)
        .toList(growable: false);
  }

  bool get hasUnread => conversations.any((chat) => chat.unreadCount > 0);

  ChatInboxState copyWith({
    List<ChatConversation>? conversations,
    Set<String>? typing,
    String? query,
    bool? unreadOnly,
    bool? loading,
    bool? refreshing,
    bool? loadingMore,
    int? page,
    bool? hasMore,
    String? error,
    bool clearError = false,
  }) {
    return ChatInboxState(
      conversations: conversations ?? this.conversations,
      typing: typing ?? this.typing,
      query: query ?? this.query,
      unreadOnly: unreadOnly ?? this.unreadOnly,
      loading: loading ?? this.loading,
      refreshing: refreshing ?? this.refreshing,
      loadingMore: loadingMore ?? this.loadingMore,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ChatInboxCubit extends Cubit<ChatInboxState> {
  ChatInboxCubit(
    this._repository, {
    required this.isCurrentAccount,
    RealtimeSocketClient? realtime,
    DismissedChatsStore? dismissed,
  }) : super(const ChatInboxState(loading: true)) {
    _dismissedStore = dismissed;
    _bindRealtime(realtime);
    unawaited(_restoreAndLoad());
  }

  final ApiChatsRepository _repository;
  final bool Function() isCurrentAccount;
  DismissedChatsStore? _dismissedStore;
  final Set<String> _dismissedIds = <String>{};
  final Set<String> _unreadDismissedIds = <String>{};

  Future<void> _restoreAndLoad() async {
    if (!isCurrentAccount()) {
      if (!isClosed) emit(const ChatInboxState());
      return;
    }
    final stored = await _dismissedStore?.read();
    if (isClosed || !isCurrentAccount()) return;
    if (stored != null) _applyDismissedSnapshot(stored);
    await load();
  }

  void _applyDismissedSnapshot(
    ({Set<String> ids, Set<String> unreadIds}) snapshot,
  ) {
    _dismissedIds
      ..clear()
      ..addAll(snapshot.ids);
    _unreadDismissedIds
      ..clear()
      ..addAll(snapshot.unreadIds);
  }

  void _rememberDismissed(Map<String, bool> unreadById) {
    for (final entry in unreadById.entries) {
      _dismissedIds.add(entry.key);
      if (entry.value) {
        _unreadDismissedIds.add(entry.key);
      } else {
        _unreadDismissedIds.remove(entry.key);
      }
    }
  }

  static const _pageSize = 20;

  int _listRevision = 0;
  Future<void>? _loadMoreInFlight;
  Future<void>? _refreshInFlight;
  Timer? _searchDebounce;
  StreamSubscription<RealtimeEvent>? _realtimeEvents;
  final Set<String> _deletedMessageIds = {};
  final Map<String, Timer> _typingTimers = {};

  void _bindRealtime(RealtimeSocketClient? realtime) {
    if (realtime == null) return;
    _realtimeEvents = realtime.events.listen(_onRealtimeEvent);
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    if (isClosed || !isCurrentAccount()) return;
    switch (event) {
      case RealtimeRecovered():
        unawaited(_coalescedRefresh());
      case RealtimeChatMessage(
        :final conversationId,
        :final message,
        :final unread,
      ):
        unawaited(
          _onIncomingMessage(
            conversationId: conversationId,
            message: message,
            unread: unread,
          ),
        );
      case RealtimeChatTyping(:final conversationId, :final typing):
        _setTyping(conversationId, typing);
      case RealtimeChatMessageDeleted(:final conversationId, :final messageId):
        _applySocketDeleted(
          conversationId: conversationId,
          messageId: messageId,
        );
      case RealtimeChatDeleted(:final conversationId):
        unawaited(_removeLocally({conversationId}));
      case RealtimeChatUnread(:final conversationId, :final unread):
        _applyConversationUnread(conversationId, unread);
      default:
        break;
    }
  }

  void _setTyping(String conversationId, bool typing) {
    _typingTimers.remove(conversationId)?.cancel();
    if (typing) {
      _typingTimers[conversationId] = Timer(
        ChatSync.peerTypingTimeout,
        () => _setTyping(conversationId, false),
      );
    }
    if (isClosed || state.typing.contains(conversationId) == typing) return;
    emit(
      state.copyWith(
        typing: typing
            ? {...state.typing, conversationId}
            : ({...state.typing}..remove(conversationId)),
      ),
    );
  }

  Future<void> _coalescedRefresh() {
    if (_refreshInFlight != null) return _refreshInFlight!;
    late final Future<void> future;
    future = refresh().whenComplete(() {
      if (identical(_refreshInFlight, future)) _refreshInFlight = null;
    });
    _refreshInFlight = future;
    return future;
  }

  Future<void> _onIncomingMessage({
    required String conversationId,
    required BackendChatMessage message,
    required int? unread,
  }) async {
    if (_dismissedIds.contains(conversationId)) {
      final snapshot = await _dismissedStore?.restore(conversationId);
      if (isClosed || !isCurrentAccount()) return;
      if (snapshot != null) {
        _applyDismissedSnapshot(snapshot);
      } else {
        _dismissedIds.remove(conversationId);
        _unreadDismissedIds.remove(conversationId);
      }
    }
    _applySocketMessage(
      conversationId: conversationId,
      message: message,
      unread: unread,
    );
  }

  void _applySocketMessage({
    required String conversationId,
    required BackendChatMessage message,
    required int? unread,
  }) {
    if (_deletedMessageIds.contains(message.id) && !message.deleted) {
      return;
    }
    final index = state.conversations.indexWhere(
      (conversation) => conversation.id == conversationId,
    );
    if (index < 0) {
      unawaited(_coalescedRefresh());
      return;
    }

    final current = state.conversations[index];
    final mapped = chatMessageFromBackend(message);
    if (!mapped.isMine) _setTyping(conversationId, false);
    final preview = chatMessagePreview(mapped);
    final nextUnread = unread != null
        ? (unread < 0 ? 0 : unread)
        : (mapped.isMine
              ? current.unreadCount
              : current.unreadCount + (mapped.deleted ? 0 : 1));
    final updated = current.copyWith(
      lastMessage: preview,
      lastMessageAt: mapped.sentAt,
      unreadCount: nextUnread,
    );
    final others = [
      for (final item in state.conversations)
        if (item.id != conversationId) item,
    ];
    emit(
      state.copyWith(conversations: List.unmodifiable([updated, ...others])),
    );
  }

  void _applySocketDeleted({
    required String conversationId,
    required String messageId,
  }) {
    _deletedMessageIds.add(messageId);
    final index = state.conversations.indexWhere(
      (conversation) => conversation.id == conversationId,
    );
    if (index < 0) {
      unawaited(_coalescedRefresh());
      return;
    }
    unawaited(_coalescedRefresh());
  }

  void _applyConversationUnread(String conversationId, int unread) {
    if (isClosed) return;
    final safe = unread < 0 ? 0 : unread;
    final updated = state.conversations
        .map((conversation) {
          if (conversation.id != conversationId) return conversation;
          return conversation.copyWith(unreadCount: safe);
        })
        .toList(growable: false);
    emit(state.copyWith(conversations: List.unmodifiable(updated)));
  }

  @override
  Future<void> close() async {
    _searchDebounce?.cancel();
    for (final timer in _typingTimers.values) {
      timer.cancel();
    }
    await _realtimeEvents?.cancel();
    _realtimeEvents = null;
    return super.close();
  }

  Future<void> load() => _runLoad(replace: true, keepExisting: false);

  Future<void> refresh() => _runLoad(replace: true, keepExisting: true);

  Future<void> loadMore() {
    if (state.loading ||
        state.refreshing ||
        state.loadingMore ||
        !state.hasMore ||
        !isCurrentAccount()) {
      return Future.value();
    }
    return _loadMoreInFlight ??= _runLoad(
      replace: false,
      keepExisting: true,
    ).whenComplete(() => _loadMoreInFlight = null);
  }

  Future<void> retry() => load();

  void search(String query) {
    if (isClosed) return;
    emit(state.copyWith(query: query));
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 320), () {
      if (!isClosed) unawaited(load());
    });
  }

  void toggleUnreadFilter() {
    if (isClosed) return;
    emit(state.copyWith(unreadOnly: !state.unreadOnly));
  }

  Future<bool> markAllAsRead() async {
    if (isClosed || !isCurrentAccount()) return false;
    final coverageIncomplete = state.hasMore;
    final targets = state.conversations
        .where((chat) => chat.unreadCount > 0)
        .map((chat) => chat.id)
        .toList(growable: false);

    if (targets.isEmpty) {
      return _confirmMarkAllComplete(coverageIncomplete: coverageIncomplete);
    }

    var failures = 0;
    for (final id in targets) {
      if (isClosed || !isCurrentAccount()) return false;
      try {
        await _repository.markRead(id);
        if (isClosed || !isCurrentAccount()) return false;
        markAsRead(id);
      } catch (_) {
        failures++;
      }
    }
    if (isClosed) return false;
    await refresh();
    if (isClosed) return false;

    final stillLoadedUnread = state.conversations.any(
      (chat) => chat.unreadCount > 0,
    );
    final ok = await _confirmMarkAllComplete(
      coverageIncomplete:
          coverageIncomplete || stillLoadedUnread || failures > 0,
    );
    return ok && failures == 0 && !stillLoadedUnread;
  }

  Future<bool> _confirmMarkAllComplete({
    required bool coverageIncomplete,
  }) async {
    if (isClosed || !isCurrentAccount()) return false;
    try {
      final badge = await _repository.unreadCount();
      if (isClosed || !isCurrentAccount()) return false;
      if (badge.chats > 0 || badge.messages > 0) {
        emit(state.copyWith(error: ChatStrings.markAllReadPartial));
        return false;
      }
      return true;
    } catch (_) {
      if (coverageIncomplete) {
        emit(state.copyWith(error: ChatStrings.markAllReadPartial));
        return false;
      }
      return true;
    }
  }

  void markAsRead(String conversationId) {
    if (isClosed) return;
    final updated = state.conversations
        .map((conversation) {
          if (conversation.id != conversationId) return conversation;
          return conversation.copyWith(unreadCount: 0);
        })
        .toList(growable: false);
    emit(state.copyWith(conversations: updated));
  }

  void updateConversationPreview(String conversationId, ChatMessage? message) {
    if (isClosed) return;
    final updated = state.conversations
        .map((conversation) {
          if (conversation.id != conversationId) return conversation;
          return conversation.copyWith(
            lastMessage: chatMessagePreview(message),
            lastMessageAt: message?.sentAt ?? conversation.lastMessageAt,
          );
        })
        .toList(growable: false);
    emit(state.copyWith(conversations: updated));
  }

  Future<int> dismissAll(Iterable<String> ids) async {
    if (isClosed || !isCurrentAccount()) return 0;
    final wanted = ids.toSet();
    final results = await Future.wait(
      wanted.map((id) async {
        try {
          await _repository.deleteChat(id);
          return id;
        } catch (_) {
          return null;
        }
      }),
    );
    if (isClosed || !isCurrentAccount()) return 0;
    final deleted = results.whereType<String>().toSet();
    await _removeLocally(deleted);
    return wanted.length - deleted.length;
  }

  Future<void> _removeLocally(Set<String> deleted) async {
    final unreadById = <String, bool>{};
    for (final item in state.conversations) {
      if (deleted.contains(item.id)) {
        unreadById[item.id] = item.unreadCount > 0;
      }
    }
    if (unreadById.isEmpty) return;
    try {
      final snapshot = await _dismissedStore?.dismiss(unreadById);
      if (isClosed || !isCurrentAccount()) return;
      if (snapshot != null) {
        _applyDismissedSnapshot(snapshot);
      } else {
        _rememberDismissed(unreadById);
      }
    } catch (_) {
      _rememberDismissed(unreadById);
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        conversations: List.unmodifiable([
          for (final item in state.conversations)
            if (!deleted.contains(item.id)) item,
        ]),
      ),
    );
  }

  void upsertConversation(ChatConversation conversation) {
    if (isClosed) return;
    if (_dismissedIds.remove(conversation.id)) {
      _unreadDismissedIds.remove(conversation.id);
      unawaited(_dismissedStore?.restore(conversation.id));
    }
    final others = state.conversations
        .where((item) => item.id != conversation.id)
        .toList();
    emit(
      state.copyWith(
        conversations: List.unmodifiable([conversation, ...others]),
      ),
    );
  }

  Future<void> _runLoad({
    required bool replace,
    required bool keepExisting,
  }) async {
    if (isClosed) return;
    if (!isCurrentAccount()) {
      emit(const ChatInboxState());
      return;
    }

    final revision = replace ? ++_listRevision : _listRevision;
    var page = replace ? 1 : state.page + 1;
    final query = state.query.trim();
    emit(
      state.copyWith(
        loading: replace && !keepExisting,
        refreshing: replace && keepExisting,
        loadingMore: !replace,
        clearError: true,
        conversations: replace && !keepExisting ? const [] : null,
        page: replace && !keepExisting ? 0 : null,
        hasMore: replace && !keepExisting ? false : null,
      ),
    );

    try {
      var result = await _repository.list(
        page: page,
        limit: _pageSize,
        q: query.isEmpty ? null : query,
      );
      if (isClosed || revision != _listRevision || !isCurrentAccount()) return;
      if (query != state.query.trim()) return;

      var skips = 0;
      while (skips < 4 &&
          result.items.isNotEmpty &&
          result.items.every((item) => _dismissedIds.contains(item.id)) &&
          result.page * result.limit < result.total) {
        skips++;
        page = result.page + 1;
        result = await _repository.list(
          page: page,
          limit: _pageSize,
          q: query.isEmpty ? null : query,
        );
        if (isClosed || revision != _listRevision || !isCurrentAccount()) {
          return;
        }
        if (query != state.query.trim()) return;
      }

      final mapped = [
        for (final item in result.items)
          if (!_dismissedIds.contains(item.id))
            chatConversationFromListItem(item),
      ];
      final merged = <ChatConversation>[];
      final seen = <String>{};
      if (!replace) {
        for (final item in state.conversations) {
          if (_dismissedIds.contains(item.id)) continue;
          if (seen.add(item.id)) merged.add(item);
        }
      }
      for (final item in mapped) {
        if (seen.add(item.id)) merged.add(item);
      }

      emit(
        state.copyWith(
          conversations: List.unmodifiable(merged),
          loading: false,
          refreshing: false,
          loadingMore: false,
          page: result.page,
          hasMore: result.page * result.limit < result.total,
          clearError: true,
        ),
      );
    } catch (_) {
      if (isClosed || revision != _listRevision) return;
      emit(
        state.copyWith(
          loading: false,
          refreshing: false,
          loadingMore: false,
          error: ChatStrings.loadFailed,
        ),
      );
    }
  }
}
