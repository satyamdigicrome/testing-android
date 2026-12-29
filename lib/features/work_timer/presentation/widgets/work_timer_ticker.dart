import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../domain/work_timer.dart';

/// Builds again at each full second of a running [timer].
class WorkTimerTicker extends StatefulWidget {
  const WorkTimerTicker({
    super.key,
    required this.timer,
    required this.now,
    required this.builder,
  });

  final WorkTimer? timer;
  final DateTime Function() now;
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<WorkTimerTicker> createState() => _WorkTimerTickerState();
}

class _WorkTimerTickerState extends State<WorkTimerTicker> {
  Timer? _next;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(WorkTimerTicker old) {
    super.didUpdateWidget(old);
    _schedule();
  }

  void _schedule() {
    _next?.cancel();
    final timer = widget.timer;
    if (timer == null || !timer.running) return;
    // The timer started on a full second, so its seconds are the clock's.
    final wait = 1000 - widget.now().millisecondsSinceEpoch % 1000;
    _next = Timer(Duration(milliseconds: wait + 5), () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, widget.now());
}
