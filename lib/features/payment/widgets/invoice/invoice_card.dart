import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

Color invoiceMutedColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface.withValues(alpha: .6);

Color invoiceTileColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface.withValues(alpha: .07);

class InvoiceCard extends StatelessWidget {
  const InvoiceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.tint,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerLow;
    return Material(
      color: tint == null
          ? base
          : Color.alphaBlend(tint!.withValues(alpha: .1), base),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

class InvoiceSection extends StatelessWidget {
  const InvoiceSection({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          title,
          textAlign: TextAlign.right,
          textDirection: TextDirection.ltr,
          style: AppTextStyles.sectionTitle,
        ),
      ),
      const SizedBox(height: 12),
      child,
    ],
  );
}

class InvoiceIconTile extends StatelessWidget {
  const InvoiceIconTile(this.icon, {super.key, this.color});
  final String icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color?.withValues(alpha: .14) ?? invoiceTileColor(context),
      borderRadius: BorderRadius.circular(14),
    ),
    child: AppIcon(icon, size: 20, color: color),
  );
}

class InvoiceField extends StatelessWidget {
  const InvoiceField({
    super.key,
    required this.label,
    required this.value,
    this.latinDigits = false,
  });
  final String label, value;
  final bool latinDigits;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        textAlign: TextAlign.right,
        textDirection: TextDirection.ltr,
        style: AppTextStyles.badgeLabel.copyWith(
          color: invoiceMutedColor(context),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        textAlign: TextAlign.right,
        textDirection: TextDirection.ltr,
        style: latinDigits
            ? AppTextStyles.notificationBody.merge(AppTextStyles.latinDigits)
            : AppTextStyles.notificationBody,
      ),
    ],
  );
}

class InvoiceRow extends StatelessWidget {
  const InvoiceRow({
    super.key,
    required this.label,
    required this.value,
    this.latinDigits = false,
    this.textDirection = TextDirection.ltr,
  });
  final String label, value;
  final bool latinDigits;
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textDirection: textDirection,
              style: latinDigits
                  ? AppTextStyles.bodyEmphasis.merge(AppTextStyles.latinDigits)
                  : AppTextStyles.bodyEmphasis,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          flex: 2,
          child: Text(
            label,
            textAlign: TextAlign.right,
            textDirection: textDirection,
            style: AppTextStyles.label.copyWith(
              color: invoiceMutedColor(context),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Dashed separator. With [notched], half circles are cut into both card edges
/// to give the card a ticket shape, so it must span the full card width.
class InvoiceDashedDivider extends StatelessWidget {
  const InvoiceDashedDivider({super.key, this.notched = false});
  final bool notched;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      height: notched ? 22 : 1,
      child: CustomPaint(
        painter: _DashedDividerPainter(
          line: colors.onSurface.withValues(alpha: .22),
          notch: notched ? colors.surface : null,
        ),
      ),
    );
  }
}

class _DashedDividerPainter extends CustomPainter {
  const _DashedDividerPainter({required this.line, required this.notch});
  final Color line;
  final Color? notch;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    var inset = 0.0;
    if (notch != null) {
      final paint = Paint()..color = notch!;
      canvas.drawCircle(Offset(0, y), y, paint);
      canvas.drawCircle(Offset(size.width, y), y, paint);
      inset = y + 8;
    }
    final paint = Paint()
      ..color = line
      ..strokeWidth = 1;
    const dash = 5.0, gap = 5.0;
    for (var x = inset; x < size.width - inset; x += dash + gap) {
      final end = (x + dash).clamp(0.0, size.width - inset);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedDividerPainter old) =>
      old.line != line || old.notch != notch;
}
