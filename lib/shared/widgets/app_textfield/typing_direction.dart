import 'package:flutter/widgets.dart';

final _letter = RegExp(r'\p{L}', unicode: true);
final _digit = RegExp(r'\p{Nd}', unicode: true);
final _rtlLetter = RegExp(r'[֐-ࣿיִ-﷿ﹰ-ﻼ]');

/// The direction [text] is written in, taken from its first letter. Text with
/// only digits runs left to right; anything else counts as Persian.
TextDirection typingDirectionOf(String text) {
  final letter = _letter.stringMatch(text);
  if (letter != null) {
    return _rtlLetter.hasMatch(letter) ? TextDirection.rtl : TextDirection.ltr;
  }
  return _digit.hasMatch(text) ? TextDirection.ltr : TextDirection.rtl;
}

/// Whether [text] starts with a Latin (English) letter, so it should run
/// from the left edge. Digits alone do not count.
bool startsWithLatinLetter(String text) {
  final letter = _letter.stringMatch(text);
  return letter != null && !_rtlLetter.hasMatch(letter);
}

/// Builds a right-aligned text input with an RTL paragraph direction. This
/// keeps the insertion cursor at the left edge for both Persian and Latin text.
///
/// Pass the [controller] handed to [builder] to the input. It is [controller]
/// when given, otherwise one created here with [initialText].
class TypingDirection extends StatefulWidget {
  const TypingDirection({
    super.key,
    this.controller,
    this.initialText,
    required this.builder,
  }) : assert(controller == null || initialText == null);

  final TextEditingController? controller;
  final String? initialText;
  final Widget Function(
    BuildContext context,
    TextEditingController controller,
    TextDirection direction,
  )
  builder;

  @override
  State<TypingDirection> createState() => _TypingDirectionState();
}

class _TypingDirectionState extends State<TypingDirection> {
  TextEditingController? _own;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(TypingDirection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    _attach();
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _attach() {
    _controller =
        widget.controller ??
        (_own ??= TextEditingController(text: widget.initialText));
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _controller, TextDirection.rtl);
}
