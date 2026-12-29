import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/cubit/gallery_cubit.dart';

/// What to post: the dark bar that floats over the grid, as on Instagram.
class GalleryTabSelector extends StatelessWidget {
  const GalleryTabSelector({super.key, required this.selected});

  final GalleryTab selected;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Material(
      color: AppColors.postBar.withValues(alpha: .96),
      elevation: 3,
      shape: const StadiumBorder(
        side: BorderSide(color: AppColors.walletPanelEdge, width: .5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (tab, label) in const [
              (GalleryTab.photo, CreatePostStrings.photo),
              (GalleryTab.video, CreatePostStrings.video),
              (GalleryTab.file, CreatePostStrings.file),
            ])
              _Option(tab: tab, label: label, selected: tab == selected),
          ],
        ),
      ),
    ),
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.tab,
    required this.label,
    required this.selected,
  });

  final GalleryTab tab;
  final String label;
  final bool selected;

  void _open(BuildContext context) {
    final gallery = context.read<GalleryCubit>();
    if (!selected) {
      gallery.changeTab(tab);
    } else if (tab == GalleryTab.file) {
      gallery.pickFiles();
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: () => _open(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 160),
          style: DefaultTextStyle.of(context).style.merge(
            AppTextStyles.compactBody.copyWith(
              color: selected ? AppColors.white : AppColors.placeholderOnDark,
              fontWeight: selected
                  ? AppTextStyles.bold
                  : AppTextStyles.semiBold,
            ),
          ),
          child: Text(label, textDirection: TextDirection.rtl),
        ),
      ),
    ),
  );
}
