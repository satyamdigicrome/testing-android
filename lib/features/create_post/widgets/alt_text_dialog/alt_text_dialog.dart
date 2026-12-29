import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';

import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/attachment_picture.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';
import 'package:hywork/shared/widgets/app_textfield/app_text_field.dart';

class AltTextDialog extends StatefulWidget {
  const AltTextDialog({
    super.key,
    required this.attachments,
    required this.initial,
  });
  final List<GalleryAttachment> attachments;
  final Map<String, String> initial;
  @override
  State<AltTextDialog> createState() => _AltTextDialogState();
}

class _AltTextDialogState extends State<AltTextDialog> {
  static const _pictureWidth = 88.0;

  late final Map<String, TextEditingController> _controllers = {
    for (final item in widget.attachments)
      item.id: TextEditingController(text: widget.initial[item.id] ?? ''),
  };
  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PostDialog(
    title: CreatePostStrings.altText,
    actions: PostDialogActions(
      onDone: () => Navigator.of(context).pop({
        for (final entry in _controllers.entries)
          entry.key: entry.value.text.trim(),
      }),
    ),
    child: SingleChildScrollView(
      child: Column(
        children: [
          const Text(
            CreatePostStrings.altTextHelp,
            textAlign: TextAlign.right,
            style: AppTextStyles.label,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 18),
          if (widget.attachments.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                CreatePostStrings.noAttachments,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
            ),
          for (final item in widget.attachments)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: AppTitledField(
                title: CreatePostStrings.altTextTitle,
                // The picture is as tall as the field beside it.
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: _pictureWidth + 10),
                      child: AppTextField(
                        controller: _controllers[item.id],
                        hint: CreatePostStrings.describeAttachment,
                        maxLines: 3,
                        textAlign: TextAlign.right,
                      ),
                    ),
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 0,
                      width: _pictureWidth,
                      child: ClipRRect(
                        borderRadius: AppTheme.fieldBorderRadius,
                        child: AttachmentPicture(attachment: item, pixels: 200),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
