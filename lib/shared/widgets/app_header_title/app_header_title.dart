import 'package:flutter/material.dart';

/// App bar title that puts the screen's own buttons at the far left and the
/// title beside the back button on the right.
///
/// Use it as [AppBar.title] with [AppBar.titleSpacing] set to [spacing], and
/// keep only the back button in [AppBar.actions].
class AppHeaderTitle extends StatelessWidget {
  const AppHeaderTitle({super.key, required this.buttons, this.title});

  static const spacing = 4.0;

  /// Laid out from the left edge inwards.
  final List<Widget> buttons;
  final Widget? title;

  @override
  Widget build(BuildContext context) => Row(
    textDirection: TextDirection.ltr,
    children: [
      ...buttons,
      Expanded(
        child: title == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(left: 8, right: 12),
                child: Align(alignment: Alignment.centerRight, child: title),
              ),
      ),
    ],
  );
}
