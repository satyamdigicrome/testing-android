import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/gallery_file_tile.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The picture of [attachment], read at about [pixels] on its longer side;
/// null when there is none, as for a document.
ImageProvider? attachmentImage(GalleryAttachment attachment, int pixels) {
  final picture = attachment.picture;
  if (picture != null) {
    return ResizeImage(
      FileImage(picture),
      width: pixels,
      height: pixels,
      policy: ResizeImagePolicy.fit,
    );
  }
  final asset = attachment.asset;
  if (asset != null) {
    return AssetEntityImageProvider(
      asset,
      isOriginal: false,
      thumbnailSize: ThumbnailSize.square(pixels),
    );
  }
  final url = attachment.remoteUrl;
  return url == null ? null : NetworkImage(url);
}

/// Any attachment as a small picture: a photo, the first frame of a video, or
/// the type of a document.
class AttachmentPicture extends StatelessWidget {
  const AttachmentPicture({
    super.key,
    required this.attachment,
    this.pixels = 360,
    this.fit = BoxFit.cover,
    this.playIconSize = 30,
  });

  final GalleryAttachment attachment;
  final int pixels;
  final BoxFit fit;

  /// 0 leaves the play sign off a video.
  final double playIconSize;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final image = attachmentImage(attachment, pixels);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (image != null)
          Image(
            image: image,
            fit: fit,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => ColoredBox(
              color: colors.surfaceContainerHighest,
              child: Center(
                child: AppIcon(
                  AppIcons.imageUnavailable,
                  size: 28,
                  color: colors.onSurface,
                ),
              ),
            ),
          )
        else if (attachment.isFile)
          GalleryFileTile(file: attachment.file!)
        else
          ColoredBox(color: colors.surfaceContainerHighest),
        if (attachment.isVideo && playIconSize > 0)
          Center(
            child: AppIcon(
              AppIcons.playCircle,
              size: playIconSize,
              color: AppColors.white,
            ),
          ),
      ],
    );
  }
}
