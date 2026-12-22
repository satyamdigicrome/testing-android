import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/network/realtime/realtime_connection_state.dart';
import 'package:hywork/core/network/realtime/realtime_events.dart';
import 'package:hywork/core/network/realtime/realtime_socket_client.dart';
import 'package:hywork/features/chat/data/api_chats_repository.dart';
import 'package:hywork/features/chat/data/backend_chat_mapper.dart';
import 'package:hywork/features/chat/data/hidden_messages_store.dart';
import 'package:hywork/features/chat/models/backend_chat.dart';
import 'package:hywork/features/chat/models/chat_message.dart';
import 'package:hywork/features/chat/models/chat_quote.dart';
import 'package:hywork/features/chat/utils/chat_sync.dart';
import 'package:hywork/features/chat/services/chat_media_store.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/posts/domain/models/profile_category.dart';
import 'package:hywork/features/profile/data/api_public_profile_repository.dart';

class ConversationState {
  const ConversationState({
    this.messages = const [],
    this.outbox = const [],
    this.pendingReactions = const {},
    this.replyTo,
    this.loading = false,
    this.loadingMore = false,
    this.refreshing = false,
    this.blocked = false,
    this.canSend = true,
    this.cannotSendReason,
    this.peerUserId,
    this.warnings = const [],
    this.hasMore = false,
    this.nextBefore,
    this.sendingMedia = false,
    this.selectionMode = false,
    this.emojiVisible = false,
    this.pickingAttachment = false,
    this.selected = const {},
    this.error,
    this.markedRead = false,
    this.peerTyping = false,
  });

  final List<ChatMessage> messages;

  /// Messages of this phone the server does not have yet.
  final List<ChatMessage> outbox;

  /// Reactions being sent, by message. Null is one being taken back.
  final Map<String, String?> pendingReactions;

  /// The message the next one replies to.
  final ChatMessage? replyTo;
  final bool loading;
  final bool loadingMore;
  final bool refreshing;
  final bool blocked;
  final bool canSend;
  final String? cannotSendReason;
  final String? peerUserId;
  final List<BackendChatWarning> warnings;
  final bool hasMore;
  final String? nextBefore;
  final bool sendingMedia;
  final bool selectionMode;
  final bool emojiVisible;
  final bool pickingAttachment;
  final Set<String> selected;
  final String? error;
  final bool markedRead;
  final bool peerTyping;

  List<ChatMessage> get visibleMessages => [
    for (final message in messages)
      if (!message.deleted) message,
    ...outbox,
  ];

  String? get restrictionLabel =>
      canSend ? null : ChatStrings.cannotSendReason(cannotSendReason);

  ConversationState copyWith({
    List<ChatMessage>? messages,
    List<ChatMessage>? outbox,
    Map<String, String?>? pendingReactions,
    ChatMessage? replyTo,
    bool clearReplyTo = false,
    bool? loading,
    bool? loadingMore,
    bool? refreshing,
    bool? blocked,
    bool? canSend,
    String? cannotSendReason,
    bool clearCannotSendReason = false,
    String? peerUserId,
    List<BackendChatWarning>? warnings,
    bool? hasMore,
    String? nextBefore,
    bool clearNextBefore = false,
    bool? sendingMedia,
    bool? selectionMode,
    bool? emojiVisible,
    bool? pickingAttachment,
    Set<String>? selected,
    String? error,
    bool clearError = false,
    bool? markedRead,
    bool? peerTyping,
  }) => ConversationState(
    messages: messages ?? this.messages,
    outbox: outbox ?? this.outbox,
    pendingReactions: pendingReactions ?? this.pendingReactions,
    replyTo: clearReplyTo ? null : (replyTo ?? this.replyTo),
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    refreshing: refreshing ?? this.refreshing,
    blocked: blocked ?? this.blocked,
    canSend: canSend ?? this.canSend,
    cannotSendReason: clearCannotSendReason
        ? null
        : (cannotSendReason ?? this.cannotSendReason),
    peerUserId: peerUserId ?? this.peerUserId,
    warnings: warnings ?? this.warnings,
    hasMore: hasMore ?? this.hasMore,
    nextBefore: clearNextBefore ? null : (nextBefore ?? this.nextBefore),
    sendingMedia: sendingMedia ?? this.sendingMedia,
    selectionMode: selectionMode ?? this.selectionMode,
    emojiVisible: emojiVisible ?? this.emojiVisible,
    pickingAttachment: pickingAttachment ?? this.pickingAttachment,
    selected: selected ?? this.selected,
    error: clearError ? null : (error ?? this.error),
    markedRead: markedRead ?? this.markedRead,
    peerTyping: peerTyping ?? this.peerTyping,
  );
}

class ConversationCubit extends Cubit<ConversationState> {
  ConversationCubit({
    required this.conversationId,
    required this.repository,
    required this.isCurrentAccount,
    required this.currentUserId,
    this.mediaStore,
    this.hidden,
    this.profiles,
    this.onMarkedRead,
    this.realtime,
    this.pollInterval = ChatSync.messagePollInterval,
    this.detailsInterval = ChatSync.detailsPollInterval,
    this.peerTypingTimeout = ChatSync.peerTypingTimeout,
  }) : super(const ConversationState(loading: true)) {
    _bindRealtime();
    if (isCurrentAccount()) {
      unawaited(_start());
    } else {
      emit(const ConversationState());
    }
  }

  final String conversationId;
  final ApiChatsRepository repository;
  final bool Function() isCurrentAccount;
  final String? Function() currentUserId;
  final ChatMediaStore? mediaStore;
  final HiddenMessagesStore? hidden;
  final ApiPublicProfileRepository? profiles;
  final void Function()? onMarkedRead;
  final RealtimeSocketClient? realtime;

