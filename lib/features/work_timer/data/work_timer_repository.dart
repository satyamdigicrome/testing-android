import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hywork/core/network/realtime/realtime_events.dart';
import 'package:hywork/core/network/realtime/realtime_socket_client.dart';
import 'package:hywork/core/network/server_clock/server_clock.dart';
import 'package:hywork/features/chat/data/api_chats_repository.dart';
import 'package:path/path.dart' as p;

import '../domain/work_timer.dart';
import '../domain/work_timer_message.dart';

/// A job this account's provider runs a timer for.
class WorkJob {
  const WorkJob({
    required this.orderId,
    required this.orderNumber,
    required this.customerId,
    required this.timer,
    this.sent = false,
    this.unreachable = false,
  });

  final String orderId, orderNumber, customerId;
  final WorkTimer timer;

  /// Whether the customer's phone can already show this state of the timer.
  final bool sent;

  /// The customer cannot be written to, for example after blocking.
  final bool unreachable;

  WorkTimerMessage get message =>
      WorkTimerMessage(orderNumber: orderNumber, timer: timer);

  WorkJob copyWith({bool? sent, bool? unreachable}) => WorkJob(
    orderId: orderId,
    orderNumber: orderNumber,
    customerId: customerId,
    timer: timer,
    sent: sent ?? this.sent,
    unreachable: unreachable ?? this.unreachable,
  );

  Map<String, dynamic> _toJson() => {
    'order': orderId,
    'number': orderNumber,
    'customer': customerId,
    'timer': timer.code,
    'sent': sent,
    'unreachable': unreachable,
  };

  static WorkJob? _fromJson(Object? json) {
    if (json is! Map) return null;
    final order = json['order'], number = json['number'];
    final customer = json['customer'], code = json['timer'];
    final timer = code is String ? WorkTimer.fromCode(code) : null;
    if (order is! String ||
        number is! String ||
        customer is! String ||
        timer == null) {
      return null;
    }
    return WorkJob(
      orderId: order,
      orderNumber: number,
      customerId: customer,
      timer: timer,
      sent: json['sent'] == true,
      unreachable: json['unreachable'] == true,
    );
  }
}

/// Keeps the provider's timers on the phone and carries them to the customers.
///
/// A timer is saved before it is sent, and sent again until that works, so it
/// survives a closed app and a workplace without internet.
class WorkTimerRepository {
  WorkTimerRepository(
    this._chats, {
    this._realtime,
    required this._directory,
    DateTime Function()? now,
    this.retryAfter = const Duration(seconds: 20),
  }) : now = now ?? ServerClock.instance.now {
    ready = _load();
    _recovered = _realtime?.events.listen((event) {
      if (event is RealtimeRecovered || event is RealtimeReady) _send();
    });
  }

  final ApiChatsRepository _chats;
  final RealtimeSocketClient? _realtime;
  final Future<Directory> Function() _directory;
  final DateTime Function() now;
  final Duration retryAfter;

  /// The provider's timers by order, once [ready].
  final jobs = ValueNotifier<Map<String, WorkJob>>(const {});
  late final Future<void> ready;

  static const _fileName = 'work_timers.json';
  static const _maxFinished = 50;

  final Map<String, String> _chatIds = {};
  StreamSubscription<RealtimeEvent>? _recovered;
  Future<void> _writing = Future.value();
  Future<void>? _sending;
  Timer? _retry;
  bool _disposed = false;

  Stream<RealtimeEvent> get events =>
      _realtime?.events ?? const Stream<RealtimeEvent>.empty();

  void dispose() {
    _disposed = true;
    _retry?.cancel();
    unawaited(_recovered?.cancel());
    jobs.dispose();
  }

  /// Saves the new state of a job and sends it to the customer.
  void put(WorkJob job) {
    if (_disposed) return;
    _set(job);
    _send();
  }

  /// The invoice of this job is on the server, which is all that is needed
  /// once the customer has been told as well.
  void forget(String orderId) {
    final job = jobs.value[orderId];
    if (_disposed || job == null || !(job.sent || job.unreachable)) return;
    jobs.value = Map.unmodifiable({...jobs.value}..remove(orderId));
    _save();
  }

