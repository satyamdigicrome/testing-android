import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

enum PhotoTool {
  text(CreatePostStrings.toolText, AppIcons.photoText),
  filter(CreatePostStrings.toolFilter, AppIcons.photoFilter),
  crop(CreatePostStrings.toolCrop, AppIcons.photoCrop),
  ratio(CreatePostStrings.toolRatio, AppIcons.photoRatio),

  /// Back to the photo as it was chosen; only offered after a change.
  reset(CreatePostStrings.toolReset, AppIcons.undo);

  const PhotoTool(this.label, this.icon);
  final String label, icon;
}

/// The row of tools under the photo. They stay in place but are off for a
/// video or a file.
class PhotoTools extends StatelessWidget {
  const PhotoTools({super.key, required this.attachment, required this.onUse});

  final GalleryAttachment attachment;
  final ValueChanged<PhotoTool> onUse;

  @override
  Widget build(BuildContext context) {
    final enabled = attachment.isPhoto;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (final tool in PhotoTool.values)
                if (tool != PhotoTool.reset || attachment.edited != null)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _ToolButton(
                        tool: tool,
                        onTap: enabled ? () => onUse(tool) : null,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({required this.tool, required this.onTap});

  final PhotoTool tool;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(16);
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Opacity(
        opacity: onTap == null ? .4 : 1,
        child: Material(
          color: colors.surfaceContainerHighest,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
              child: Column(
                children: [
                  AppIcon(tool.icon, size: 24, color: colors.onSurface),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      tool.label,
                      maxLines: 1,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.badgeLabel.copyWith(
                        color: colors.onSurface,
                        fontWeight: AppTextStyles.semiBold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
