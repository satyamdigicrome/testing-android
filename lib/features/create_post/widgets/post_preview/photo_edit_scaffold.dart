import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// A page that changes one photo: leave, the title, done, and the photo with
/// its controls below.
class PhotoEditScaffold extends StatelessWidget {
  const PhotoEditScaffold({
    super.key,
    required this.title,
    required this.photo,
    required this.controls,
    required this.onDone,
  });

  final String title;
  final Widget photo, controls;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Localizations.override(
      context: context,
      locale: const Locale('en'),
      child: Scaffold(
        backgroundColor: colors.surface,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: CreatePostStrings.cancel,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: AppIcon(
                            AppIcons.close,
                            size: 28,
                            color: colors.onSurface,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: AppTextStyles.sheetTitle.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onDone,
                          child: Text(
                            CreatePostStrings.done,
                            textDirection: TextDirection.rtl,
                            style: AppTextStyles.bodyBold.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Center(child: photo),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight * .55,
                  ),
                  child: SingleChildScrollView(child: controls),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
