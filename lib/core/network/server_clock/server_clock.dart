import 'dart:io';

import 'package:dio/dio.dart';

/// The server's time, worked out from the date on its answers, so that two
/// phones whose own clocks differ still agree on it.
class ServerClock {
  ServerClock();

  static final instance = ServerClock();

  /// How far ahead of the phone the server can be, at least and at most. Each
  /// answer narrows this down.
  Duration? _low, _high;

  Duration get offset {
    final low = _low, high = _high;
    return low == null || high == null ? Duration.zero : (low + high) ~/ 2;
  }

  DateTime now() => DateTime.now().toUtc().add(offset);

  /// [date] is the answer's date header, in whole seconds. The server wrote it
  /// some time between [sent] and [received] on the phone's clock.
  void learn(String? date, DateTime sent, DateTime received) {
    if (date == null || received.isBefore(sent)) return;
    final DateTime server;
    try {
      server = HttpDate.parse(date);
    } catch (_) {
      return;
    }
    final low = server.difference(received);
    final high = server.add(const Duration(seconds: 1)).difference(sent);
    final newLow = _low == null || low > _low! ? low : _low!;
    final newHigh = _high == null || high < _high! ? high : _high!;
    // Nothing in common with the earlier answers: the phone's clock was set.
    final moved = newLow > newHigh;
    _low = moved ? low : newLow;
    _high = moved ? high : newHigh;
  }
}

/// Lets [clock] learn from every answer.
class ServerClockInterceptor extends Interceptor {
  ServerClockInterceptor(this.clock);

  final ServerClock clock;

  static const _sentAt = 'serverClockSentAt';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_sentAt] = DateTime.now().toUtc();
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _learn(response);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _learn(err.response);
    handler.next(err);
  }

  void _learn(Response<dynamic>? response) {
    final sent = response?.requestOptions.extra[_sentAt];
    if (sent is DateTime) {
      clock.learn(
        response!.headers.value(HttpHeaders.dateHeader),
        sent,
        DateTime.now().toUtc(),
      );
    }
  }
}
