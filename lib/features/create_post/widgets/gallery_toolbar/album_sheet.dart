import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/cubit/gallery_cubit.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/attachment_picture.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';
import 'package:hywork/shared/widgets/skeleton/app_shimmer.dart';

/// Lists the albums of the phone; gives back the one that was tapped.
Future<AssetPathEntity?> showAlbumSheet(
  BuildContext context,
  GalleryCubit gallery,
) => showAppBottomSheet<AssetPathEntity>(
  context,
  isScrollControlled: true,
  builder: (_) => _AlbumSheet(gallery: gallery),
);

class _AlbumSheet extends StatefulWidget {
  const _AlbumSheet({required this.gallery});

  final GalleryCubit gallery;

  @override
  State<_AlbumSheet> createState() => _AlbumSheetState();
}

class _AlbumSheetState extends State<_AlbumSheet> {
  late Future<List<GalleryAlbum>> _albums = widget.gallery.albums();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .72,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppSheetHeader(title: CreatePostStrings.albums),
        Flexible(
          child: FutureBuilder(
            future: _albums,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const _AlbumsLoading();
              }
              final albums = snapshot.data;
              if (albums == null) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        CreatePostStrings.albumsLoadFailed,
                        textDirection: TextDirection.rtl,
                        style: AppTextStyles.bodyText,
                      ),
                      TextButton(
                        onPressed: () =>
                            setState(() => _albums = widget.gallery.albums()),
                        child: const Text(CreatePostStrings.tryAgain),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.only(
                  bottom: 12 + MediaQuery.paddingOf(context).bottom,
                ),
                itemCount: albums.length,
                itemBuilder: (context, index) => _AlbumTile(
                  key: ValueKey(albums[index].path.id),
                  album: albums[index],
                  selected:
                      albums[index].path.id == widget.gallery.state.album?.id,
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _AlbumTile extends StatefulWidget {
  const _AlbumTile({super.key, required this.album, required this.selected});

  final GalleryAlbum album;
  final bool selected;

  @override
  State<_AlbumTile> createState() => _AlbumTileState();
}

class _AlbumTileState extends State<_AlbumTile> {
  AssetEntity? _cover;

  @override
  void initState() {
    super.initState();
    _loadCover();
  }

  Future<void> _loadCover() async {
    try {
      final items = await widget.album.path.getAssetListRange(start: 0, end: 1);
      if (mounted) setState(() => _cover = items.firstOrNull);
    } catch (_) {
      // The album is listed without a picture.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final path = widget.album.path;
    final name = path.isAll
        ? CreatePostStrings.recents
        : CreatePostStrings.albumName(path.name);
    final cover = _cover;
    return Semantics(
      button: true,
      selected: widget.selected,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(path),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              if (widget.selected)
                AppIcon(AppIcons.check, size: 22, color: colors.onSurface),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: typingDirectionOf(name),
                      style: AppTextStyles.bodyEmphasis.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.album.count}',
                      style: AppTextStyles.smallPrint.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(
                  dimension: 58,
                  child: cover == null
                      ? ColoredBox(color: colors.surfaceContainerHighest)
                      : AttachmentPicture(
                          attachment: GalleryAttachment.fromAsset(cover),
                          pixels: 180,
                          playIconSize: 0,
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

class _AlbumsLoading extends StatelessWidget {
  const _AlbumsLoading();

  @override
  Widget build(BuildContext context) => AppShimmer(
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          for (var row = 0; row < 4; row++)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppSkeletonBox(width: 120, height: 14),
                  SizedBox(width: 12),
                  AppSkeletonBox(width: 58, height: 58, radius: 10),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
