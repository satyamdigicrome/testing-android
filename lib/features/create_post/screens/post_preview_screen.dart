import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/media/media_compressor/media_compressor.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/cubit/create_post_cubit.dart';
import 'package:hywork/features/create_post/cubit/gallery_cubit.dart';
import 'package:hywork/features/create_post/cubit/post_categories_cubit.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/models/photo_filter.dart';
import 'package:hywork/features/create_post/models/photo_text.dart';
import 'package:hywork/features/create_post/screens/create_post_details_screen.dart';
import 'package:hywork/features/create_post/screens/photo_filter_screen.dart';
import 'package:hywork/features/create_post/screens/photo_text_screen.dart';
import 'package:hywork/features/create_post/services/photo_editor.dart';
import 'package:hywork/features/create_post/widgets/post_preview/photo_ratio_sheet.dart';
import 'package:hywork/features/create_post/widgets/post_preview/photo_tools.dart';
import 'package:hywork/features/create_post/widgets/post_preview/post_media_pager.dart';
import 'package:hywork/features/create_post/widgets/post_preview/post_media_strip.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

/// What was chosen for a new post, large, with the tools to change the photos.
class PostPreviewScreen extends StatefulWidget {
  const PostPreviewScreen({super.key, this.editor = const PhotoEditor()});

  final PhotoEditor editor;

  @override
  State<PostPreviewScreen> createState() => _PostPreviewScreenState();
}

/// A photo before its filter and the file with it, so that another filter
/// replaces the first instead of coming on top of it.
typedef _Filtered = ({File before, PhotoFilter filter, File after});

class _PostPreviewScreenState extends State<PostPreviewScreen> {
  final _filtered = <String, _Filtered>{};
  bool _working = false, _leaving = false;

  GalleryCubit get _gallery => context.read<GalleryCubit>();

  /// Runs [change] on the photo of [item] and keeps what it gives back.
  Future<void> _edit(
    GalleryAttachment item,
    Future<File?> Function(File photo) change,
  ) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      final photo = await widget.editor.open(item);
      if (!mounted) return;
      final changed = await change(photo);
      if (changed != null && mounted) {
        _gallery.replaceAttachment(item.withEdited(changed));
      }
    } catch (_) {
      if (mounted) {
        AppToast.error(context, CreatePostStrings.photoEditFailed);
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _use(PhotoTool tool, GalleryAttachment item) async {
    switch (tool) {
      case PhotoTool.text:
        await _edit(item, (photo) async {
          final size = await widget.editor.sizeOf(photo);
          if (!mounted) return null;
          final text = await Navigator.of(context).push<PhotoText>(
            MaterialPageRoute(
              builder: (_) => PhotoTextScreen(photo: photo, size: size),
            ),
          );
          if (text == null || text.isEmpty) return null;
          return widget.editor.paint(photo, draw: text.paint);
        });
      case PhotoTool.filter:
        await _edit(item, (photo) async {
          final known = _filtered[item.id];
          final same = known != null && known.after.path == item.edited?.path;
          final before = same ? known.before : photo;
          final current = same ? known.filter : PhotoFilter.original;
          final filter = await Navigator.of(context).push<PhotoFilter>(
            MaterialPageRoute(
              builder: (_) =>
                  PhotoFilterScreen(photo: before, selected: current),
            ),
          );
          if (filter == null || filter == current) return null;
          if (filter == PhotoFilter.original) {
            _filtered.remove(item.id);
            return before;
          }
          final after = await widget.editor.paint(
            before,
            matrix: filter.matrix,
          );
          _filtered[item.id] = (before: before, filter: filter, after: after);
          return after;
        });
      case PhotoTool.crop:
        await _edit(
          item,
          (photo) => widget.editor.crop(
            context,
            photo,
            title: CreatePostStrings.cropPhoto,
          ),
        );
      case PhotoTool.ratio:
        final ratio = await showPhotoRatioSheet(context);
        if (ratio == null || !mounted) return;
        await _edit(
          item,
          (photo) => widget.editor.crop(
            context,
            photo,
            title: CreatePostStrings.photoRatio,
            ratio: ratio,
          ),
        );
      case PhotoTool.reset:
        _filtered.remove(item.id);
        _gallery.replaceAttachment(item.withEdited(null));
    }
  }

  void _addMore() {
    _gallery.setMultiSelect(true);
    Navigator.of(context).pop();
  }

  Future<void> _goOn() async {
    final attachments = await _gallery.prepareSelection(forPost: true);
    if (!mounted || attachments == null) return;
    final draft = context.read<CreatePostCubit>();
    final categories = context.read<PostCategoriesCubit>();
    final published = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<CreatePostCubit>.value(value: draft),
            BlocProvider<PostCategoriesCubit>.value(value: categories),
          ],
          child: CreatePostDetailsScreen(attachments: attachments),
        ),
      ),
    );
    if (mounted && published == true) Navigator.of(context).pop<bool>(true);
  }

  /// The server takes only photos, whether chosen in the gallery or as files.
  static bool _publishable(GalleryAttachment item) =>
      item.isPhoto ||
      item.isFile &&
          MediaCompressor.kindFor(item.file!.name) ==
              MediaCompressionKind.image;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Localizations.override(
      context: context,
      locale: const Locale('en'),
      child: BlocConsumer<GalleryCubit, GalleryState>(
        listenWhen: (previous, current) =>
            current.selected.isEmpty ||
            (current.errorMessage != null &&
                previous.errorMessage != current.errorMessage),
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent == false) return;
          final message = state.errorMessage;
          if (message != null) {
            AppToast.error(context, CreatePostStrings.errorMessage(message));
          }
          if (state.selected.isEmpty && !_leaving) {
            _leaving = true;
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final items = state.selected;
          final current = state.current ?? items.firstOrNull;
          final busy = _working || state.isPreparing;
          return PopScope(
            canPop: !busy,
            child: Scaffold(
              backgroundColor: colors.surface,
              body: SafeArea(
                child: AbsorbPointer(
                  absorbing: busy,
                  child: items.isEmpty || current == null
                      ? const SizedBox.expand()
                      : Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: IconButton(
                                  tooltip: CreatePostStrings.back,
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                  icon: AppIcon(
                                    AppIcons.back,
                                    size: AppIcons.backSize,
                                    color: colors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: PostMediaPager(
                                items: items,
                                current: current,
                                working: _working,
                                onChanged: _gallery.show,
                                onRemove: _gallery.removeAttachment,
                              ),
                            ),
                            if (!items.every(_publishable))
                              const Padding(
                                padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
                                child: _OnlyPhotosNotice(),
                              ),
                            PhotoTools(
                              attachment: current,
                              onUse: (tool) => unawaited(_use(tool, current)),
                            ),
                            const SizedBox(height: 16),
                            PostMediaStrip(
                              items: items,
                              current: current,
                              preparing: state.isPreparing,
                              onShow: _gallery.show,
                              onAdd: _addMore,
                              onNext: _goOn,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OnlyPhotosNotice extends StatelessWidget {
  const _OnlyPhotosNotice();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Row(
      children: [
        Expanded(
          child: Text(
            CreatePostStrings.onlyPhotosPublished,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.smallPrint.copyWith(color: color),
          ),
        ),
        const SizedBox(width: 8),
        AppIcon(AppIcons.info, size: 20, color: color),
      ],
    );
  }
}
