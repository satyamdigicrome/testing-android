import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:hywork/features/create_post/services/gallery_library_changes.dart';
import 'package:hywork/features/create_post/cubit/gallery_cubit.dart';

import 'package:hywork/features/create_post/widgets/gallery_body/gallery_access_notice.dart';
import 'package:hywork/features/create_post/widgets/gallery_body/gallery_body.dart';
import 'package:hywork/features/create_post/widgets/gallery_tab_selector/gallery_tab_selector.dart';

class GalleryGrid extends StatefulWidget {
  const GalleryGrid({
    super.key,
    this.compact = false,
    this.previewOnly = false,
    this.controller,
    this.onOpened,
  });

  final bool compact;
  final bool previewOnly;
  final ScrollController? controller;

  /// Called with the place in the grid of an item that went to the preview.
  final ValueChanged<int>? onOpened;

  @override
  State<GalleryGrid> createState() => _GalleryGridState();
}

class _GalleryGridState extends State<GalleryGrid> with WidgetsBindingObserver {
  VoidCallback? _stopListening;
  @override
  void initState() {
    super.initState();
    if (!widget.previewOnly) WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.previewOnly) {
      _syncLibraryObserver(context.read<GalleryCubit>().state);
    }
  }

  void _syncLibraryObserver(GalleryState state) {
    final canObserve =
        state.tab != GalleryTab.file && state.permission?.hasAccess == true;
    if (!canObserve) {
      _stopListening?.call();
      _stopListening = null;
    } else {
      _stopListening ??= GalleryLibraryChanges.listen(() {
        if (mounted) context.read<GalleryCubit>().refresh();
      });
    }
  }

  @override
  void dispose() {
    _stopListening?.call();
    if (!widget.previewOnly) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<GalleryCubit>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<GalleryCubit, GalleryState>(
      listener: (_, state) => _syncLibraryObserver(state),
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, constraints) => ColoredBox(
            color: widget.compact
                ? colors.surfaceContainerHighest
                : colors.surface,
            child: Column(
              children: [
                if (state.limitedAccess)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * .4,
                    ),
                    child: SingleChildScrollView(
                      child: GalleryAccessNotice(
                        busy: state.status == GalleryStatus.loading,
                      ),
                    ),
                  ),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: GalleryBody(
                          state: state,
                          compact: widget.compact,
                          controller: widget.controller,
                          onOpened: widget.onOpened,
                        ),
                      ),

                      if (!widget.compact)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 20,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Center(
                              child: GalleryTabSelector(selected: state.tab),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
