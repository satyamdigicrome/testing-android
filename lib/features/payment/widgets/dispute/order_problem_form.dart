import 'dart:async';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/photo_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/media/media_compressor/media_compressor.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/features/payment/data/local_dispute_attachment_store.dart';
import 'package:hywork/features/payment/models/dispute_attachment.dart';
import 'package:hywork/features/payment/widgets/dispute/dispute_action_bar.dart';
import 'package:hywork/features/payment/widgets/dispute/dispute_attach_button.dart';
import 'package:hywork/features/payment/widgets/dispute/dispute_attachment_tile.dart';
import 'package:hywork/features/payment/widgets/dispute/dispute_thumb.dart';
import 'package:hywork/shared/widgets/app_textfield/app_field_error.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// A page to describe what went wrong with an order: one large panel with the
/// text and its attachments, and the bar that sends it.
class OrderProblemForm extends StatefulWidget {
  const OrderProblemForm({
    super.key,
    required this.heading,
    required this.hint,
    required this.requiredMessage,
    required this.actionLabel,
    required this.successMessage,
    required this.localNotice,
    required this.onSubmit,
    this.lengthMessage,
    this.minLength = 1,
    this.maxLength,
    this.failureMessage = ReceiptStrings.saveFailed,
    this.initialText,
    this.initialAttachments = const [],
    this.readOnly = false,
    this.photoLimit,
  }) : assert(maxLength == null || lengthMessage != null);
  final String heading,
      hint,
      requiredMessage,
      actionLabel,
      successMessage,
      localNotice;

  /// Shown when the text is shorter than [minLength] or longer than
  /// [maxLength].
  final String? lengthMessage;
  final int minLength;
  final int? maxLength;

  /// Null when [onSubmit] tells the user itself what went wrong.
  final String? failureMessage;
  final String? initialText;
  final List<DisputeAttachment> initialAttachments;
  final bool readOnly;

  /// The most photos to attach, when only photos can be; 0 for no attachments.
  /// Null allows any number of files of any type.
  final int? photoLimit;
  final Future<bool> Function(String, List<DisputeAttachment>) onSubmit;

  @override
  State<OrderProblemForm> createState() => _OrderProblemFormState();
}