  final Duration pollInterval;
  final Duration detailsInterval;
  final Duration peerTypingTimeout;

  static const _pageSize = 30;

  int _loadRevision = 0;
  int _localIds = 0;
  int _pollGeneration = 0;
  int _pollFailures = 0;
  Future<void>? _loadMoreInFlight;
  Future<bool>? _silentInFlight;
  int? _silentInFlightGeneration;
  Timer? _pollTimer;
  Timer? _detailsTimer;
  Timer? _peerTypingTimer;
  Timer? _typingHeartbeat;
  StreamSubscription<RealtimeEvent>? _realtimeEvents;
  StreamSubscription<RealtimeConnectionState>? _realtimeStates;
  bool _markingRead = false;
  bool _initialReady = false;
  bool _routeVisible = false;
  bool _appForeground = true;
  bool _socketReady = false;
  bool _socketReconciled = false;
  bool _composerTyping = false;
  DateTime? _lastDetailsAt;
  DateTime? _peerReadAt;

  final Set<String> _locallyDeleted = {};

  /// Messages go out one at a time so that they arrive in order.
  Future<void> _sendQueue = Future.value();
  final List<ChatAttachment> _preparedPhotos = [];

  /// Messages that failed after their chat was left, to show on its return.
  static final Map<String, List<ChatMessage>> _unsent = {};

  String get _unsentKey => '${currentUserId()}|$conversationId';

  String? _gapResumeBefore;

  Future<void> _start() async {
    final unsent = _unsent.remove(_unsentKey);
    if (unsent != null) emit(state.copyWith(outbox: unsent));
    _locallyDeleted.addAll(await hidden?.read() ?? const {});
    await load();
  }

  bool get _isActive =>
      !isClosed &&
      _initialReady &&
      _routeVisible &&
      _appForeground &&
      isCurrentAccount();

  bool get _shouldMessagePoll =>
      _isActive && !(_socketReady && _socketReconciled);

  bool get _shouldDetailsPoll => _isActive;

  @visibleForTesting
  bool get isPollingScheduled => _pollTimer != null;

  @visibleForTesting
  bool get isDetailsPollingScheduled => _detailsTimer != null;

  @visibleForTesting
  bool get isSocketReadyForPolling => _socketReady;

  @visibleForTesting
  Future<bool> debugPollOnce({bool refreshDetails = false}) =>
      _silentSync(_pollGeneration, refreshDetails: refreshDetails);

  void _bindRealtime() {
    final client = realtime;
    if (client == null) return;
    _socketReady = client.isReady;
    _realtimeStates = client.connectionStates.listen(_onRealtimeState);
    _realtimeEvents = client.events.listen(_onRealtimeEvent);
  }

  void _onRealtimeState(RealtimeConnectionState next) {
    if (isClosed || !isCurrentAccount()) return;
    final ready = next == RealtimeConnectionState.ready;
    if (ready == _socketReady) {
      _syncSyncTimers();
      return;
    }
    _socketReady = ready;
    if (!ready) {
      _socketReconciled = false;
      _clearPeerTyping();
      _syncSyncTimers();
      return;
    }
    unawaited(_onSocketBecameReady());
  }

  Future<void> _onSocketBecameReady() async {
    if (isClosed || !isCurrentAccount()) return;
    if (!_initialReady) {
      _syncSyncTimers();
      return;
    }
    final generation = ++_pollGeneration;
    _pollTimer?.cancel();
    _pollTimer = null;
    _stopDetailsTimer();
    final ok = await _silentSync(generation, refreshDetails: true);
    if (isClosed || generation != _pollGeneration || !isCurrentAccount()) {
      return;
    }
    _socketReconciled = ok && _socketReady;
    if (_socketReconciled && _routeVisible && _appForeground) {
      await _markReadNow();
    }
    _flushComposerTyping(force: true);
    if (isClosed || generation != _pollGeneration) return;
    _syncSyncTimers();
  }

  void _onRealtimeEvent(RealtimeEvent event) {
    if (isClosed || !isCurrentAccount()) return;
    switch (event) {
      case RealtimeRecovered():
        unawaited(_recoverAfterReconnect());
      case RealtimeChatMessage(:final conversationId, :final message):
        if (conversationId != this.conversationId) return;
        _applySocketMessage(message);
      case RealtimeChatRead(
        :final conversationId,
        :final readBy,
        :final readAt,
      ):
        if (conversationId != this.conversationId) return;
        _applySocketRead(readBy: readBy, readAt: readAt);
      case RealtimeChatTyping(
        :final conversationId,
        :final userId,
        :final typing,
      ):
        if (conversationId != this.conversationId) return;
        _applySocketTyping(userId: userId, typing: typing);
      case RealtimeChatMessageDeleted(:final conversationId, :final messageId):
        if (conversationId != this.conversationId) return;
        _applySocketDeleted(messageId);
      default:
        break;
    }
  }

  Future<void> _recoverAfterReconnect() async {
    if (isClosed || !isCurrentAccount()) return;
    _socketReady = realtime?.isReady == true;
    _socketReconciled = false;
    if (!_initialReady) {
      _syncSyncTimers();
      return;
    }
    final generation = ++_pollGeneration;
    _pollTimer?.cancel();
    _pollTimer = null;
    _stopDetailsTimer();
    _syncSyncTimers();
    final ok = await _silentSync(generation, refreshDetails: true);
    if (isClosed || generation != _pollGeneration || !isCurrentAccount()) {
      return;
    }
    _socketReconciled = ok && _socketReady;
    if (_socketReconciled && _routeVisible && _appForeground) {
      await _markReadNow();
    }
    _flushComposerTyping(force: true);
    if (isClosed || generation != _pollGeneration) return;
    _syncSyncTimers();
  }

