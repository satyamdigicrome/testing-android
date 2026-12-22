import 'package:hywork/shared/widgets/calendar/app_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:hywork/core/localization/strings/post_detail_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class PublishedPostContent extends StatefulWidget {
  const PublishedPostContent({
    super.key,
    required this.post,
    this.serviceLayout = false,
  });
  final PostItem post;
  final bool serviceLayout;
  @override
  State<PublishedPostContent> createState() => _PublishedPostContentState();
}

class _PublishedPostContentState extends State<PublishedPostContent> {
  late final quill.QuillController _caption;
  late final TextDirection _captionDirection;
  final _focus = FocusNode();
  final _scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    _caption = quill.QuillController(
      document: widget.post.captionDelta.isEmpty
          ? (quill.Document()..insert(0, widget.post.caption))
          : quill.Document.fromJson(widget.post.captionDelta),
      selection: const TextSelection.collapsed(offset: 0),
      readOnly: true,
    );
    _captionDirection = typingDirectionOf(widget.post.caption);
    // The editor reads left and right as start and end, so the start is what
    // keeps Persian on the right.
    _caption.document.format(
      0,
      _caption.document.length,
      _captionDirection == TextDirection.rtl
          ? quill.Attribute.leftAlignment
          : quill.Attribute.rightAlignment,
    );
  }

  @override
  void dispose() {
    _caption.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post, theme = Theme.of(context);
    final tags = post.details.tags;
    final schedule = post.details.schedule;
    final captionStyle = AppTextStyles.body.copyWith(
      fontFamily: 'ProfileCard',
      fontFamilyFallback: const [
        AppTextStyles.fontFamily,
        'Apple Color Emoji',
        'Noto Color Emoji',
      ],
      fontSize: 12,
      height: 1.25,
      color: theme.colorScheme.onSurface,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            post.title,
            textAlign: TextAlign.right,
            style: widget.serviceLayout
                ? AppTextStyles.postHeading.copyWith(
                    fontWeight: AppTextStyles.bold,
                  )
                : AppTextStyles.postPageTitle,
            textDirection: typingDirectionOf(post.title),
          ),
          const SizedBox(height: 16),
          if (widget.serviceLayout) ...[
            const Text(
              PostDetailStrings.serviceDescription,
              textAlign: TextAlign.right,
              style: AppTextStyles.sectionTitle,
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(height: 10),
          ],
          Localizations.override(
            context: context,
            delegates: const [quill.FlutterQuillLocalizations.delegate],
            child: Directionality(
              textDirection: _captionDirection,
              child: quill.QuillEditor.basic(
                controller: _caption,
                focusNode: _focus,
                scrollController: _scroll,
                config: quill.QuillEditorConfig(
                  scrollable: false,
                  enableInteractiveSelection: false,
                  padding: EdgeInsets.zero,
                  customStyles: quill.DefaultStyles(
                    paragraph: quill.DefaultTextBlockStyle(
                      captionStyle,
                      quill.HorizontalSpacing.zero,
                      quill.VerticalSpacing.zero,
                      quill.VerticalSpacing.zero,
                      null,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!widget.serviceLayout && tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              tags.map((tag) => '#$tag').join(' '),
              textDirection: typingDirectionOf(tags.first),
              textAlign: TextAlign.right,
              style: captionStyle,
            ),
          ],
          if (schedule != null) ...[
            const SizedBox(height: 12),
            Text(
              PostDetailStrings.scheduledFor(
                formatSolarDate(schedule.startsAt),
              ),

              textAlign: TextAlign.right,
              textDirection: TextDirection.ltr,
            ),
          ],
        ],
      ),
    );
  }
}
