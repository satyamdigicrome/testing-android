import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

class GalleryFileTile extends StatelessWidget {
  const GalleryFileTile({super.key, required this.file, this.showName = false});

  final PlatformFile file;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final parts = file.name.split('.');
    final extension = parts.length > 1
        ? parts.last.toUpperCase()
        : CreatePostStrings.genericFile;

    final Color badgeColor;

    switch (extension) {
      case 'PDF':
        badgeColor = AppColors.pdfBadge;
      case 'MKV':
      case 'MP4':
      case 'MOV':
        badgeColor = AppColors.videoBadge;
      default:
        badgeColor = colors.onSurface;
    }

    return ColoredBox(
      color: colors.surface,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Container(
              width: 46,
              height: 54,
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(5),
              ),
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    CreatePostStrings.fileTypeLabel(extension),
                    style: AppTextStyles.labelBold.copyWith(
                      color:
                          extension == 'PDF' ||
                              extension == 'MKV' ||
                              extension == 'MP4' ||
                              extension == 'MOV'
                          ? AppColors.white
                          : colors.surface,
                    ),
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
            ),
          ),
          if (showName) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.smallPrint.copyWith(
                    color: colors.onSurface,
                  ),
                  textDirection: TextDirection.ltr,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