  void _applySocketMessage(BackendChatMessage backend) {
    if (isClosed || !isCurrentAccount()) return;
    final received = _claimOutbox([chatMessageFromBackend(backend)]);
    final mapped = received.messages.single;
    final before = state.messages;
    final merged = _mergeMessages(
      existing: before,
      incoming: received.messages,
    );
    if (!_sameMessages(before, merged)) {
      emit(
        state.copyWith(
          messages: merged,
          outbox: received.outbox,
          loading: false,
          refreshing: false,
          clearError: true,
        ),
      );
    }
    final isNewIncoming =
        !mapped.isMine &&
        !mapped.deleted &&
        !before.any((prior) => prior.id == mapped.id);
    if (isNewIncoming && _routeVisible && _appForeground) {
      unawaited(_markReadNow());
    }
  }

  void _applySocketRead({required String readBy, required DateTime readAt}) {
    if (isClosed || !isCurrentAccount()) return;
    final me = currentUserId();
    if (me != null && readBy == me) {
      return;
    }
    final readAtUtc = readAt.toUtc();
    if (_peerReadAt != null && readAtUtc.isBefore(_peerReadAt!.toUtc())) {
      return;
    }
    _peerReadAt = readAtUtc;
    final before = state.messages;
    final updated = [
      for (final message in before)
        if (message.isMine &&
            !message.deleted &&
            !message.sentAt.toUtc().isAfter(readAtUtc) &&
            message.deliveryStatus != ChatDeliveryStatus.read)
          message.copyWith(deliveryStatus: ChatDeliveryStatus.read)
        else
          message,
    ];
    if (!_sameMessages(before, updated)) {
      emit(state.copyWith(messages: List.unmodifiable(updated)));
    }
  }

  void _applySocketTyping({required String userId, required bool typing}) {
    if (isClosed || !isCurrentAccount()) return;
    final me = currentUserId();
    if (me != null && userId == me) return;
    _peerTypingTimer?.cancel();
    _peerTypingTimer = null;
    if (!typing) {
      _clearPeerTyping();
      return;
    }
    if (!state.peerTyping) {
      emit(state.copyWith(peerTyping: true));
    }
    _peerTypingTimer = Timer(peerTypingTimeout, _clearPeerTyping);
  }

  void _clearPeerTyping() {
    _peerTypingTimer?.cancel();
    _peerTypingTimer = null;
    if (!isClosed && state.peerTyping) {
      emit(state.copyWith(peerTyping: false));
    }
  }

  void _rememberLocalDelete(String messageId) {
    _locallyDeleted.add(messageId);
  }

  void _applySocketDeleted(String messageId) {
    if (isClosed || !isCurrentAccount()) return;
    _rememberLocalDelete(messageId);
    final before = state.messages;
    final known = before.any((message) => message.id == messageId);
    if (!known) {
      return;
    }
    final updated = [
      for (final message in before)
        message.id == messageId
            ? _applyLocalDelete(message.copyWith(deleted: true))
            : message,
    ];
    if (!_sameMessages(before, updated)) {
      emit(state.copyWith(messages: List.unmodifiable(updated)));
    }
  }

  void _syncSyncTimers() {
    if (!_isActive) {
      _stopPolling(invalidateInFlight: true);
      _stopDetailsTimer();
      return;
    }
    final live = _socketReady && _socketReconciled;
    if (live) {
      _stopPolling();
      _maybeStartDetailsTimer();
    } else {
      _stopDetailsTimer();
      _maybeStartPolling();
    }
  }

  bool get canSend =>
      !isClosed && state.canSend && !state.blocked && isCurrentAccount();

  ChatMessage? get latestMessage {
    for (var i = state.messages.length - 1; i >= 0; i--) {
      if (!state.messages[i].deleted) return state.messages[i];
    }
    return null;
  }

  void showEmoji(bool visible) {
    if (isClosed) return;
    emit(state.copyWith(emojiVisible: visible, error: state.error));
  }

  void pickingAttachment(bool busy) {
    if (isClosed) return;
    emit(state.copyWith(pickingAttachment: busy, error: state.error));
  }

  Future<void> load() => _open(replace: true, keepExisting: false);

  Future<void> refresh() => _open(replace: true, keepExisting: true);

  void setLifecycle({required bool visible, required bool foreground}) {
    final wasActive = _isActive;
    _routeVisible = visible;
    _appForeground = foreground;
    if (!_routeVisible) {
      setComposerTyping(false);
      _clearPeerTyping();
    }
    if (!_isActive) {
      _stopPolling(invalidateInFlight: true);
      _stopDetailsTimer();
      return;
    }
    if (!wasActive) {
      unawaited(_resumeActive());
    } else {
      _syncSyncTimers();
    }
  }

  void setComposerTyping(bool typing) {
    if (!isCurrentAccount()) return;
    _composerTyping = typing;
    if (!typing) {
      _typingHeartbeat?.cancel();
      _typingHeartbeat = null;
      realtime?.sendTyping(conversationId: conversationId, typing: false);
      return;
    }
    _flushComposerTyping();
    _typingHeartbeat ??= Timer.periodic(const Duration(seconds: 2), (_) {
      if (isClosed || !_composerTyping || !isCurrentAccount()) {
        _typingHeartbeat?.cancel();
        _typingHeartbeat = null;
        return;
      }
      _flushComposerTyping();
    });
  }

  void _flushComposerTyping({bool force = false}) {
    if (!_composerTyping || !isCurrentAccount()) return;
    realtime?.sendTyping(
      conversationId: conversationId,
      typing: true,
      force: force,
    );
  }

