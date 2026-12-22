import 'package:flutter/material.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/localization/strings/photo_strings.dart';
import 'package:hywork/core/localization/strings/review_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/posts/presentation/widgets/common/seller_avatar.dart';
import 'package:hywork/features/reviews/data/api_reviews_repository.dart';
import 'package:hywork/features/reviews/domain/review.dart';
import 'package:hywork/features/reviews/presentation/widgets/review_stars.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/shared/widgets/photo_attachments/photo_attachments.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

typedef ReviewSubmit = Future<Review> Function(
  int rating,
  String text,
  List<String> photos,
);

Future<Review?> showReviewEditorSheet(
  BuildContext context, {
  required ApiReviewsRepository api,
  required String subject,
  String? subjectImage,
  required ReviewSubmit onSubmit,
  int initialRating = 0,
  String? initialText,
  List<String> initialPhotos = const [],
  bool editing = false,
}) => showAppBottomSheet<Review>(
  context,
  isScrollControlled: true,
  builder: (_) => _ReviewEditor(
    api: api,
    subject: subject,
    subjectImage: subjectImage,
    onSubmit: onSubmit,
    initialRating: initialRating,
    initialText: initialText,
    initialPhotos: initialPhotos,
    editing: editing,
  ),
);

Future<Review?> showReviewReplySheet(
  BuildContext context, {
  required ApiReviewsRepository api,
  required Review review,
}) => showAppBottomSheet<Review>(
  context,
  isScrollControlled: true,
  builder: (_) => _ReplyEditor(api: api, review: review),
);

class _ReviewEditor extends StatefulWidget {
  const _ReviewEditor({
    required this.api,
    required this.subject,
    required this.subjectImage,
    required this.onSubmit,
    required this.initialRating,
    required this.initialText,
    required this.initialPhotos,
    required this.editing,
  });

  final ApiReviewsRepository api;
  final String subject;
  final String? subjectImage;
  final ReviewSubmit onSubmit;
  final int initialRating;
  final String? initialText;
  final List<String> initialPhotos;
  final bool editing;

  @override
  State<_ReviewEditor> createState() => _ReviewEditorState();
}

class _ReviewEditorState extends State<_ReviewEditor> {
  late int _rating = widget.initialRating;
  late final _text = TextEditingController(text: widget.initialText ?? '');
  late final _photos = [
    for (final url in widget.initialPhotos) PhotoAttachment.remote(url),
  ];
  bool _saving = false, _picking = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _addPhotos() async {
    if (_saving || _picking) return;
    setState(() => _picking = true);
    try {
      final photos = await pickPhotoAttachments(
        remaining: ApiReviewsRepository.photosMax - _photos.length,
      );
      if (mounted) setState(() => _photos.addAll(photos));
    } catch (_) {
      if (mounted) AppToast.warning(context, PhotoStrings.pickFailed);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _submit() async {
    if (_saving || _picking) return;
    if (_rating < 1) {
      AppToast.warning(context, ReviewStrings.pickRating);
      return;
    }
    setState(() => _saving = true);
    try {
      final photos = await uploadPhotoAttachments(
        _photos,
        widget.api.uploadPhoto,
      );
      final review = await widget.onSubmit(_rating, _text.text, photos);
      if (!mounted) return;
      AppToast.success(context, ReviewStrings.saved);
      Navigator.of(context).pop(review);
    } on OrdersApiException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppToast.warning(context, error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppToast.warning(context, ReviewStrings.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hint = AppTextStyles.label.copyWith(
      color: scheme.onSurface.withValues(alpha: .6),
    );
    final canAdd =
        !_saving &&
        !_picking &&
        _photos.length < ApiReviewsRepository.photosMax;
    return _SheetFrame(
      onDone: _submit,
      saving: _saving,
      doneLabel: widget.editing ? ReviewStrings.save : ReviewStrings.submit,
      children: [
        Center(
          child: SellerAvatar(
            size: 88,
            name: widget.subject,
            asset: widget.subjectImage ?? '',
          ),
        ),
        const SizedBox(height: 10),
        Text(
          widget.subject,
          style: AppTextStyles.bodyEmphasis,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Center(
          child: ReviewStars(
            rating: _rating.toDouble(),
            size: 34,
            emptyColor: scheme.onSurface,
            onChanged: _saving
                ? null
                : (value) => setState(() => _rating = value),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          ReviewStrings.rateHint,
          style: hint,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 18),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: scheme.onSurface),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TypingDirection(
                controller: _text,
                builder: (context, controller, direction) => TextField(
                  controller: controller,
                  enabled: !_saving,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: ApiReviewsRepository.textMax,
                  textAlign: TextAlign.right,
                  textDirection: direction,
                  decoration: const InputDecoration(
                    hintText: ReviewStrings.reviewHint,
                    hintTextDirection: TextDirection.rtl,
                    counterText: '',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                  ),
                ),
              ),
              if (_photos.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: PhotoAttachmentStrip(
                    photos: _photos,
                    onRemove: _saving
                        ? null
                        : (photo) => setState(() => _photos.remove(photo)),
                  ),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: PhotoStrings.add,
                  onPressed: canAdd ? _addPhotos : null,
                  icon: _picking
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const AppIcon(AppIcons.camera, size: 22),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          ReviewStrings.commentHint,
          style: hint,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }
}

class _ReplyEditor extends StatefulWidget {
  const _ReplyEditor({required this.api, required this.review});

  final ApiReviewsRepository api;
  final Review review;

  @override
  State<_ReplyEditor> createState() => _ReplyEditorState();
}

class _ReplyEditorState extends State<_ReplyEditor> {
  late final _text = TextEditingController(
    text: widget.review.sellerReply?.text ?? '',
  );
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || _text.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final review = await widget.api.reply(widget.review.id, _text.text);
      if (!mounted) return;
      AppToast.success(context, ReviewStrings.replySaved);
      Navigator.of(context).pop(review);
    } on OrdersApiException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppToast.warning(context, error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppToast.warning(context, ReviewStrings.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) => _SheetFrame(
    onDone: _submit,
    saving: _saving,
    doneLabel: ReviewStrings.reply,
    children: [
      const Text(
        ReviewStrings.replyTitle,
        style: AppTextStyles.bodyEmphasis,
        textAlign: TextAlign.right,
        textDirection: TextDirection.rtl,
      ),
      if (widget.review.text != null) ...[
        const SizedBox(height: 12),
        Text(
          widget.review.text!,
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
      const SizedBox(height: 16),
      TypingDirection(
        controller: _text,
        builder: (context, controller, direction) => TextField(
          controller: controller,
          enabled: !_saving,
          minLines: 3,
          maxLines: 6,
          maxLength: ApiReviewsRepository.textMax,
          textAlign: TextAlign.right,
          textDirection: direction,
          decoration: const InputDecoration(
            hintText: ReviewStrings.replyHint,
            hintTextDirection: TextDirection.rtl,
            counterText: '',
          ),
        ),
      ),
    ],
  );
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.children,
    required this.onDone,
    required this.doneLabel,
    required this.saving,
  });

  final List<Widget> children;
  final VoidCallback onDone;
  final String doneLabel;
  final bool saving;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSheetHandle(),
          const SizedBox(height: 18),
          ...children,
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: CreatePostStrings.cancel,
                  variant: AppButtonVariant.outlined,
                  onPressed: saving ? null : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: doneLabel,
                  isLoading: saving,
                  onPressed: onDone,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
