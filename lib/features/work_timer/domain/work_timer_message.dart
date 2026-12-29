import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';

import 'work_timer.dart';

/// A job's timer as a text that people can read and the app can read back.
///
/// The server has no timer of its own. The provider's app sends each start,
/// pause, resume and finish as a chat message, which the customer's app shows
/// as the live timer, and keeps the finished one as the note of the order's
/// "work done" step. Each text holds the whole timer, so the latest is enough.
class WorkTimerMessage {
  const WorkTimerMessage({required this.orderNumber, required this.timer});

  final String orderNumber;
  final WorkTimer timer;

  static const mark = '⏱️';
  static const _tag = '#hwt1';
  static final _format = RegExp(
    '^$mark [^\n]+\n(?:[^\n]+\n)*$_tag (\\S+) (\\S+)\$',
  );

  /// The most characters of a chat message and of an order's note.
  static const chatLimit = 2000, noteLimit = 500;

  String get title {
    final number = _number;
    if (timer.finished) return WorkTimerStrings.jobFinished(number);
    if (timer.paused) return WorkTimerStrings.jobPaused(number);
    return timer.spans.isEmpty
        ? WorkTimerStrings.jobStarted(number)
        : WorkTimerStrings.jobResumed(number);
  }

  String get _number => orderNumber.replaceAll(RegExp(r'\s'), '');

  String toText({int limit = chatLimit}) {
    final text = _write(timer);
    return text.length <= limit ? text : _write(timer.compact());
  }

  String _write(WorkTimer timer) => [
    '$mark $title',
    if (timer.finished)
      '${WorkTimerStrings.startTime}: ${WorkTimerStrings.dayAndTime(timer.startedAt)}',
    if (timer.endedAt case final end?)
      '${WorkTimerStrings.endTime}: ${WorkTimerStrings.dayAndTime(end)}',
    if (timer.spans.isNotEmpty)
      '${WorkTimerStrings.workTime}: ${WorkTimerStrings.words(timer.worked(timer.changedAt))}',
    '$_tag $_number ${timer.code}',
  ].join('\n');

  static WorkTimerMessage? fromText(String text) {
    final match = _format.firstMatch(text.trim());
    final timer = match == null ? null : WorkTimer.fromCode(match[2]!);
    return timer == null
        ? null
        : WorkTimerMessage(orderNumber: match![1]!, timer: timer);
  }

  bool isFor(String orderNumber) =>
      _number == orderNumber.replaceAll(RegExp(r'\s'), '');

  /// The finished timer that the provider left on [order].
  static WorkTimer? recordOf(BackendOrderDetail order) {
    for (final entry in order.timeline.reversed) {
      if (entry.by != BackendOrderActor.seller) continue;
      final message = fromText(entry.note ?? '');
      if (message != null &&
          message.timer.finished &&
          message.isFor(order.orderNumber)) {
        return message.timer;
      }
    }
    return null;
  }

  /// Leaves the part for the app out of a message quoted on one line.
  static String quote(String line) => line.split(RegExp(r' #(?=h|…|$)')).first;
}