  /// The latest state of a job in the chat with [peerId]: sent by this account
  /// if [mine], and otherwise by the other person.
  Future<WorkTimer?> fetch({
    required String peerId,
    required String orderNumber,
    required DateTime since,
    required bool mine,
  }) async {
    final chatId = _chatIds[peerId] ?? await _findChat(peerId);
    if (chatId == null) return null;
    _chatIds[peerId] = chatId;
    WorkTimer? latest;
    String? before;
    for (var page = 0; page < 5; page++) {
      final messages = await _chats.listMessages(
        chatId,
        before: before,
        limit: 100,
      );
      for (final message in messages.items) {
        if (message.deleted || message.isMine != mine) continue;
        final update = WorkTimerMessage.fromText(message.text ?? '');
        if (update != null &&
            update.isFor(orderNumber) &&
            (latest == null || update.timer.isAheadOf(latest))) {
          latest = update.timer;
        }
      }
      before = messages.nextBefore;
      if (latest != null ||
          before == null ||
          !messages.hasMore ||
          messages.items.isEmpty ||
          messages.items.last.createdAt.isBefore(since)) {
        break;
      }
    }
    return latest;
  }

  /// Looks for the chat without starting one.
  Future<String?> _findChat(String peerId) async {
    const limit = 50;
    for (var page = 1; page <= 4; page++) {
      final chats = await _chats.list(page: page, limit: limit);
      for (final chat in chats.items) {
        if (chat.user.id == peerId) return chat.id;
      }
      if (chats.items.isEmpty || page * limit >= chats.total) return null;
    }
    return null;
  }

  void _set(WorkJob job) {
    jobs.value = Map.unmodifiable({...jobs.value, job.orderId: job});
    _save();
  }

  void _send() {
    if (_disposed || _sending != null) return;
    _retry?.cancel();
    _sending = _sendAll().whenComplete(() => _sending = null);
  }

  Future<void> _sendAll() async {
    await ready;
    while (!_disposed) {
      final job = jobs.value.values
          .where((job) => !job.sent && !job.unreachable)
          .firstOrNull;
      if (job == null) return;
      final known = _chatIds[job.customerId];
      try {
        final chatId = known ?? (await _chats.openChat(job.customerId)).id;
        _chatIds[job.customerId] = chatId;
        await _chats.sendMessage(chatId, text: job.message.toText());
        _mark(job, job.copyWith(sent: true));
      } catch (error) {
        final status = error is DioException
            ? error.response?.statusCode
            : null;
        if (status == 404 && known != null) {
          // The chat was deleted; the next try starts a new one.
          _chatIds.remove(job.customerId);
          continue;
        }
        if (status == 403 || status == 404) {
          _mark(job, job.copyWith(unreachable: true));
          continue;
        }
        if (!_disposed) _retry = Timer(retryAfter, _send);
        return;
      }
    }
  }

  /// Records how sending [job] went, unless its timer has changed since.
  void _mark(WorkJob job, WorkJob result) {
    if (!_disposed && jobs.value[job.orderId]?.timer == job.timer) _set(result);
  }

  Future<File> _file() async =>
      File(p.join((await _directory()).path, _fileName));

  Future<void> _load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return;
      final saved = jsonDecode(await file.readAsString());
      if (saved is! List || _disposed) return;
      final loaded = [for (final job in saved) ?WorkJob._fromJson(job)];
      jobs.value = Map.unmodifiable({
        for (final job in loaded) job.orderId: job,
        ...jobs.value,
      });
      if (loaded.any((job) => !job.sent && !job.unreachable)) {
        scheduleMicrotask(_send);
      }
    } catch (_) {
      // Without a readable file there are no saved timers.
    }
  }

  /// Writes one after the other, and swaps the finished file in, so that a
  /// timer is never lost to a half-written one.
  void _save() {
    _writing = _writing.then((_) async {
      try {
        await ready;
        final file = await _file();
        final next = File('${file.path}.new');
        await next.writeAsString(jsonEncode(_kept()), flush: true);
        await next.rename(file.path);
      } catch (_) {
        // The timer goes on in memory and in the chat.
      }
    });
  }

  /// All jobs, but only the latest of the finished ones.
  List<Map<String, dynamic>> _kept() {
    final all = jobs.value.values.toList();
    final old = all.where((job) => job.timer.finished && job.sent).toList();
    final extra = old.take(math.max(0, old.length - _maxFinished)).toSet();
    return [
      for (final job in all)
        if (!extra.contains(job)) job._toJson(),
    ];
  }
}
