import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:hywork/core/localization/strings/work_timer_strings.dart';

/// A stopwatch time whose digits all take the same width, so that it stands
/// still while it runs.
class WorkTimerDigits extends StatelessWidget {
  const WorkTimerDigits(this.time, {super.key, required this.style});

  final Duration time;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(this.style);
    final scaler = MediaQuery.textScalerOf(context);
    final width = _digitWidth(style, scaler);
    final text = WorkTimerStrings.clock(time);
    return Semantics(
      label: WorkTimerStrings.words(time),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          for (final character in text.split(''))
            character == ':'
                ? Text(character, style: style)
                : SizedBox(
                    width: width,
                    child: OverflowBox(
                      fit: OverflowBoxFit.deferToChild,
                      minWidth: 0,
                      maxWidth: double.infinity,
                      child: Text(character, maxLines: 1, style: style),
                    ),
                  ),
        ],
      ),
    );
  }

  /// A little less than the widest digit, which has room to spare at its sides;
  /// otherwise the narrow ones stand too far apart.
  static double _digitWidth(TextStyle style, TextScaler scaler) {
    var width = 0.0;
    for (var digit = 0; digit < 10; digit++) {
      final painter = TextPainter(
        text: TextSpan(text: '$digit', style: style),
        textScaler: scaler,
        textDirection: TextDirection.ltr,
      )..layout();
      width = math.max(width, painter.width);
      painter.dispose();
    }
    return width * .88;
  }
}
