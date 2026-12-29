import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/attachment_picture.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The first square of the grid: opens the phone's camera.
class GalleryCameraTile extends StatelessWidget {
  const GalleryCameraTile({super.key, required this.video, this.onTap});

  final bool video;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: video
          ? CreatePostStrings.recordVideo
          : CreatePostStrings.takePhoto,
      child: Material(
        color: colors.surfaceContainerHighest,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: AppIcon(
              video ? AppIcons.video : AppIcons.composerCamera,
              size: 34,
              color: colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// One photo or video of the grid.
class GalleryTile extends StatelessWidget {
  const GalleryTile({
    super.key,
    required this.attachment,
    required this.onTap,
    this.onLongPress,
    this.number = 0,
    this.numbered = true,
    this.current = false,
  });

  final GalleryAttachment attachment;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// The place in the selection, counted from 1; 0 when it is not selected.
  final int number;

  /// Whether the round mark for selecting several is shown.
  final bool numbered;

  /// Whether this is the one in the preview; it is faded then.
  final bool current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final length = attachment.asset?.videoDuration;

    return Semantics(
      button: true,
      selected: number > 0,
      child: Material(
        color: colors.surfaceContainerHighest,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AttachmentPicture(
              attachment: attachment,
              pixels: 240,
              // A video of the gallery shows its length instead.
              playIconSize: length == null ? 26 : 0,
            ),
            if (attachment.isVideo && length != null)
              Positioned(
                right: 5,
                bottom: 4,
                child: Text(
                  _clock(length),
                  style: AppTextStyles.badgeLabel.copyWith(
                    color: AppColors.white,
                    fontWeight: AppTextStyles.semiBold,
                    shadows: const [
                      Shadow(color: AppColors.black, blurRadius: 4),
                    ],
                  ),
                ),
              ),
            if (current) const ColoredBox(color: Color(0x8CFFFFFF)),
            if (numbered)
              Positioned(top: 6, right: 6, child: _NumberMark(number: number)),
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap, onLongPress: onLongPress),
            ),
          ],
        ),
      ),
    );
  }

  static String _clock(Duration length) {
    String two(int value) => value.toString().padLeft(2, '0');
    final minutes = length.inMinutes.remainder(60);
    final seconds = two(length.inSeconds.remainder(60));
    return length.inHours > 0
        ? '${length.inHours}:${two(minutes)}:$seconds'
        : '$minutes:$seconds';
  }
}

class _NumberMark extends StatelessWidget {
  const _NumberMark({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final chosen = number > 0;
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: chosen
            ? colors.onSurface
            : AppColors.black.withValues(alpha: .28),
        border: Border.all(
          color: chosen ? colors.surface : AppColors.white,
          width: 1.4,
        ),
      ),
      child: chosen
          ? Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: AppTextStyles.badgeLabel.copyWith(
                color: colors.surface,
                fontWeight: AppTextStyles.bold,
                height: 1.1,
              ),
            )
          : null,
    );
  }
}