  Future<void> reconcileSilently({bool refreshDetails = true}) async {
    if (isClosed || !_initialReady || !isCurrentAccount()) return;
    await _silentSync(_pollGeneration, refreshDetails: refreshDetails);
  }

  @override
  Future<void> close() async {
    _stopPolling(invalidateInFlight: true);
    _stopDetailsTimer();
    _peerTypingTimer?.cancel();
    _peerTypingTimer = null;
    _typingHeartbeat?.cancel();
    _typingHeartbeat = null;
    _composerTyping = false;
    _keepUnsent();
    await _realtimeEvents?.cancel();
    await _realtimeStates?.cancel();
    _realtimeEvents = null;
    _realtimeStates = null;
    if (_socketReady) {
      realtime?.sendTyping(conversationId: conversationId, typing: false);
    }
    return super.close();
  }

  void _stopPolling({bool invalidateInFlight = false}) {
    _pollTimer?.cancel();
    _pollTimer = null;
    if (invalidateInFlight) _pollGeneration++;
  }

  void _stopDetailsTimer() {
    _detailsTimer?.cancel();
    _detailsTimer = null;
  }

  Future<void> _resumeActive() async {
    if (!_routeVisible || !_appForeground || !isCurrentAccount() || isClosed) {
      return;
    }
    final generation = ++_pollGeneration;
    _pollTimer?.cancel();
    _pollTimer = null;
    _stopDetailsTimer();
    if (!_initialReady) return;
    await _silentSync(generation, refreshDetails: true);
    if (isClosed || generation != _pollGeneration) return;
    await _markReadNow();
    if (isClosed || generation != _pollGeneration || !_isActive) return;
    if (_socketReady) {
      _socketReconciled = true;
    }
    _syncSyncTimers();
  }

  void _maybeStartPolling() {
    if (!_shouldMessagePoll) {
      _stopPolling();
      return;
    }
    if (_pollTimer != null || _silentInFlight != null) return;
    _scheduleNextPoll(_pollGeneration);
  }

  void _maybeStartDetailsTimer() {
    if (!_shouldDetailsPoll || !_socketReady || !_socketReconciled) {
      _stopDetailsTimer();
      return;
    }
    if (_detailsTimer != null) return;
    _scheduleNextDetails(_pollGeneration);
  }

  Duration _backoffDelay() {
    if (_pollFailures <= 0) return pollInterval;
    final shift = math.min(_pollFailures, 4);
    return pollInterval * (1 << (shift - 1));
  }

  void _scheduleNextPoll(int generation) {
    _pollTimer?.cancel();
    if (isClosed || generation != _pollGeneration || !_shouldMessagePoll) {
      _pollTimer = null;
      return;
    }
    _pollTimer = Timer(_backoffDelay(), () {
      if (isClosed || generation != _pollGeneration) return;
      unawaited(_onPollTick(generation));
    });
  }

  void _scheduleNextDetails(int generation) {
    _detailsTimer?.cancel();
    if (isClosed ||
        generation != _pollGeneration ||
        !_shouldDetailsPoll ||
        !_socketReady ||
        !_socketReconciled) {
      _detailsTimer = null;
      return;
    }
    final elapsed = _lastDetailsAt == null
        ? detailsInterval
        : detailsInterval - DateTime.now().difference(_lastDetailsAt!);
    final delay = elapsed.isNegative ? Duration.zero : elapsed;
    _detailsTimer = Timer(delay, () {
      if (isClosed || generation != _pollGeneration) return;
      unawaited(_onDetailsTick(generation));
    });
  }

  Future<void> _onPollTick(int generation) async {
    if (isClosed || generation != _pollGeneration || !_shouldMessagePoll) {
      return;
    }
    await _silentSync(generation);
    if (isClosed || generation != _pollGeneration) return;
    _scheduleNextPoll(generation);
  }

  Future<void> _onDetailsTick(int generation) async {
    if (isClosed ||
        generation != _pollGeneration ||
        !_shouldDetailsPoll ||
        !_socketReady ||
        !_socketReconciled) {
      return;
    }
    try {
      await _refreshPermissions(silent: true);
      _lastDetailsAt = DateTime.now();
    } catch (_) {}
    if (isClosed || generation != _pollGeneration) return;
    _scheduleNextDetails(generation);
  }

  Future<bool> _silentSync(int generation, {bool refreshDetails = false}) {
    if (_silentInFlight != null && _silentInFlightGeneration == generation) {
      return _silentInFlight!;
    }
    late final Future<bool> future;
    future = _runSilentSync(generation, refreshDetails: refreshDetails)
        .whenComplete(() {
          if (identical(_silentInFlight, future)) {
            _silentInFlight = null;
            _silentInFlightGeneration = null;
          }
        });
    _silentInFlight = future;
    _silentInFlightGeneration = generation;
    return future;
  }

