import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/network/realtime/realtime_events.dart';
import 'package:hywork/core/network/realtime/realtime_socket_client.dart';
import 'package:hywork/features/chat/data/api_chats_repository.dart';
import 'package:hywork/features/chat/data/dismissed_chats_store.dart';

class ChatUnreadState {
  const ChatUnreadState({this.chats, this.messages});

  /// Unread conversation count from `GET /chats/unread-count`.
  final int? chats;

  /// Unread message count from `GET /chats/unread-count`.
  final int? messages;

  /// Inbox button badge uses unread **conversation** count.
  int get badgeCount => chats ?? 0;

  ChatUnreadState copyWith({int? chats, int? messages}) => ChatUnreadState(
    chats: chats ?? this.chats,
    messages: messages ?? this.messages,
  );
}

/// Shared account-scoped unread chats/messages badge state.
class ChatUnreadCubit extends Cubit<ChatUnreadState> {
  ChatUnreadCubit(
    this._repository, {
    required this.isCurrentAccount,
    RealtimeSocketClient? realtime,
    DismissedChatsStore? dismissed,
  }) : super(const ChatUnreadState()) {
    _dismissedStore = dismissed;
    _bindRealtime(realtime);
    if (isCurrentAccount()) {
      unawaited(refresh());
    }
  }

  final ApiChatsRepository _repository;
  final bool Function() isCurrentAccount;
  DismissedChatsStore? _dismissedStore;

  int _revision = 0;
  int _hiddenUnreadChats = 0;
  int? _serverChats;
  int? _serverMessages;
  Future<void>? _inFlight;
  StreamSubscription<RealtimeEvent>? _realtimeEvents;

  void _bindRealtime(RealtimeSocketClient? realtime) {
    if (realtime == null) return;
    _realtimeEvents = realtime.events.listen(_onRealtimeEvent);
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    if (isClosed || !isCurrentAccount()) return;
    switch (event) {
      case RealtimeReady(:final unread):
        applyReadyUnread(
          chats: unread.chats,
          chatMessages: unread.chatMessages,
        );
      case RealtimeRecovered():
        unawaited(refresh());
      case RealtimeChatUnread():
        // Per-conversation `unread` is not the global badge — REST refresh.
        unawaited(refresh());
      case RealtimeChatMessage(:final conversationId):
        // A new message brings a hidden chat back, then the badge refreshes.
        unawaited(_restoreAndRefresh(conversationId));
      default:
        break;
    }
  }

  Future<void> refresh() {
    if (!isCurrentAccount()) return Future.value();
    if (_inFlight != null) return _inFlight!;
    late final Future<void> future;
    future = _run().whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
    _inFlight = future;
    return future;
  }

  Future<void> _restoreAndRefresh(String conversationId) async {
    if (isClosed || !isCurrentAccount()) return;
    await _dismissedStore?.restore(conversationId);
    if (isClosed || !isCurrentAccount()) return;
    final inFlight = _inFlight;
    if (inFlight != null) await inFlight;
    if (isClosed || !isCurrentAccount()) return;
    await refresh();
  }

  Future<void> _run() async {
    if (isClosed || !isCurrentAccount()) return;
    final revision = ++_revision;
    try {
      final count = await _repository.unreadCount();
      final stored = await _dismissedStore?.read();
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      _hiddenUnreadChats = stored?.unreadIds.length ?? 0;
      _serverChats = count.chats;
      _serverMessages = count.messages;
      _emitVisible();
    } catch (_) {
      // Keep the previous badge value; never fabricate zero on failure.
      if (isClosed || revision != _revision) return;
    }
  }

  /// Re-reads hidden chats so the badge drops as soon as the inbox hides them.
  Future<void> syncHidden() async {
    if (isClosed || !isCurrentAccount()) return;
    final revision = ++_revision;
    final stored = await _dismissedStore?.read();
    if (isClosed || revision != _revision || !isCurrentAccount()) return;
    _hiddenUnreadChats = stored?.unreadIds.length ?? 0;
    _emitVisible();
  }

  void _emitVisible() {
    if (isClosed || _serverChats == null) return;
    final visible = _serverChats! - _hiddenUnreadChats;
    emit(
      ChatUnreadState(
        chats: visible < 0 ? 0 : visible,
        messages: _serverMessages,
      ),
    );
  }

  /// Authoritative counters from Socket.IO `ready.unread`.
  void applyReadyUnread({required int chats, required int chatMessages}) {
    if (isClosed || !isCurrentAccount()) return;
    if (chats < 0 || chatMessages < 0) return;
    // Invalidate in-flight REST so a stale response cannot overwrite ready.
    _revision++;
    _serverChats = chats;
    _serverMessages = chatMessages;
    _emitVisible();
    unawaited(syncHidden());
  }

  /// Optimistic local adjustment after a confirmed mark-read (not a fallback).
  void applyConversationRead() {
    if (isClosed || _serverChats == null) return;
    _revision++;
    _serverChats = _serverChats! > 0 ? _serverChats! - 1 : 0;
    _emitVisible();
  }

  void clear() {
    _revision++;
    _serverChats = null;
    _serverMessages = null;
    _hiddenUnreadChats = 0;
    if (!isClosed) emit(const ChatUnreadState());
  }

  @override
  Future<void> close() async {
    await _realtimeEvents?.cancel();
    _realtimeEvents = null;
    return super.close();
  }
}
