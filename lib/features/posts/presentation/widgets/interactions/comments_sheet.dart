import 'package:flutter/material.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/post_detail/presentation/cubit/post_detail_cubit.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_textfield/app_text_field.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

Future<void> openPostCommentsSheet(
  BuildContext context, {
  required String postId,
  bool backend = false,
}) {
  final cubit = backend ? context.read<PostDetailCubit?>() : null;
  if (backend) cubit?.loadComments();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: FractionallySizedBox(
          heightFactor: 0.85,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SizedBox.expand(
                child: CommentsSheet(
                  postId: postId,
                  backend: backend,
                  cubit: cubit,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({
    super.key,
    required this.postId,
    this.backend = false,
    this.cubit,
  });

  final String postId;
  final bool backend;
  final PostDetailCubit? cubit;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final TextEditingController _commentController = TextEditingController();

  final ValueNotifier<List<({String name, String time, String text})>>
  _comments = ValueNotifier([
    (name: 'david.colo', time: '13h', text: 'Amazing work! 🔥😍'),
    (
      name: 'david.colo',
      time: '13h',
      text: 'This is exactly what I was looking for! 🙌',
    ),
    (name: 'david.colo', time: '13h', text: 'Great idea! Keep it up! 🚀'),
    (name: 'david.colo', time: '13h', text: 'Absolutely brilliant! ✨'),
    (name: 'david.colo', time: '13h', text: 'Such a great experience! ❤️'),
    (name: 'david.colo', time: '13h', text: 'Well done! 👏'),
    (name: 'david.colo', time: '13h', text: 'This deserves more attention! 🌟'),
    (name: 'david.colo', time: '13h', text: 'Wowwww! 😍🔥'),
    (name: 'david.colo', time: '13h', text: "That's awesome!"),
  ]);

  Future<void> _addComment() async {
    final text = _commentController.text.trim();

    if (text.isEmpty) return;

    if (widget.backend) {
      final cubit = widget.cubit;
      final success = cubit == null ? false : await cubit.submitComment(text);
      if (!mounted) return;
      if (!success) {
        AppToast.error(
          context,
          cubit?.state.commentMutationError ?? 'ثبت نظر ممکن نشد.',
        );
        return;
      }
      if (_commentController.text.trim() == text) _commentController.clear();
      FocusScope.of(context).unfocus();
      return;
    }

    _comments.value = [
      (name: 'you', time: 'now', text: text),
      ..._comments.value,
    ];

    _commentController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _comments.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isDark = theme.brightness == Brightness.dark;

    // Gray in dark mode and white in light mode, as on Instagram.
    final background = AppTheme.sheetColor(theme.brightness);

    final foreground = isDark ? AppColors.white : AppColors.black;
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: theme.colorScheme.outline),
    );

    return Material(
      color: background,
      borderRadius: AppTheme.sheetBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            AppSheetHeader(title: 'comments', color: foreground),

            Expanded(
              child: widget.backend
                  ? _backendComments(foreground)
                  : ValueListenableBuilder(
                      valueListenable: _comments,
                      builder: (context, comments, _) {
                        return ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: comments.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final comment = comments[index];

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          '${comment.time}  ${comment.name}',
                                          textAlign: TextAlign.right,
                                          style: AppTextStyles.caption.copyWith(
                                            color: foreground.withValues(
                                              alpha: 0.55,
                                            ),
                                          ),
                                          textDirection: TextDirection.ltr,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          comment.text,
                                          textAlign: TextAlign.right,
                                          style: AppTextStyles.bodyText
                                              .copyWith(color: foreground),
                                          textDirection: typingDirectionOf(
                                            comment.text,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: foreground.withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Theme(
                data: theme.copyWith(
                  colorScheme: theme.colorScheme.copyWith(
                    surface: background,
                    onSurface: foreground,
                  ),
                  inputDecorationTheme: theme.inputDecorationTheme.copyWith(
                    filled: true,
                    fillColor: foreground.withValues(alpha: 0.03),
                    hintStyle: AppTextStyles.bodyText.copyWith(
                      color: isDark
                          ? AppColors.placeholderOnDark
                          : AppColors.placeholderOnLight,
                    ),
                    // A round pill with a thin gray edge, as on Instagram.
                    border: pill,
                    enabledBorder: pill,
                    focusedBorder: pill.copyWith(
                      borderSide: BorderSide(
                        color: foreground.withValues(alpha: .6),
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                ),
                child: AppTextField(
                  controller: _commentController,
                  hint: 'نظری بنویسید...',
                  textStyle: AppTextStyles.bodyText.copyWith(color: foreground),
                  textAlign: TextAlign.right,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _addComment(),
                  suffixIcon: IconButton(
                    onPressed: _addComment,
                    tooltip: 'افزودن نظر',
                    icon: AppIcon(AppIcons.send, color: foreground),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _backendComments(Color foreground) {
    final cubit = widget.cubit;
    if (cubit == null) {
      return const Center(
        child: Text('نظرات در دسترس نیست.', textDirection: TextDirection.rtl),
      );
    }
    return BlocBuilder<PostDetailCubit, PostDetailState>(
      bloc: cubit,
      builder: (context, state) {
        if (state.commentsLoading && state.comments.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.commentsError && state.comments.isEmpty) {
          return Center(
            child: TextButton(
              onPressed: cubit.loadComments,
              child: const Text(
                'بارگذاری نظرات ممکن نشد. برای تلاش دوباره بزنید.',
                textDirection: TextDirection.rtl,
              ),
            ),
          );
        }
        if (state.comments.isEmpty) {
          return Center(
            child: Text(
              'هنوز نظری نیست.',
              style: AppTextStyles.bodyText.copyWith(color: foreground),
              textDirection: TextDirection.rtl,
            ),
          );
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (event) {
            if ((event is ScrollUpdateNotification ||
                    event is OverscrollNotification) &&
                event.metrics.extentAfter < 200 &&
                !state.commentsError) {
              cubit.loadComments(next: true);
            }
            return false;
          },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: state.comments.length + (state.commentsError ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              if (index == state.comments.length) {
                return TextButton(
                  onPressed: () => cubit.loadComments(next: true),
                  child: const Text('تلاش دوباره'),
                );
              }
              final comment = state.comments[index];
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: comment.createdAt
                                      .toLocal()
                                      .toString()
                                      .split('.')
                                      .first,
                                  style: AppTextStyles.latinDigits,
                                ),
                                TextSpan(text: '  ${comment.authorName}'),
                              ],
                            ),
                            textAlign: TextAlign.right,
                            style: AppTextStyles.caption.copyWith(
                              color: foreground.withValues(alpha: 0.55),
                            ),
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            comment.text,
                            textAlign: TextAlign.right,
                            style: AppTextStyles.bodyText.copyWith(
                              color: foreground,
                            ),
                            textDirection: typingDirectionOf(comment.text),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: foreground.withValues(alpha: 0.85),
                    backgroundImage: comment.authorAvatar.isEmpty
                        ? null
                        : NetworkImage(comment.authorAvatar),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