class _OrderProblemFormState extends State<OrderProblemForm> {
  final _description = TextEditingController();
  final _focus = FocusNode();
  final _store = LocalDisputeAttachmentStore();
  final _attachments = <DisputeAttachment>[];
  bool _saved = false, _saving = false, _picking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _saved = widget.initialText != null;
    _description.text = widget.initialText ?? '';
    _attachments.addAll(widget.initialAttachments);
  }

  @override
  void dispose() {
    _description.dispose();
    _focus.dispose();
    if (!_saved) unawaited(_store.discard(List.of(_attachments)));
    super.dispose();
  }

  Future<List<({String path, String name, bool image})>> _pick(
    DisputeAttachmentSource source,
    int? remaining,
  ) async {
    switch (source) {
      case DisputeAttachmentSource.image:
        final picker = ImagePicker();
        final photos = remaining == 1
            ? [
                ?await picker.pickImage(
                  source: ImageSource.gallery,
                  requestFullMetadata: false,
                ),
              ]
            : await picker.pickMultiImage(
                limit: remaining,
                requestFullMetadata: false,
              );
        return [
          for (final photo in photos)
            (path: photo.path, name: photo.name, image: true),
        ];
      case DisputeAttachmentSource.file:
        final files = widget.photoLimit == null
            ? await FilePicker.pickFiles()
            : await FilePicker.pickFiles(
                type: FileType.custom,
                allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
              );
        return [
          for (final file in files)
            (
              path: file.xFile.path,
              name: file.name,
              image:
                  MediaCompressor.kindFor(file.name) ==
                  MediaCompressionKind.image,
            ),
        ];
    }
  }

  Future<void> _attach(DisputeAttachmentSource source) async {
    if (_picking || _saving || _saved || widget.readOnly) return;
    final limit = widget.photoLimit;
    final remaining = limit == null ? null : limit - _attachments.length;
    if (remaining != null && remaining < 1) {
      AppToast.warning(context, PhotoStrings.limit(limit!));
      return;
    }
    setState(() => _picking = true);
    try {
      final files = await _pick(source, remaining);
      if (!mounted) return;
      if (remaining != null && files.length > remaining) {
        AppToast.warning(context, PhotoStrings.limit(limit!));
      }
      for (final file in files.take(remaining ?? files.length)) {
        final copy = await _store.copy(
          path: file.path,
          name: file.name,
          isImage: file.image,
        );
        if (!mounted) {
          await _store.discard([copy]);
          return;
        }
        setState(() => _attachments.add(copy));
      }
    } catch (_) {
      if (mounted) AppToast.warning(context, ReceiptStrings.attachFailed);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _remove(DisputeAttachment attachment) {
    setState(() => _attachments.remove(attachment));
    unawaited(_store.discard([attachment]));
  }

  String? _problemWith(String text) {
    if (text.isEmpty) return widget.requiredMessage;
    final max = widget.maxLength;
    return text.length < widget.minLength || (max != null && text.length > max)
        ? widget.lengthMessage
        : null;
  }

  Future<void> _submit() async {
    if (_saving || _picking || _saved || widget.readOnly) return;
    final error = _problemWith(_description.text.trim());
    if (error != null) {
      setState(() => _error = error);
      _focus.requestFocus();
      return;
    }
    _focus.unfocus();
    setState(() => _saving = true);
    final saved = await widget.onSubmit(
      _description.text,
      List.unmodifiable(_attachments),
    );
    if (!mounted) return;
    setState(() {
      _saved = saved;
      _saving = false;
    });
    if (saved) {
      AppToast.success(context, widget.successMessage);
      Navigator.of(context).pop();
    } else if (widget.failureMessage case final message?) {
      AppToast.warning(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sending makes the order read-only for a moment; the bar stays and shows
    // the progress.
    final editable = _saving || (!_saved && !widget.readOnly);
    final enabled = editable && !_saving && !_picking;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return PopScope(
      canPop: !_saving,
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // The panel takes the height that is left. When too little is,
                // such as over the keyboard on a small phone, the page scrolls.
                final least =
                    250 * textScale +
                    (_attachments.isEmpty ? 0 : 90) +
                    (widget.localNotice.isEmpty ? 0 : 40 * textScale);
                return SingleChildScrollView(
                  child: SizedBox(
                    height: max(constraints.maxHeight, least),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            widget.heading,
                            textAlign: TextAlign.right,
                            style: AppTextStyles.button,
                            textDirection: TextDirection.rtl,
                          ),
                          const SizedBox(height: 12),
                          Expanded(child: _panel(enabled: enabled)),
                          if (widget.localNotice.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              widget.localNotice,
                              textAlign: TextAlign.right,
                              style: AppTextStyles.label.copyWith(
                                color: Theme.of(context).hintColor,
                              ),
                              textDirection: typingDirectionOf(
                                widget.localNotice,
                              ),
                            ),
                          ],
                          if (editable) ...[
                            const SizedBox(height: 10),
                            DisputeActionBar(
                              sendLabel: widget.actionLabel,
                              sending: _saving || _picking,
                              onSend: _submit,
                              attachButton: widget.photoLimit == 0
                                  ? null
                                  : DisputeAttachButton(
                                      onSelected: enabled ? _attach : null,
                                    ),
                              child: widget.maxLength == null
                                  ? null
                                  : _LengthCount(
                                      controller: _description,
                                      max: widget.maxLength!,
                                    ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel({required bool enabled}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final error = _error;
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: AppTheme.fieldBorderRadius,
        ),
        position: DecorationPosition.background,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: AppTheme.fieldBorderRadius,
            border: Border.all(
              color: error != null
                  ? colors.error
                  : _focus.hasFocus && enabled
                  ? colors.onSurface
                  : colors.outlineVariant,
              width: .8,
            ),
          ),
          child: child,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TypingDirection(
              controller: _description,
              builder: (context, controller, direction) => TextField(
                controller: controller,
                focusNode: _focus,
                readOnly: !enabled,
                expands: true,
                minLines: null,
                maxLines: null,
                textAlign: TextAlign.right,
                textAlignVertical: TextAlignVertical.top,
                textDirection: direction,
                style: AppTextStyles.body.copyWith(height: 1.7),
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(widget.maxLength),
                ],
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintTextDirection: TextDirection.rtl,
                  hintStyle: AppTextStyles.body.copyWith(
                    height: 1.7,
                    color: theme.hintColor,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                ),
              ),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: DefaultTextStyle.merge(
                style: AppTextStyles.label.copyWith(color: colors.error),
                maxLines: 2,
                child: AppFieldError(error),
              ),
            ),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _attachments.isEmpty
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: DisputeThumbStrip(
                      itemCount: _attachments.length,
                      itemBuilder: (context, index, size) {
                        final attachment = _attachments[index];
                        return DisputeAttachmentThumb(
                          key: ValueKey(attachment.path),
                          attachment: attachment,
                          size: size,
                          onRemove: enabled ? () => _remove(attachment) : null,
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// How much of the allowed length is written, at the left end of the bar.
class _LengthCount extends StatelessWidget {
  const _LengthCount({required this.controller, required this.max});

  final TextEditingController controller;
  final int max;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Align(
      alignment: Alignment.centerLeft,
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) => Text(
          '${AppStrings.persianDigits(value.text.trim().length)}'
          ' / ${AppStrings.persianDigits(max)}',
          maxLines: 1,
          overflow: TextOverflow.fade,
          softWrap: false,
          textDirection: TextDirection.ltr,
          style: AppTextStyles.label.copyWith(
            color: Theme.of(context).hintColor,
          ),
        ),
      ),
    ),
  );
}
