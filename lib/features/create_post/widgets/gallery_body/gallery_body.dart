import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/features/create_post/cubit/gallery_cubit.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/widgets/gallery_body/gallery_tile.dart';
import 'package:hywork/shared/widgets/skeleton/app_shimmer.dart';

import 'package:hywork/features/create_post/widgets/gallery_grid/gallery_files_grid.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class GalleryBody extends StatelessWidget {
  const GalleryBody({
    super.key,
    required this.state,
    this.compact = false,
    this.controller,
    this.onOpened,
  });

  static const columns = 4;
  static const gap = 2.0;
  static const _delegate = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns,
    crossAxisSpacing: gap,
    mainAxisSpacing: gap,
  );

  final GalleryState state;

  /// Only the photos, for the small gallery inside a sheet: no camera, and no
  /// preview to open them in.
  final bool compact;
  final ScrollController? controller;

  /// Called with the place in the grid of an item that went to the preview.
  final ValueChanged<int>? onOpened;

  double get bottomPadding => compact ? 0 : 90;

  @override
  Widget build(BuildContext context) {
    if (state.tab == GalleryTab.file) {
      return GalleryFilesGrid(state: state);
    }

    final gallery = context.read<GalleryCubit>();
    final camera = GalleryCameraTile(
      video: state.tab == GalleryTab.video,
      onTap: gallery.capture,
    );

    if (state.status == GalleryStatus.initial ||
        state.status == GalleryStatus.loading) {
      final skeleton = AppShimmer(
        child: GridView.builder(
          padding: EdgeInsets.only(bottom: bottomPadding),
          gridDelegate: _delegate,
          itemCount: 16,
          itemBuilder: (_, index) => const AppSkeletonBox(
            width: double.infinity,
            height: double.infinity,
            radius: 0,
          ),
        ),
      );
      if (compact) return skeleton;
      return Stack(
        children: [
          skeleton,
          // The camera is there before the photos are.
          GridView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: _delegate,
            children: [camera],
          ),
        ],
      );
    }

    if (state.status == GalleryStatus.denied) {
      return Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  CreatePostStrings.galleryAccessRequired,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: PhotoManager.openSetting,
                  child: const Text(
                    CreatePostStrings.openSettings,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.read<GalleryCubit>().changeTab(state.tab);
                  },
                  child: const Text(
                    CreatePostStrings.tryAgain,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (state.status == GalleryStatus.failure) {
      return Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  CreatePostStrings.errorMessage(
                    state.errorMessage ?? CreatePostStrings.galleryLoadFailed,
                  ),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                ),
                TextButton(
                  onPressed: () =>
                      context.read<GalleryCubit>().changeTab(state.tab),
                  child: const Text(
                    CreatePostStrings.tryAgain,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final captured = compact ? const <GalleryAttachment>[] : state.tabCaptured;

    if (state.assets.isEmpty && captured.isEmpty) {
      final message = _GalleryMessage(
        message: state.tab == GalleryTab.video
            ? CreatePostStrings.noVideos
            : CreatePostStrings.noPhotos,
      );
      if (compact) return message;
      return Stack(
        children: [
          GridView(gridDelegate: _delegate, children: [camera]),
          Padding(
            padding: EdgeInsets.only(bottom: bottomPadding),
            child: message,
          ),
        ],
      );
    }

    // The camera first, then what was just taken with it, then the gallery.
    final lead = compact ? 0 : 1 + captured.length;
    final count = lead + state.assets.length;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 300) {
          gallery.loadMore();
        }

        return false;
      },
      child: GridView.builder(
        controller: controller,
        padding: EdgeInsets.only(bottom: bottomPadding),
        itemCount: count + (state.loadingMore || state.loadMoreFailed ? 1 : 0),
        gridDelegate: _delegate,
        itemBuilder: (context, index) {
          if (index >= count) {
            if (state.loadMoreFailed) {
              return Center(
                child: TextButton(
                  onPressed: () => gallery.loadMore(retry: true),
                  child: const Text(
                    CreatePostStrings.retry,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                  ),
                ),
              );
            }
            return const AppShimmer(
              child: AppSkeletonBox(
                width: double.infinity,
                height: double.infinity,
                radius: 0,
              ),
            );
          }
          if (!compact && index == 0) return camera;

          final item = index < lead
              ? captured[index - 1]
              : GalleryAttachment.fromAsset(state.assets[index - lead]);
          final number = state.numberOf(item.id);

          return GalleryTile(
            key: ValueKey(item.id),
            // An edited photo is shown as it was left.
            attachment: number > 0 ? state.selected[number - 1] : item,
            number: number,
            numbered: compact ? number > 0 : state.multiSelect,
            current: !compact && state.current?.id == item.id,
            onTap: () {
              if (compact) {
                gallery.toggleSelection(item.asset!);
                return;
              }
              gallery.choose(item);
              onOpened?.call(index);
            },
            onLongPress: compact
                ? null
                : () {
                    gallery.startMultiSelect(item);
                    onOpened?.call(index);
                  },
          );
        },
      ),
    );
  }
}

class _GalleryMessage extends StatelessWidget {
  const _GalleryMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.inherit.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
          textDirection: typingDirectionOf(message),
        ),
      ),
    );
  }
}