  Future<bool> _runSilentSync(
    int generation, {
    required bool refreshDetails,
  }) async {
    if (isClosed ||
        generation != _pollGeneration ||
        !_initialReady ||
        !isCurrentAccount()) {
      return false;
    }

    final before = state.messages;
    try {
      final dueDetails =
          refreshDetails ||
          _lastDetailsAt == null ||
          DateTime.now().difference(_lastDetailsAt!) >= detailsInterval;
      if (dueDetails) {
        await _refreshPermissions(silent: true);
        _lastDetailsAt = DateTime.now();
        if (isClosed || generation != _pollGeneration || !isCurrentAccount()) {
          return false;
        }
      }

      final fill = await _fetchLatestWithGapFill(before);
      if (isClosed || generation != _pollGeneration || !isCurrentAccount()) {
        return false;
      }

      final received = _claimOutbox(fill.messages);
      final merged = _mergeMessages(
        existing: state.messages,
        incoming: received.messages,
      );
      if (!_sameMessages(before, merged)) {
        emit(
          state.copyWith(
            messages: merged,
            outbox: received.outbox,
            loading: false,
            refreshing: false,
            clearError: true,
          ),
        );
      }

      final hadNewIncoming = merged.any(
        (message) =>
            !message.isMine &&
            !message.deleted &&
            !before.any((prior) => prior.id == message.id),
      );
      if (hadNewIncoming && _routeVisible && _appForeground) {
        await _markReadNow();
      }

      _pollFailures = 0;
      return fill.complete;
    } on DioException catch (error) {
      if (isClosed || generation != _pollGeneration) return false;
      _pollFailures++;
      final status = error.response?.statusCode;
      if (status == 401) return false;
      if (status == 403 || status == 409 || status == 422) {
        await _refreshPermissions(silent: true);
      }
      return false;
    } catch (_) {
      if (isClosed || generation != _pollGeneration) return false;
      _pollFailures++;
      return false;
    }
  }

  Future<({List<ChatMessage> messages, bool complete})> _fetchLatestWithGapFill(
    List<ChatMessage> existing,
  ) async {
    final knownIds = {for (final message in existing) message.id};
    final page = await repository.listMessages(
      conversationId,
      limit: _pageSize,
    );
    final collected = <BackendChatMessage>[...page.items];
    var overlaps = page.items.any((item) => knownIds.contains(item.id));
    var cursor = page.nextBefore;
    var hasMore = page.hasMore;
    var pages = 0;

    final resume = _gapResumeBefore;
    if (resume != null && ProfileCategory.isBackendId(resume)) {
      cursor = resume;
      hasMore = true;
      overlaps = false;
    }

    while (!overlaps &&
        knownIds.isNotEmpty &&
        hasMore &&
        cursor != null &&
        pages < ChatSync.maxGapPages) {
      pages++;
      final older = await repository.listMessages(
        conversationId,
        before: cursor,
        limit: _pageSize,
      );
      collected.addAll(older.items);
      overlaps = older.items.any((item) => knownIds.contains(item.id));
      cursor = older.nextBefore;
      hasMore = older.hasMore;
    }

    final hitPageCapWithoutOverlap =
        knownIds.isNotEmpty &&
        !overlaps &&
        hasMore &&
        cursor != null &&
        pages >= ChatSync.maxGapPages;

    _gapResumeBefore = hitPageCapWithoutOverlap ? cursor : null;

    return (
      messages: chronologicalMessagesFromBackend(collected),
      complete: !hitPageCapWithoutOverlap,
    );
  }

