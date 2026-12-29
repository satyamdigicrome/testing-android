import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/features/create_post/cubit/gallery_cubit.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/attachment_picture.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/gallery_file_tile.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The large square above the grid with the item that is being chosen.
class GalleryPreview extends StatefulWidget {
  const GalleryPreview({super.key, required this.current, required this.tab});

  final GalleryAttachment? current;
  final GalleryTab tab;

  @override
  State<GalleryPreview> createState() => _GalleryPreviewState();
}

class _GalleryPreviewState extends State<GalleryPreview> {
  /// Posts show a photo cut to a square; this shows all of it.
  bool _whole = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final item = widget.current;

    if (item == null) {
      return ColoredBox(
        color: colors.surface,
        child: Center(
          child: AppIcon(
            switch (widget.tab) {
              GalleryTab.photo => AppIcons.image,
              GalleryTab.video => AppIcons.video,
              GalleryTab.file => AppIcons.document,
            },
            size: 120,
            color: colors.onSurface.withValues(alpha: 0.11),
          ),
        ),
      );
    }

    if (item.isFile) {
      return ColoredBox(
        color: colors.surface,
        child: Center(
          child: SizedBox(
            width: 230,
            height: 190,
            child: FittedBox(
              child: SizedBox(
                width: 150,
                height: 124,
                child: GalleryFileTile(file: item.file!, showName: true),
              ),
            ),
          ),
        ),
      );
    }

    final fit = _whole ? BoxFit.contain : BoxFit.cover;
    return ColoredBox(
      color: colors.surface,
      child: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: ColoredBox(
            color: colors.surfaceContainerHighest,
            child: Stack(
              key: ValueKey(item.id),
              fit: StackFit.expand,
              children: [
                // The small picture of the grid is there at once; the sharp
                // one follows.
                AttachmentPicture(
                  attachment: item,
                  pixels: 240,
                  fit: fit,
                  playIconSize: 0,
                ),
                AttachmentPicture(
                  attachment: item,
                  pixels: 1080,
                  fit: fit,
                  playIconSize: 60,
                ),
                const IgnorePointer(child: CustomPaint(painter: _Thirds())),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Semantics(
                    button: true,
                    toggled: _whole,
                    child: Material(
                      color: AppColors.postBar.withValues(alpha: .82),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: IconButton(
                        tooltip: _whole
                            ? CreatePostStrings.showSquarePhoto
                            : CreatePostStrings.showWholePhoto,
                        style: IconButton.styleFrom(
                          fixedSize: const Size.square(40),
                          minimumSize: Size.zero,
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => setState(() => _whole = !_whole),
                        icon: const AppIcon(
                          AppIcons.expand,
                          size: 26,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The thin lines that split the preview in three both ways.
class _Thirds extends CustomPainter {
  const _Thirds();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white.withValues(alpha: .38)
      ..strokeWidth = .8;
    for (final part in const [1 / 3, 2 / 3]) {
      canvas
        ..drawLine(
          Offset(size.width * part, 0),
          Offset(size.width * part, size.height),
          paint,
        )
        ..drawLine(
          Offset(0, size.height * part),
          Offset(size.width, size.height * part),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_Thirds oldDelegate) => false;
}
