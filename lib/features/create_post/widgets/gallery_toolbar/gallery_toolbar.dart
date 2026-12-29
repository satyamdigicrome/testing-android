import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/cubit/gallery_cubit.dart';
import 'package:hywork/features/create_post/widgets/gallery_toolbar/album_sheet.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// The row between the preview and the grid: the album on one side, selecting
/// several on the other.
class GalleryToolbar extends StatelessWidget {
  const GalleryToolbar({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<GalleryCubit, GalleryState>(
    buildWhen: (previous, current) =>
        previous.tab != current.tab ||
        previous.album?.id != current.album?.id ||
        previous.status != current.status ||
        previous.multiSelect != current.multiSelect,
    builder: (context, state) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: _AlbumButton(state: state),
              ),
            ),
            const SizedBox(width: 8),
            _SelectButton(active: state.multiSelect),
            const SizedBox(width: 8),
          ],
        ),
      ),
    ),
  );
}

class _AlbumButton extends StatelessWidget {
  const _AlbumButton({required this.state});

  final GalleryState state;

  Future<void> _choose(BuildContext context) async {
    final gallery = context.read<GalleryCubit>();
    final album = await showAlbumSheet(context, gallery);
    if (album != null && !gallery.isClosed) await gallery.openAlbum(album);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final files = state.tab == GalleryTab.file;
    final album = state.album;
    final name = files
        ? CreatePostStrings.files
        : album == null || album.isAll
        ? CreatePostStrings.recents
        : CreatePostStrings.albumName(album.name);
    final label = Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textDirection: typingDirectionOf(name),
      style: AppTextStyles.bodyBold.copyWith(color: colors.onSurface),
    );
    if (files) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: label,
      );
    }
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: state.status == GalleryStatus.ready
            ? () => _choose(context)
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: label),
              const SizedBox(width: 6),
              AppIcon(AppIcons.chevronDown, size: 18, color: colors.onSurface),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectButton extends StatelessWidget {
  const _SelectButton({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = active ? colors.surface : colors.onSurface;
    return Semantics(
      button: true,
      toggled: active,
      label: CreatePostStrings.selectSeveral,
      excludeSemantics: true,
      onTap: () => context.read<GalleryCubit>().setMultiSelect(!active),
      child: Material(
        color: active ? colors.onSurface : colors.surfaceContainerHighest,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.read<GalleryCubit>().setMultiSelect(!active),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(AppIcons.multiSelect, size: 18, color: foreground),
                const SizedBox(width: 7),
                Text(
                  CreatePostStrings.select,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.labelEmphasis.copyWith(
                    color: foreground,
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
