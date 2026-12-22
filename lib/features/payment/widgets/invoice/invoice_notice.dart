import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/models/dispute_attachment.dart';
import 'package:hywork/features/payment/widgets/dispute/dispute_attachment_tile.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

import 'invoice_card.dart';

class InvoiceNotice extends StatelessWidget {
  const InvoiceNotice({
    super.key,
    required this.icon,
    required this.message,
    this.title,
    this.color,
    this.attachments = const [],
    this.footer,
  });
  final String icon, message;
  final String? title, footer;
  final Color? color;
  final List<DisputeAttachment> attachments;

  @override
  Widget build(BuildContext context) {
    final muted = invoiceMutedColor(context);
    return InvoiceCard(
      tint: color,
      child: Row(
        crossAxisAlignment: title == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    textAlign: TextAlign.right,
                    textDirection: typingDirectionOf(title!),
                    style: AppTextStyles.bodyBold,
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  message,
                  textAlign: TextAlign.right,
                  textDirection: typingDirectionOf(message),
                  style: AppTextStyles.checkoutHelp.copyWith(
                    color: title == null ? null : muted,
                  ),
                ),
                for (final attachment in attachments)
                  DisputeAttachmentTile(attachment: attachment),
                if (footer != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    footer!,
                    textAlign: TextAlign.right,
                    textDirection: typingDirectionOf(footer!),
                    style: AppTextStyles.badgeLabel.copyWith(color: muted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          InvoiceIconTile(icon, color: color),
        ],
      ),
    );
  }
}
