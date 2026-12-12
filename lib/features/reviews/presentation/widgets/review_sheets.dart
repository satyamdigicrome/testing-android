import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/review_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/reviews/data/api_reviews_repository.dart';
import 'package:hywork/features/reviews/domain/review.dart';
import 'package:hywork/features/reviews/presentation/widgets/review_stars.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

Future<Review?> showReviewEditorSheet(
  BuildContext context, {
  required String title,
  required Future<Review> Function(int rating, String text) onSubmit,
  int initialRating = 0,
  String? initialText,
  bool editing = false,
}) => showModalBottomSheet<Review>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _ReviewEditor(
    title: title,
    onSubmit: onSubmit,
    initialRating: initialRating,
    initialText: initialText,
    editing: editing,
  ),
);

Future<Review?> showReviewReplySheet(
  BuildContext context, {
  required ApiReviewsRepository api,
  required Review review,
}) => showModalBottomSheet<Review>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _ReplyEditor(api: api, review: review),
);

class _ReviewEditor extends StatefulWidget {
  const _ReviewEditor({
    required this.title,
    required this.onSubmit,
    required this.initialRating,
    required this.initialText,
    required this.editing,
  });

  final String title;
  final Future<Review> Function(int rating, String text) onSubmit;
  final int initialRating;
  final String? initialText;
  final bool editing;

  @override
  State<_ReviewEditor> createState() => _ReviewEditorState();
}

class _ReviewEditorState extends State<_ReviewEditor> {
  late int _rating = widget.initialRating;
  late final _text = TextEditingController(text: widget.initialText ?? '');
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    if (_rating < 1) {
      AppToast.warning(context, ReviewStrings.pickRating);
      return;
    }
    setState(() => _saving = true);
    try {
      final review = await widget.onSubmit(_rating, _text.text);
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
  Widget build(BuildContext context) => _SheetFrame(
    title: widget.title,
    children: [
      Center(
        child: ReviewStars(
          rating: _rating.toDouble(),
          size: 36,
          onChanged: _saving
              ? null
              : (value) => setState(() => _rating = value),
        ),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _text,
        enabled: !_saving,
        minLines: 3,
        maxLines: 6,
        maxLength: ApiReviewsRepository.textMax,
        textAlign: TextAlign.right,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(hintText: ReviewStrings.reviewHint),
      ),
      const SizedBox(height: 12),
      AppButton(
        label: widget.editing ? ReviewStrings.save : ReviewStrings.submit,
        isLoading: _saving,
        onPressed: _saving ? null : _submit,
      ),
    ],
  );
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
    title: ReviewStrings.replyTitle,
    children: [
      if (widget.review.text != null)
        Text(
          widget.review.text!,
          textAlign: TextAlign.right,
          textDirection: TextDirection.ltr,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      const SizedBox(height: 12),
      TextField(
        controller: _text,
        enabled: !_saving,
        minLines: 2,
        maxLines: 5,
        maxLength: ApiReviewsRepository.textMax,
        textAlign: TextAlign.right,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(hintText: ReviewStrings.replyHint),
      ),
      const SizedBox(height: 12),
      AppButton(
        label: ReviewStrings.reply,
        isLoading: _saving,
        onPressed: _saving ? null : _submit,
      ),
    ],
  );
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      16,
      16,
      16,
      16 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTextStyles.bodyEmphasis,
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );
}
