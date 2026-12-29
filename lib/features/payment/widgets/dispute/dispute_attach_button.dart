import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/widgets/dispute/dispute_action_bar.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

enum DisputeAttachmentSource { file, image }

/// The paperclip, with its small menu of what to attach right above it.
class DisputeAttachButton extends StatelessWidget {
  const DisputeAttachButton({super.key, required this.onSelected});

  static const _gap = 14.0;
  static const _menuPadding = 6.0;

  /// Null while something is being attached or sent.
  final ValueChanged<DisputeAttachmentSource>? onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textHeight = MediaQuery.textScalerOf(context).scale(16) * 1.7;
    final rowHeight = max(46.0, textHeight + 8);
    final menuHeight =
        rowHeight * DisputeAttachmentSource.values.length + _menuPadding * 2;

    PopupMenuItem<DisputeAttachmentSource> row(
      DisputeAttachmentSource source,
      String label,
      String icon,
    ) => PopupMenuItem(
      value: source,
      height: rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        textDirection: TextDirection.ltr,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyText.copyWith(color: colors.onSurface),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(width: 10),
          AppIcon(icon, size: 22),
        ],
      ),
    );

    return SizedBox(
      width: 42,
      height: DisputeActionBar.buttonSize,
      child: PopupMenuButton<DisputeAttachmentSource>(
        tooltip: ReceiptStrings.attach,
        enabled: onSelected != null,
        onSelected: onSelected,
        // The keyboard stays open behind the menu.
        requestFocus: false,
        padding: EdgeInsets.zero,
        position: PopupMenuPosition.over,
        offset: Offset(0, -(menuHeight + _gap)),
        menuPadding: const EdgeInsets.symmetric(vertical: _menuPadding),
        // One step away from the panel it opens over, in both themes.
        color: Color.alphaBlend(
          colors.onSurface.withValues(alpha: .1),
          colors.surfaceContainerHighest,
        ),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const AppIcon(AppIcons.attachment, size: 23),
        itemBuilder: (_) => [
          row(
            DisputeAttachmentSource.file,
            ReceiptStrings.file,
            AppIcons.document,
          ),
          row(
            DisputeAttachmentSource.image,
            ReceiptStrings.image,
            AppIcons.image,
          ),
        ],
      ),
    );
  }
}
