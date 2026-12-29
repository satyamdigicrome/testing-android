import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/features/create_post/cubit/gallery_cubit.dart';
import 'package:hywork/features/create_post/widgets/gallery_body/gallery_body.dart';
import 'package:hywork/features/create_post/widgets/gallery_grid/gallery_grid.dart';
import 'package:hywork/features/create_post/widgets/gallery_preview/gallery_preview.dart';
import 'package:hywork/features/create_post/widgets/gallery_toolbar/gallery_toolbar.dart';

/// The preview, the album row and the grid. As on Instagram, scrolling through
/// the grid slides the preview away; choosing a photo brings it back.
class GalleryContent extends StatefulWidget {
  const GalleryContent({super.key, this.previewOnly = false});
  final bool previewOnly;

  @override
  State<GalleryContent> createState() => _GalleryContentState();
}

class _GalleryContentState extends State<GalleryContent>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 240);

  /// 1 while the preview is out of the way.
  late final _hidden = AnimationController(vsync: this, duration: _duration);
  late final _slide = CurvedAnimation(parent: _hidden, curve: Curves.easeOut);
  final _scroll = ScrollController();
  double _previewSize = 0, _gridWidth = 0;

  @override
  void dispose() {
    _slide.dispose();
    _hidden.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    if (_previewSize == 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final (delta, dragged) = switch (notification) {
      ScrollUpdateNotification(:final scrollDelta, :final dragDetails) => (
        scrollDelta ?? 0,
        dragDetails != null,
      ),
      OverscrollNotification(:final overscroll, :final dragDetails) => (
        overscroll,
        dragDetails != null,
      ),
      _ => (0.0, false),
    };
    if (!dragged) return false;
    final metrics = notification.metrics;
    if (delta > 0 &&
        metrics.pixels > 24 &&
        metrics.maxScrollExtent > _previewSize) {
      _hidden.forward();
    } else if (delta < 0 && metrics.pixels <= metrics.minScrollExtent) {
      _hidden.reverse();
    }
    return false;
  }

  /// Shows the preview again, keeping the item that was tapped in sight.
  void _reveal(int index) {
    if (_hidden.isDismissed) return;
    _hidden.reverse();
    if (!_scroll.hasClients) return;
    final row = index ~/ GalleryBody.columns;
    final height = (_gridWidth + GalleryBody.gap) / GalleryBody.columns;
    _scroll.animateTo(
      math.min(row * height, _scroll.position.maxScrollExtent + _previewSize),
      duration: _duration,
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final preview = BlocBuilder<GalleryCubit, GalleryState>(
        buildWhen: (previous, current) =>
            previous.current != current.current || previous.tab != current.tab,
        builder: (_, state) =>
            GalleryPreview(current: state.current, tab: state.tab),
      );
      final beside = constraints.maxHeight < 360 && constraints.maxWidth >= 480;
      _gridWidth = beside ? constraints.maxWidth / 2 : constraints.maxWidth;
      _previewSize = beside
          ? 0
          : math.min(constraints.maxWidth, constraints.maxHeight * .56);
      final grid = NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: GalleryGrid(
          previewOnly: widget.previewOnly,
          controller: _scroll,
          onOpened: _reveal,
        ),
      );
      if (beside) {
        return Row(
          children: [
            Expanded(child: preview),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  const GalleryToolbar(),
                  Expanded(child: grid),
                ],
              ),
            ),
          ],
        );
      }
      return Column(
        children: [
          AnimatedBuilder(
            animation: _slide,
            builder: (_, child) => ClipRect(
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 1 - _slide.value,
                child: child,
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              height: _previewSize,
              child: preview,
            ),
          ),
          const GalleryToolbar(),
          Expanded(child: grid),
        ],
      );
    },
  );
}
