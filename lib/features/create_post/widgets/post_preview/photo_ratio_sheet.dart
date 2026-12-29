import 'package:flutter/material.dart';

import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';

/// Asks for the shape of a photo, as width and height.
Future<(int, int)?> showPhotoRatioSheet(BuildContext context) =>
    showAppBottomSheet<(int, int)>(
      context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppSheetHeader(title: CreatePostStrings.photoRatio),
              for (final (ratio, name) in const [
                ((1, 1), CreatePostStrings.ratioSquare),
                ((4, 5), CreatePostStrings.ratioPortrait),
                ((3, 4), CreatePostStrings.ratioPortrait),
                ((16, 9), CreatePostStrings.ratioLandscape),
              ])
                _RatioTile(ratio: ratio, name: name),
            ],
          ),
        ),
      ),
    );

class _RatioTile extends StatelessWidget {
  const _RatioTile({required this.ratio, required this.name});

  final (int, int) ratio;
  final String name;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final (width, height) = ratio;
    return InkWell(
      onTap: () => Navigator.of(context).pop(ratio),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        child: Row(
          children: [
            Text(
              '$width:$height',
              textDirection: TextDirection.ltr,
              style: AppTextStyles.bodyText.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
            Expanded(
              child: Text(
                name,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.bodyEmphasis.copyWith(color: color),
              ),
            ),
            const SizedBox(width: 14),
            SizedBox.square(
              dimension: 28,
              child: Center(
                child: AspectRatio(
                  aspectRatio: width / height,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: color, width: 1.8),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