  bool _sameMessages(List<ChatMessage> a, List<ChatMessage> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id ||
          a[i].deleted != b[i].deleted ||
          a[i].text != b[i].text ||
          a[i].imageUrl != b[i].imageUrl ||
          a[i].deliveryStatus != b[i].deliveryStatus) {
        return false;
      }
    }
    return true;
  }

  Future<void> loadOlder() {
    if (state.loading ||
        state.refreshing ||
        state.loadingMore ||
        !state.hasMore ||
        state.nextBefore == null ||
        !isCurrentAccount()) {
      return Future.value();
    }
    return _loadMoreInFlight ??= _loadOlderMessages().whenComplete(
      () => _loadMoreInFlight = null,
    );
  }

  Future<void> _open({
    required bool replace,
    required bool keepExisting,
  }) async {
    if (isClosed) return;
    if (!isCurrentAccount()) {
      emit(const ConversationState());
      return;
    }
    final revision = ++_loadRevision;
    emit(
      state.copyWith(
        loading: replace && !keepExisting,
        refreshing: replace && keepExisting,
        clearError: true,
        messages: replace && !keepExisting ? const [] : null,
        hasMore: replace && !keepExisting ? false : null,
        clearNextBefore: replace && !keepExisting,
      ),
    );

    try {
      final detail = await repository.getChat(conversationId);
      if (isClosed || revision != _loadRevision || !isCurrentAccount()) return;

      final page = await repository.listMessages(
        conversationId,
        limit: _pageSize,
      );
      if (isClosed || revision != _loadRevision || !isCurrentAccount()) return;

      final messages = _mergeMessages(
        existing: replace ? const [] : state.messages,
        incoming: chronologicalMessagesFromBackend(page.items),
      );

      emit(
        state.copyWith(
          messages: messages,
          loading: false,
          refreshing: false,
          blocked: detail.iBlocked,
          canSend: detail.canSend,
          cannotSendReason: detail.cannotSendReason,
          clearCannotSendReason: detail.cannotSendReason == null,
          peerUserId: detail.user.id,
          warnings: detail.warnings,
          hasMore: page.hasMore,
          nextBefore: page.nextBefore,
          clearNextBefore: page.nextBefore == null,
          clearError: true,
        ),
      );
      _initialReady = true;
      _lastDetailsAt = DateTime.now();
      _pollFailures = 0;
      _socketReady = realtime?.isReady == true;
      if (_socketReady) {
        _socketReconciled = true;
      }

      if (_routeVisible && _appForeground) {
        unawaited(_markReadNow());
      }
      _syncSyncTimers();
    } catch (_) {
      if (isClosed || revision != _loadRevision) return;
      emit(
        state.copyWith(
          loading: false,
          refreshing: false,
          error: ChatStrings.messagesLoadFailed,
        ),
      );
    }
  }

  Future<void> _loadOlderMessages() async {
    if (isClosed || !isCurrentAccount()) return;
    final cursor = state.nextBefore;
    if (cursor == null) return;
    final revision = _loadRevision;
    emit(state.copyWith(loadingMore: true, clearError: true));
    try {
      final page = await repository.listMessages(
        conversationId,
        before: cursor,
        limit: _pageSize,
      );
      if (isClosed || revision != _loadRevision || !isCurrentAccount()) return;

      final older = chronologicalMessagesFromBackend(page.items);
      final merged = _mergeMessages(existing: state.messages, incoming: older);
      emit(
        state.copyWith(
          messages: merged,
          loadingMore: false,
          hasMore: page.hasMore,
          nextBefore: page.nextBefore,
          clearNextBefore: page.nextBefore == null,
          clearError: true,
        ),
      );
    } catch (_) {
      if (isClosed || revision != _loadRevision) return;
      emit(
        state.copyWith(
          loadingMore: false,
          error: ChatStrings.messagesLoadFailed,
        ),
      );
    }
  }

  Future<void> _markReadNow() async {
    if (isClosed ||
        !isCurrentAccount() ||
        !_routeVisible ||
        !_appForeground ||
        _markingRead) {
      return;
    }
    _markingRead = true;
    try {
      await repository.markRead(conversationId);
      if (isClosed || !isCurrentAccount()) return;
      if (!state.markedRead) {
        emit(state.copyWith(markedRead: true));
      }
      onMarkedRead?.call();
    } catch (_) {
    } finally {
      _markingRead = false;
    }
  }

  /// Shows the message at once and sends it in the background. Returns false,
  /// changing nothing, when it cannot be sent at all.
  bool sendMessage(String text) {
    final body = text.trim();
    if (!canSend || body.isEmpty) return false;
    final target = state.replyTo;
    final message = target == null
        ? body
        : ChatQuote(
            kind: ChatQuoteKind.reply,
            text: target.quoteSummary,
            ofSender: target.isMine,
            body: body,
          ).encode();
    if (message.length > ChatQuote.maxMessageLength) {
      emit(state.copyWith(clearError: true));
      emit(state.copyWith(error: ChatStrings.messageTooLong));
      return false;
    }
    setComposerTyping(false);
    emit(state.copyWith(clearReplyTo: true, clearError: true));
    _enqueue(_localMessage(text: message));
    return true;
  }

  void sendLocation(ChatLocation location) {
    if (!canSend || !location.isValid) return;
    emit(state.copyWith(clearError: true));
    _enqueue(_localMessage(text: location.toText(), location: location));
  }

  Future<ChatMessage?> sendVoice(String path, Duration duration) async {
    if (!isClosed) {
      emit(state.copyWith(clearError: true));
      emit(state.copyWith(error: ChatStrings.voiceUnsupported));
    }
    return null;
  }

  Future<void> sendAttachments(List<GalleryAttachment> selected) async {
    final store = mediaStore;
    if (!canSend || selected.isEmpty || store == null || state.sendingMedia) {
      return;
    }
    emit(state.copyWith(sendingMedia: true, clearError: true));
    try {
      final prepared = await store.prepare(selected);
      _preparedPhotos.addAll(prepared);
      if (isClosed || !isCurrentAccount()) {
        unawaited(_discard(prepared));
        return;
      }
      final photos = [
        for (final file in prepared)
          if (file.type == ChatAttachmentType.image) file,
      ];
      emit(
        state.copyWith(
          sendingMedia: false,
          error: photos.length == prepared.length
              ? null
              : ChatStrings.unsupportedAttachment,
        ),
      );
      for (final photo in photos) {
        _enqueue(
          _localMessage(attachment: photo, type: BackendChatMessageType.image),
        );
      }
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(sendingMedia: false, error: AppStrings.mediaSendFailed),
      );
    }
  }

  void retry(String id) {
    final message = _queued(id);
    if (message == null ||
        message.deliveryStatus != ChatDeliveryStatus.failed ||
        !canSend) {
      return;
    }
    emit(state.copyWith(outbox: _outboxWithout(id), clearError: true));
    _enqueue(message.copyWith(deliveryStatus: ChatDeliveryStatus.sending));
  }

  void replyTo(ChatMessage message) {
    if (!canSend || !message.isOnServer) return;
    emit(state.copyWith(replyTo: message));
  }

  void cancelReply() => emit(state.copyWith(clearReplyTo: true));

  /// Puts [emoji] on [target], or takes the reaction back when null.
  void react(ChatMessage target, String? emoji) {
    if (!canSend || !target.isOnServer) return;
    final reaction = ChatQuote(
      kind: ChatQuoteKind.reaction,
      text: target.quoteSummary,
      ofSender: target.isMine,
      body: emoji ?? ChatQuote.removedReaction,
    );
    emit(
      state.copyWith(
        pendingReactions: {...state.pendingReactions, target.id: emoji},
        clearError: true,
      ),
    );
    _sendQueue = _sendQueue.then(
      (_) => _deliverReaction(target.id, emoji, reaction.encode()),
    );
  }

  Future<void> _deliverReaction(
    String targetId,
    String? emoji,
    String text,
  ) async {
    List<ChatMessage>? confirmed;
    try {
      final sent = await repository.sendMessage(conversationId, text: text);
      confirmed = [chatMessageFromBackend(sent)];
    } catch (_) {
      // The reaction is put back as it was below.
    }
    if (isClosed || !isCurrentAccount()) return;
    final pending = {...state.pendingReactions};
    if (pending[targetId] == emoji) pending.remove(targetId);
    emit(
      state.copyWith(
        messages: confirmed == null
            ? null
            : _mergeMessages(existing: state.messages, incoming: confirmed),
        pendingReactions: pending,
        error: confirmed == null ? ChatStrings.reactionFailed : null,
      ),
    );
  }

  /// Sends a copy of [message] to another chat.
  Future<bool> forward(ChatMessage message, String toConversationId) async {
    try {
      await repository.sendMessage(
        toConversationId,
        text: message.body,
        imageUrl: message.imageUrl,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  ChatMessage _localMessage({
    String text = '',
    String type = BackendChatMessageType.text,
    ChatAttachment? attachment,
    ChatLocation? location,
  }) => ChatMessage(
    id: 'local-${identityHashCode(this)}-${_localIds++}',
    conversationId: conversationId,
    text: text,
    sentAt: DateTime.now(),
    isMine: true,
    deliveryStatus: ChatDeliveryStatus.sending,
    attachment: attachment,
    location: location,
    type: type,
  );

  ChatMessage? _queued(String id) =>
      state.outbox.where((message) => message.id == id).firstOrNull;

  List<ChatMessage> _outboxWithout(String id) => List.unmodifiable([
    for (final message in state.outbox)
      if (message.id != id) message,
  ]);

  void _enqueue(ChatMessage message) {
    emit(state.copyWith(outbox: List.unmodifiable([...state.outbox, message])));
    _sendQueue = _sendQueue.then((_) => _deliver(message));
  }

  Future<void> _deliver(ChatMessage message) async {
    if (!isCurrentAccount() || _queued(message.id) == null) return;
    final photo = message.attachment;
    try {
      final sent = photo == null
          ? await repository.sendMessage(conversationId, text: message.text)
          : await repository.sendImageMessage(conversationId, File(photo.path));
      if (isClosed || !isCurrentAccount()) return;
      emit(
        state.copyWith(
          messages: _mergeMessages(
            existing: state.messages,
            incoming: [
              chatMessageFromBackend(sent).copyWith(attachment: photo),
            ],
          ),
          outbox: _outboxWithout(message.id),
        ),
      );
    } catch (error) {
      if (!isCurrentAccount()) return;
      if (isClosed) {
        _keepFailed(message);
        return;
      }
      if (error is DioException) await _reconcileSendRestriction(error);
      // The server may have kept a message whose answer was lost.
      if (isClosed || _queued(message.id) == null) return;
      emit(
        state.copyWith(
          outbox: List.unmodifiable([
            for (final queued in state.outbox)
              queued.id == message.id
                  ? queued.copyWith(deliveryStatus: ChatDeliveryStatus.failed)
                  : queued,
          ]),
          error: state.canSend
              ? ChatStrings.sendFailed
              : state.restrictionLabel,
        ),
      );
    }
  }

  /// Pairs new messages of the server with the copies of them still waiting in
  /// the outbox, which would otherwise show twice.
  ({List<ChatMessage> messages, List<ChatMessage> outbox}) _claimOutbox(
    List<ChatMessage> incoming,
  ) {
    final outbox = [...state.outbox];
    if (outbox.isEmpty) return (messages: incoming, outbox: state.outbox);
    final known = {for (final message in state.messages) message.id};
    ChatMessage claim(ChatMessage message) {
      if (!message.isMine || known.contains(message.id)) return message;
      final index = outbox.indexWhere(
        (queued) =>
            queued.deliveryStatus == ChatDeliveryStatus.sending &&
            (queued.attachment == null
                ? queued.text == message.text
                : message.hasImage),
      );
      if (index < 0) return message;
      return message.copyWith(attachment: outbox.removeAt(index).attachment);
    }

    final messages = [for (final message in incoming) claim(message)];
    return (messages: messages, outbox: List.unmodifiable(outbox));
  }

  void _keepFailed(ChatMessage message) {
    (_unsent[_unsentKey] ??= []).add(
      message.copyWith(deliveryStatus: ChatDeliveryStatus.failed),
    );
  }

  /// Runs when the chat is left: what is still being sent goes on, and what
  /// failed waits for the next visit.
  void _keepUnsent() {
    for (final message in state.outbox) {
      if (message.deliveryStatus == ChatDeliveryStatus.failed) {
        _keepFailed(message);
      }
    }
    final key = _unsentKey;
    unawaited(
      _sendQueue.then((_) {
        final kept = {
          for (final message in _unsent[key] ?? const <ChatMessage>[])
            message.attachment?.path,
        };
        return _discard([
          for (final photo in _preparedPhotos)
            if (!kept.contains(photo.path)) photo,
        ]);
      }),
    );
  }

  Future<void> _discard(List<ChatAttachment> photos) async {
    try {
      await mediaStore?.discard(photos);
    } catch (_) {
      // Temporary files, which the system clears as well.
    }
  }

  List<ChatMessage> _mergeMessages({
    required List<ChatMessage> existing,
    required List<ChatMessage> incoming,
  }) {
    final byId = <String, ChatMessage>{
      for (final message in existing) message.id: _applyLocalDelete(message),
    };
    for (final message in incoming) {
      var next = _applyLocalDelete(message);
      final prior = byId[next.id];
      if (!next.deleted && next.attachment == null) {
        // Keeps showing the photo of this phone instead of downloading it.
        next = next.copyWith(attachment: prior?.attachment);
      }
      if (prior != null && prior.deleted && !next.deleted) {
        byId[next.id] = prior;
        continue;
      }
      if (prior != null &&
          prior.deliveryStatus == ChatDeliveryStatus.read &&
          next.deliveryStatus == ChatDeliveryStatus.sent) {
        byId[next.id] = next.copyWith(deliveryStatus: ChatDeliveryStatus.read);
      } else {
        byId[next.id] = next;
      }
    }
    if (_peerReadAt != null) {
      final readAtUtc = _peerReadAt!.toUtc();
      for (final entry in byId.entries.toList()) {
        final message = entry.value;
        if (message.isMine &&
            !message.deleted &&
            !message.sentAt.toUtc().isAfter(readAtUtc) &&
            message.deliveryStatus != ChatDeliveryStatus.read) {
          byId[entry.key] = message.copyWith(
            deliveryStatus: ChatDeliveryStatus.read,
          );
        }
      }
    }
    final ordered = byId.values.toList()
      ..sort((a, b) {
        final byTime = a.sentAt.compareTo(b.sentAt);
        if (byTime != 0) return byTime;
        return a.id.compareTo(b.id);
      });
    return List.unmodifiable(ordered);
  }

  ChatMessage _applyLocalDelete(ChatMessage message) {
    if (!_locallyDeleted.contains(message.id) && !message.deleted) {
      return message;
    }
    _rememberLocalDelete(message.id);
    if (message.deleted &&
        message.text.isEmpty &&
        message.imageUrl == null &&
        message.attachment == null) {
      return message;
    }
    return message.copyWith(
      deleted: true,
      text: '',
      clearImageUrl: true,
      clearAttachment: true,
    );
  }

  void startSelection([String? id]) {
    if (state.visibleMessages.isEmpty) return;
    emit(state.copyWith(selectionMode: true, selected: id == null ? {} : {id}));
  }

  void toggleSelection(String id) {
    if (!state.visibleMessages.any((message) => message.id == id)) return;
    final selected = {...state.selected};
    if (!selected.add(id)) selected.remove(id);
    emit(
      state.copyWith(selectionMode: true, selected: Set.unmodifiable(selected)),
    );
  }

  void selectAll() => emit(
    state.copyWith(
      selectionMode: true,
      selected: Set.unmodifiable(
        state.visibleMessages
            .where((message) => !message.isReaction)
            .map((message) => message.id),
      ),
    ),
  );

  void cancelSelection() =>
      emit(state.copyWith(selectionMode: false, selected: {}));

  /// Deletes the account's own messages for everyone, and others' messages on
  /// this phone only.
  Future<void> delete(Set<String> ids) async {
    if (ids.isEmpty || !isCurrentAccount()) return;
    final gone = <String>{};
    final others = <String>{};
    var failed = false;
    for (final message in state.messages) {
      if (!ids.contains(message.id) || message.deleted) continue;
      if (!message.isMine) {
        others.add(message.id);
        continue;
      }
      try {
        await repository.deleteMessage(conversationId, message.id);
        if (!isCurrentAccount()) return;
        gone.add(message.id);
      } catch (_) {
        failed = true;
      }
    }
    if (others.isNotEmpty) {
      try {
        await hidden?.hide(others);
        gone.addAll(others);
      } catch (_) {
        failed = true;
      }
    }
    if (isClosed) return;
    gone.forEach(_rememberLocalDelete);
    emit(state.copyWith(clearError: true));
    emit(
      state.copyWith(
        messages: List.unmodifiable(state.messages.map(_applyLocalDelete)),
        outbox: List.unmodifiable([
          for (final message in state.outbox)
            if (!ids.contains(message.id) ||
                message.deliveryStatus == ChatDeliveryStatus.sending)
              message,
        ]),
        clearReplyTo: gone.contains(state.replyTo?.id),
        error: failed ? ChatStrings.deleteFailed : null,
      ),
    );
  }

  Future<void> clearMessages() async {
    if (!isClosed) {
      emit(state.copyWith(error: ChatStrings.clearUnavailable));
    }
  }

  Future<void> setBlocked(bool blocked) async {
    final peerId = state.peerUserId;
    final profiles = this.profiles;
    final me = currentUserId();
    if (peerId == null ||
        profiles == null ||
        me == null ||
        me.isEmpty ||
        !isCurrentAccount()) {
      if (!isClosed) {
        emit(state.copyWith(error: ChatStrings.sendFailed));
      }
      return;
    }

    try {
      if (blocked) {
        await profiles.block(
          peerId,
          currentUserId: me,
          isCurrentAccount: isCurrentAccount,
        );
      } else {
        await profiles.unblock(peerId, isCurrentAccount: isCurrentAccount);
      }
      if (isClosed || !isCurrentAccount()) return;
      await _refreshPermissions();
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(error: ChatStrings.sendFailed));
      }
    }
  }

  Future<void> _refreshPermissions({bool silent = false}) async {
    if (isClosed || !isCurrentAccount()) return;
    try {
      final detail = await repository.getChat(conversationId);
      if (isClosed || !isCurrentAccount()) return;
      final unchanged =
          state.blocked == detail.iBlocked &&
          state.canSend == detail.canSend &&
          state.cannotSendReason == detail.cannotSendReason &&
          state.peerUserId == detail.user.id &&
          _sameWarnings(state.warnings, detail.warnings);
      if (unchanged && silent) return;
      emit(
        state.copyWith(
          blocked: detail.iBlocked,
          canSend: detail.canSend,
          cannotSendReason: detail.cannotSendReason,
          clearCannotSendReason: detail.cannotSendReason == null,
          peerUserId: detail.user.id,
          warnings: detail.warnings,
          selected: silent ? state.selected : {},
          selectionMode: silent ? state.selectionMode : false,
          clearError: true,
        ),
      );
    } catch (_) {}
  }

  bool _sameWarnings(List<BackendChatWarning> a, List<BackendChatWarning> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].message != b[i].message) return false;
    }
    return true;
  }

  Future<void> _reconcileSendRestriction(DioException error) async {
    final status = error.response?.statusCode;
    if (status == 403 || status == 409 || status == 422) {
      await _refreshPermissions();
    }
  }
}
