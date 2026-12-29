import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/cubit/create_post_cubit.dart';
import 'package:hywork/features/create_post/cubit/gallery_cubit.dart';
import 'package:hywork/features/create_post/cubit/post_categories_cubit.dart';
import 'package:hywork/features/create_post/data/api_categories_repository.dart';
import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/screens/post_preview_screen.dart';
import 'package:hywork/features/create_post/widgets/gallery_body/gallery_content.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_loader/app_loader.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

class CreatePostGalleryScreen extends StatelessWidget {
  const CreatePostGalleryScreen({
    super.key,
    this.onClose,
    this.onNext,
    this.initialTab = GalleryTab.photo,
    this.nextLabel = CreatePostStrings.next,
    this.previewOnly = false,
    this.prepareForPost = false,
  });
  final GalleryTab initialTab;
  final String nextLabel;

  final bool previewOnly;
  final bool prepareForPost;

  final VoidCallback? onClose;

  /// Receives the chosen items; without it they become a new post.
  final ValueChanged<List<GalleryAttachment>>? onNext;

  /// The server refuses a post with more photos.
  static const _maxPostItems = 8;

  @override
  Widget build(BuildContext context) {
    final newPost = onNext == null;
    return MultiBlocProvider(
      providers: [
        BlocProvider<GalleryCubit>(
          create: (_) {
            final cubit = GalleryCubit(
              multiSelect: !newPost,
              selectNewest: newPost,
              maxItems: newPost ? _maxPostItems : null,
            );
            if (!previewOnly) cubit.changeTab(initialTab);
            return cubit;
          },
        ),

        BlocProvider<CreatePostCubit>(create: (_) => CreatePostCubit()),
        BlocProvider<PostCategoriesCubit>(
          create: (context) =>
              PostCategoriesCubit(context.read<ApiCategoriesRepository>())
                ..load(),
        ),
      ],
      child: IgnorePointer(
        ignoring: previewOnly,
        child: ExcludeSemantics(
          excluding: previewOnly,
          child: _CreatePostGalleryView(
            onClose: onClose,
            onNext: onNext,
            nextLabel: nextLabel,
            previewOnly: previewOnly,
            prepareForPost: prepareForPost,
          ),
        ),
      ),
    );
  }
}

class _CreatePostGalleryView extends StatelessWidget {
  const _CreatePostGalleryView({
    this.onClose,
    this.onNext,
    required this.nextLabel,
    required this.previewOnly,
    required this.prepareForPost,
  });
  final String nextLabel;
  final bool previewOnly;
  final bool prepareForPost;

  final VoidCallback? onClose;
  final ValueChanged<List<GalleryAttachment>>? onNext;

  void _close(BuildContext context) {
    if (onClose != null) {
      onClose!();
      return;
    }

    Navigator.of(context).maybePop();
  }

  Future<void> _goOn(BuildContext context) async {
    final gallery = context.read<GalleryCubit>();
    if (gallery.state.selected.isEmpty) {
      AppToast.warning(context, CreatePostStrings.selectItemRequired);
      return;
    }

    if (onNext != null) {
      final attachments = await gallery.prepareSelection(
        forPost: prepareForPost,
      );
      if (context.mounted && attachments != null) onNext!(attachments);
      return;
    }

    final createPostCubit = context.read<CreatePostCubit>();
    final categoriesCubit = context.read<PostCategoriesCubit>();

    final published = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<GalleryCubit>.value(value: gallery),
            BlocProvider<CreatePostCubit>.value(value: createPostCubit),
            BlocProvider<PostCategoriesCubit>.value(value: categoriesCubit),
          ],
          child: const PostPreviewScreen(),
        ),
      ),
    );
    if (context.mounted && published == true) {
      Navigator.of(context).pop<bool>(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Localizations.override(
      context: context,
      locale: const Locale('en'),
      child: BlocListener<GalleryCubit, GalleryState>(
        listenWhen: (previous, current) =>
            current.errorMessage != null &&
            previous.errorMessage != current.errorMessage,
        listener: (context, state) {
          // The page on top shows its own messages.
          if (ModalRoute.of(context)?.isCurrent == false) return;
          AppToast.error(
            context,
            CreatePostStrings.errorMessage(state.errorMessage!),
          );
        },
        child: BlocSelector<GalleryCubit, GalleryState, bool>(
          selector: (state) => state.isPreparing,
          builder: (context, preparing) => PopScope(
            canPop: !preparing,
            child: Scaffold(
              backgroundColor: colors.surface,
              body: SafeArea(
                child: Column(
                  children: [
                    _Header(
                      title: onNext == null
                          ? CreatePostStrings.newPost
                          : CreatePostStrings.gallery,
                      nextLabel: nextLabel,
                      preparing: preparing,
                      onClose: () => _close(context),
                      onNext: () => _goOn(context),
                    ),
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: preparing,
                        child: GalleryContent(previewOnly: previewOnly),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Instagram's top row: close, the title beside it, and going on at the end.
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.nextLabel,
    required this.preparing,
    required this.onClose,
    required this.onNext,
  });

  final String title, nextLabel;
  final bool preparing;
  final VoidCallback onClose, onNext;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            IconButton(
              tooltip: CreatePostStrings.close,
              onPressed: preparing ? null : onClose,
              icon: AppIcon(AppIcons.close, size: 28, color: colors.onSurface),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.pageTitleBold.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: preparing ? null : onNext,
              child: preparing
                  ? const AppLoader(size: 20, strokeWidth: 2)
                  : Text(
                      nextLabel,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.bodyBold.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
