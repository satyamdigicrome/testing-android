import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';
import 'package:url_launcher/url_launcher.dart';

/// Message text with its web links opening on a tap.
class ChatMessageText extends StatefulWidget {
  const ChatMessageText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<ChatMessageText> createState() => _ChatMessageTextState();
}

class _ChatMessageTextState extends State<ChatMessageText> {
  static final _link = RegExp(r'https?://[^\s]+');

  final _recognizers = <TapGestureRecognizer>[];
  late List<InlineSpan> _spans = _buildSpans();

  @override
  void didUpdateWidget(ChatMessageText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text == widget.text) return;
    _disposeRecognizers();
    _spans = _buildSpans();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  List<InlineSpan> _buildSpans() {
    final spans = <InlineSpan>[];
    widget.text.splitMapJoin(
      _link,
      onMatch: (match) {
        final link = match[0]!;
        final uri = Uri.tryParse(link);
        final recognizer = TapGestureRecognizer()
          ..onTap = uri == null
              ? null
              : () => launchUrl(uri, mode: LaunchMode.externalApplication);
        _recognizers.add(recognizer);
        spans.add(
          TextSpan(
            text: link,
            style: AppTextStyles.latinDigits.copyWith(
              decoration: TextDecoration.underline,
            ),
            recognizer: recognizer,
          ),
        );
        return '';
      },
      onNonMatch: (text) {
        if (text.isNotEmpty) spans.add(TextSpan(text: text));
        return '';
      },
    );
    return spans;
  }

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(children: _spans),
    style: widget.style,
    textDirection: typingDirectionOf(widget.text),
    textAlign: TextAlign.start,
  );
}
