import 'package:flutter/material.dart';

class HomeEngagementLayout extends StatelessWidget {
  const HomeEngagementLayout({
    super.key,
    required this.rating,
    required this.actions,
  });

  // The website's proportions: its icons have no padding of their own.
  static const starSize = 21.0;
  static const bookmarkSize = 21.0;
  static const commentSize = 21.0;
  static const shareSize = 22.0;
  static const heartSize = 22.0;
  static const bagSize = 22.0;
  final Widget rating;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Row(
    textDirection: TextDirection.ltr,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      rating,
      const SizedBox(width: 12),
      Expanded(
        child: Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            textDirection: TextDirection.rtl,
            spacing: 6,
            children: actions.reversed.toList(),
          ),
        ),
      ),
    ],
  );
}
