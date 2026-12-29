import 'dart:io';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/models/dispute_attachment.dart';
import 'package:hywork/features/payment/widgets/dispute/dispute_thumb.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

Future<void> _open(BuildContext context, DisputeAttachment attachment) async {
  try {
    final result = await OpenFilex.open(attachment.path);
    if (result.type != ResultType.done && context.mounted) {
      AppToast.warning(context, AppStrings.fileOpenFailed);
    }
  } catch (_) {
    if (context.mounted) AppToast.warning(context, AppStrings.fileOpenFailed);
  }
}

/// An attachment of the dispute that is being written.
class DisputeAttachmentThumb extends StatelessWidget {
  const DisputeAttachmentThumb({
    super.key,
    required this.attachment,
    required this.size,
    this.onRemove,
  });

  final DisputeAttachment attachment;
  final double size;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => DisputeThumb(
    size: size,
    label: attachment.name,
    onTap: () => _open(context, attachment),
    onRemove: onRemove,
    child: attachment.isImage
        ? Image.file(
            File(attachment.path),
            fit: BoxFit.cover,
            cacheWidth: (size * MediaQuery.devicePixelRatioOf(context) * 2)
                .round(),
            errorBuilder: (_, _, _) =>
                const Center(child: AppIcon(AppIcons.imageUnavailable)),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  const AppIcon(AppIcons.document, size: 24),
                  Text(
                    p
                        .extension(attachment.name)
                        .replaceFirst('.', '')
                        .toUpperCase(),
                    style: AppTextStyles.latinDigits.copyWith(fontSize: 11),
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
            ),
          ),
  );
}

/// An attachment of a dispute that was sent, with its name.
class DisputeAttachmentTile extends StatelessWidget {
  const DisputeAttachmentTile({super.key, required this.attachment});

  final DisputeAttachment attachment;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
    onTap: () => _open(context, attachment),
    leading: attachment.isImage
        ? ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.file(
              File(attachment.path),
              width: 44,
              height: 44,
              fit: BoxFit.cover,
              errorBuilder: (_, error, stack) =>
                  const AppIcon(AppIcons.imageUnavailable),
            ),
          )
        : const AppIcon(AppIcons.document),
    title: Text(
      attachment.name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.label,
      textAlign: TextAlign.right,
      textDirection: TextDirection.ltr,
    ),
  );
}
