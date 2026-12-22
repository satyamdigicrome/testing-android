import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/post_detail_strings.dart';

/// A count and an icon in a post's action row.
///
/// It has no ripple, highlight or tooltip: the icon itself shows the state.
/// [activeIcon] replaces [icon] while [selected] is true, and, when
/// [activeWhileOpen] is set, until the future returned by [onTap] completes
/// (for example while the comments sheet is open).
class HomeMetric extends StatefulWidget {
  const HomeMetric({
    super.key,
    required this.label,
    required this.count,
    required this.icon,
    this.activeIcon,
    this.onTap,
    this.selected,
    this.activeWhileOpen = false,
  });

  final String label;
  final String count;
  final Widget icon;
  final Widget? activeIcon;
  final FutureOr<void> Function()? onTap;
  final bool? selected;
  final bool activeWhileOpen;

  @override
  State<HomeMetric> createState() => _HomeMetricState();
}

class _HomeMetricState extends State<HomeMetric> {
  bool _open = false;

  void _handleTap() {
    final result = widget.onTap?.call();
    if (!widget.activeWhileOpen || result is! Future) return;
    setState(() => _open = true);
    result.whenComplete(() {
      if (mounted) setState(() => _open = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayedCount = PostDetailStrings.persianDigits(
      AppStrings.persianDigits(widget.count),
    );
    final active = widget.selected == true || _open;
    return Semantics(
      label: widget.label,
      button: widget.onTap != null,
      toggled: widget.selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap == null ? null : _handleTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: 44,
            minWidth: widget.onTap == null ? 0 : 44,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              textDirection: TextDirection.ltr,
              children: [
                Flexible(
                  child: Text(
                    displayedCount,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.labelEmphasis,
                    textAlign: TextAlign.right,
                  ),
                ),
                const SizedBox(width: 3),
                active ? widget.activeIcon ?? widget.icon : widget.icon,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
