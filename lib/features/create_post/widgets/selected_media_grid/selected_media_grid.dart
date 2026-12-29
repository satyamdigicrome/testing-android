import 'package:flutter/material.dart';

import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/attachment_picture.dart';

class SelectedMediaGrid extends StatelessWidget {
  const SelectedMediaGrid({super.key, required this.attachments});

  final List<GalleryAttachment> attachments;

  @override
  Widget build(BuildContext context) {
    if (attachments.isEmpty) return const SizedBox.shrink();
    final columns = switch (attachments.length) {
      1 => 1,
      2 || 4 => 2,
      _ => 3,
    };

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: attachments.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        return _MediaTile(
          key: ValueKey(attachments[index].id),
          attachment: attachments[index],
          // One photo fills the page and needs a sharper picture.
          pixels: columns == 1 ? 1080 : 540,
        );
      },
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({super.key, required this.attachment, required this.pixels});

  final GalleryAttachment attachment;
  final int pixels;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: AttachmentPicture(attachment: attachment, pixels: pixels),
  );
}
