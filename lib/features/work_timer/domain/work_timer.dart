import 'package:flutter/foundation.dart';

/// The time a provider spends on a job: work and breaks, one after the other.
///
/// It holds times and not a running count, so it stays right while the app is
/// closed. All of it is in whole seconds, so that both phones and the invoice
/// come to the same duration and the same cost.
@immutable
class WorkTimer {
  const WorkTimer._(this.startedAt, this.spans, this.finished);

  WorkTimer.start(DateTime now) : this._(_seconds(now), const [], false);

  final DateTime startedAt;

  /// The spans that are over, in seconds: work, break, work, break…
  final List<int> spans;
  final bool finished;

  bool get running => !finished && spans.length.isEven;
  bool get paused => !finished && spans.length.isOdd;

  /// When it was last started, paused, resumed or finished.
  DateTime get changedAt => startedAt.add(
    Duration(seconds: spans.fold(0, (sum, span) => sum + span)),
  );

  DateTime? get endedAt => finished ? changedAt : null;

  int get breaks => finished ? spans.length ~/ 2 : (spans.length + 1) ~/ 2;

  Duration worked(DateTime now) =>
      Duration(seconds: _sum(0) + (running ? _open(now) : 0));

  Duration onBreak(DateTime now) =>
      Duration(seconds: _sum(1) + (paused ? _open(now) : 0));

  WorkTimer pause(DateTime now) => running ? _close(now) : this;

  WorkTimer resume(DateTime now) => paused ? _close(now) : this;

  /// Work that is finished during a break ended when the break began.
  WorkTimer finish(DateTime now) => finished
      ? this
      : WorkTimer._(startedAt, (running ? _close(now) : this).spans, true);

  WorkTimer _close(DateTime now) =>
      WorkTimer._(startedAt, List.unmodifiable([...spans, _open(now)]), false);

  int _open(DateTime now) {
    final seconds = now.difference(changedAt).inSeconds;
    return seconds < 0 ? 0 : seconds;
  }

  int _sum(int first) {
    var sum = 0;
    for (var i = first; i < spans.length; i += 2) {
      sum += spans[i];
    }
    return sum;
  }

  /// Whether this is a later state of the job than [other].
  bool isAheadOf(WorkTimer other) => finished != other.finished
      ? finished
      : spans.length != other.spans.length
      ? spans.length > other.spans.length
      : startedAt.isAfter(other.startedAt);

  /// The same start, end, work and break times with the breaks put together,
  /// for a job with too many of them to fit in a message.
  WorkTimer compact() {
    if (spans.length < 4) return this;
    final last = spans.length.isOdd ? spans.last : 0;
    return WorkTimer._(startedAt, [
      _sum(0) - last,
      _sum(1),
      if (spans.length.isOdd) last,
    ], finished);
  }

  /// `r`unning, `p`aused or `f`inished, the start in seconds since 1970, and
  /// the spans, all in base 36.
  String get code => [
    finished
        ? 'f'
        : paused
        ? 'p'
        : 'r',
    (startedAt.millisecondsSinceEpoch ~/ 1000).toRadixString(36),
    for (final span in spans) span.toRadixString(36),
  ].join('.');

  static WorkTimer? fromCode(String code) {
    final parts = code.split('.');
    if (parts.length < 2 || !const ['r', 'p', 'f'].contains(parts.first)) {
      return null;
    }
    final numbers = <int>[];
    for (final part in parts.skip(1)) {
      final number = RegExp(r'^[0-9a-z]{1,8}$').hasMatch(part)
          ? int.parse(part, radix: 36)
          : null;
      if (number == null || number > _maxSeconds) return null;
      numbers.add(number);
    }
    final spans = numbers.sublist(1);
    if (spans.length.isEven != (parts.first == 'r')) return null;
    return WorkTimer._(
      DateTime.fromMillisecondsSinceEpoch(numbers.first * 1000, isUtc: true),
      List.unmodifiable(spans),
      parts.first == 'f',
    );
  }

  /// The year 2106, the most a time in seconds can be here.
  static const _maxSeconds = 0xFFFFFFFF;

  static DateTime _seconds(DateTime time) =>
      DateTime.fromMillisecondsSinceEpoch(
        time.millisecondsSinceEpoch ~/ 1000 * 1000,
        isUtc: true,
      );

  @override
  bool operator ==(Object other) => other is WorkTimer && other.code == code;

  @override
  int get hashCode => code.hashCode;
}
