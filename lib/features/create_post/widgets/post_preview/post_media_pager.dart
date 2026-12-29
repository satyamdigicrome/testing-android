import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/attachment_picture.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/gallery_file_tile.dart';
import 'package:hywork/features/home/widgets/home_post_media_slider/home_post_media_indicator.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_loader/app_loader.dart';

/// The chosen items one by one, the first on the right as in the posts.
class PostMediaPager extends StatefulWidget {
  const PostMediaPager({
    super.key,
    required this.items,
    required this.current,
    required this.working,
    required this.onChanged,
    required this.onRemove,
  });

  final List<GalleryAttachment> items;
  final GalleryAttachment current;

  /// Whether the photo in view is being changed.
  final bool working;
  final ValueChanged<GalleryAttachment> onChanged, onRemove;

  @override
  State<PostMediaPager> createState() => _PostMediaPagerState();
}

class _PostMediaPagerState extends State<PostMediaPager> {
  late final _pages = PageController(initialPage: _index);

  /// The page being scrolled to from the strip; the ones passed on the way
  /// are not chosen.
  int? _target;

  int get _index {
    final index = widget.items.indexWhere(
      (item) => item.id == widget.current.id,
    );
    return index < 0 ? 0 : index;
  }

  @override
  void didUpdateWidget(PostMediaPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_pages.hasClients) return;
    if (oldWidget.items.length != widget.items.length) {
      _pages.jumpToPage(_index);
    } else if (oldWidget.current.id != widget.current.id &&
        _pages.page?.round() != _index) {
      final target = _target = _index;
      _pages
          .animateToPage(
            target,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
          )
          .whenComplete(() {
            if (_target == target) _target = null;
          });
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: PageView.builder(
          controller: _pages,
          reverse: true,
          itemCount: widget.items.length,
          onPageChanged: (page) {
            if (_target == null) widget.onChanged(widget.items[page]);
          },
          itemBuilder: (context, page) {
            final item = widget.items[page];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _MediaPage(
                key: ValueKey(item.id),
                item: item,
                working: widget.working && item.id == widget.current.id,
                onRemove: () => widget.onRemove(item),
              ),
            );
          },
        ),
      ),
      SizedBox(
        height: 36,
        child: Center(
          child: ExcludeSemantics(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: HomePostMediaIndicator(
                count: widget.items.length,
                controller: _pages,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _MediaPage extends StatelessWidget {
  const _MediaPage({
    super.key,
    required this.item,
    required this.working,
    required this.onRemove,
  });

  final GalleryAttachment item;
  final bool working;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final image = attachmentImage(item, 1440);
    Widget framed(Widget child) => Stack(
      alignment: Alignment.center,
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(14), child: child),
        if (item.isVideo)
          const AppIcon(AppIcons.playCircle, size: 60, color: AppColors.white),
        if (working)
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.postBar.withValues(alpha: .82),
              shape: BoxShape.circle,
            ),
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: AppLoader(
                size: 26,
                strokeWidth: 2.4,
                color: AppColors.white,
              ),
            ),
          ),
        Positioned(
          top: 10,
          right: 10,
          child: Material(
            color: AppColors.postBar.withValues(alpha: .82),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              tooltip: CreatePostStrings.removeFromPost,
              style: IconButton.styleFrom(
                fixedSize: const Size.square(40),
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onRemove,
              icon: const AppIcon(
                AppIcons.close,
                size: 22,
                color: AppColors.white,
              ),
            ),
          ),
        ),
      ],
    );

    if (image == null) {
      return Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: framed(
            ColoredBox(
              color: colors.surfaceContainerHighest,
              child: item.isFile
                  ? Center(
                      child: SizedBox(
                        width: 230,
                        height: 190,
                        child: FittedBox(
                          child: SizedBox(
                            width: 150,
                            height: 124,
                            child: GalleryFileTile(
                              file: item.file!,
                              showName: true,
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.expand(),
            ),
          ),
        ),
      );
    }
    return Center(
      child: Image(
        image: image,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        // The frame hugs the photo, so it waits until its shape is known.
        frameBuilder: (_, child, frame, _) => frame == null
            ? const Center(child: AppLoader(size: 24, strokeWidth: 2.2))
            : framed(child),
        errorBuilder: (_, _, _) => AspectRatio(
          aspectRatio: 1,
          child: framed(
            ColoredBox(
              color: colors.surfaceContainerHighest,
              child: Center(
                child: AppIcon(
                  AppIcons.imageUnavailable,
                  size: 48,
                  color: colors.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
