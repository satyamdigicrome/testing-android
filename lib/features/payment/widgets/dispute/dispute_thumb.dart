import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// One attachment as a small rounded square, with a cross to take it away.
class DisputeThumb extends StatelessWidget {
  const DisputeThumb({
    super.key,
    required this.size,
    required this.label,
    required this.child,
    this.onTap,
    this.onRemove,
  });

  final double size;
  final String label;
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            button: onTap != null,
            label: label,
            excludeSemantics: true,
            onTap: onTap,
            child: Material(
              color: colors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: colors.outlineVariant, width: .8),
              ),
              child: InkWell(onTap: onTap, child: child),
            ),
          ),
          if (onRemove != null)
            Positioned(
              top: 0,
              right: 0,
              child: Semantics(
                button: true,
                label: ReceiptStrings.removeAttachment,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onRemove,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(11, 5, 5, 11),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.black.withValues(alpha: .6),
                        shape: BoxShape.circle,
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: AppIcon(
                          AppIcons.close,
                          size: 12,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A row of [DisputeThumb]s that starts from the right. Five fill its width;
/// more than that scroll.
class DisputeThumbStrip extends StatelessWidget {
  const DisputeThumbStrip({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  static const _gap = 8.0;
  static const _visible = 5;

  final int itemCount;
  final Widget Function(BuildContext context, int index, double size)
  itemBuilder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = ((constraints.maxWidth - _gap * (_visible - 1)) / _visible)
          .clamp(52.0, 76.0);
      return SizedBox(
        height: size,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          reverse: true,
          padding: EdgeInsets.zero,
          itemCount: itemCount,
          separatorBuilder: (_, _) => const SizedBox(width: _gap),
          itemBuilder: (context, index) => itemBuilder(context, index, size),
        ),
      );
    },
  );
}
