import 'package:hywork/core/localization/strings/team_strings.dart';
import 'package:flutter/material.dart';

import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class TeamFileList extends StatelessWidget {
  const TeamFileList({super.key, required this.files, required this.onRemove});

  final List<GalleryAttachment> files;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        for (final attachment in files)
          if (attachment.file != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: "حذف فایل",
                      onPressed: () => onRemove(attachment.id),
                      icon: const AppIcon(AppIcons.trash),
                    ),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            (attachment.preparedFile ?? attachment.file!).name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: AppTextStyles.bodyText.copyWith(
                              color: colors.onSurface,
                            ),
                            textDirection: TextDirection.ltr,
                          ),

                          const SizedBox(height: 4),

                          Text(
                            TeamStrings.selectedFileSize(
                              (attachment.preparedFile ?? attachment.file!)
                                  .lengthSync(),
                            ),
                            textAlign: TextAlign.right,
                            style: AppTextStyles.caption.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            textDirection: TextDirection.ltr,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    AppIcon(
                      AppIcons.document,
                      color: attachment.file!.extension?.toLowerCase() == 'pdf'
                          ? AppColors.pdfBadge
                          : colors.onSurfaceVariant,
                      size: 30,
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
