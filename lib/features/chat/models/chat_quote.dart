enum ChatQuoteKind { reply, reaction }

/// What a reply or a reaction points at.
///
/// The server has no field for either, so the website keeps them inside the
/// message text as `↩ «quote»<mark>\n<body>`. The mark is an invisible
/// character telling the kind and whose message is quoted. The app has to read
/// and write the very same format, or one shows the other's as odd text.
class ChatQuote {
  const ChatQuote({
    required this.kind,
    required this.text,
    required this.ofSender,
    required this.body,
  });

  /// The server's limit, which the quote counts towards.
  static const maxMessageLength = 2000;

  /// The body that takes a reaction back.
  static const removedReaction = '✕';
  static const reactions = ['❤️', '😂', '😮', '😢', '👍', '🙏'];

  static const _imageMark = '📷';
  static const _emptyImage = 'عکس';
  static const _maxQuoteLength = 80;
  static final _format = RegExp('^↩ «([^\n]*)»([⁡-⁤])\n([\\s\\S]*)\$');

  final ChatQuoteKind kind;

  /// The quoted message, shortened.
  final String text;

  /// Whether the quoted message is by the same person as this one.
  final bool ofSender;

  /// What was written in reply, or the reaction's emoji.
  final String body;

  bool get isReaction => kind == ChatQuoteKind.reaction;

  bool get isImage => text.startsWith(_imageMark);

  static ChatQuote? parse(String message) {
    final match = _format.firstMatch(message);
    if (match == null) return null;
    final mark = match[2]!;
    final reaction = mark == '⁡' || mark == '⁢';
    return ChatQuote(
      kind: reaction ? ChatQuoteKind.reaction : ChatQuoteKind.reply,
      text: match[1]!,
      ofSender: mark == '⁡' || mark == '⁤',
      body: reaction ? match[3]!.trim() : match[3]!,
    );
  }

  /// How a message is quoted by the replies and reactions to it.
  static String summaryOf(String message, {required bool isImage}) {
    final body = (parse(message)?.body ?? message)
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final short = body.length > _maxQuoteLength
        ? '${body.substring(0, _maxQuoteLength - 1)}…'
        : body;
    if (!isImage) return short;
    return short.isEmpty ? '$_imageMark $_emptyImage' : '$_imageMark $short';
  }

  String encode() {
    final mark = switch (kind) {
      ChatQuoteKind.reaction => ofSender ? '⁡' : '⁢',
      ChatQuoteKind.reply => ofSender ? '⁤' : '⁣',
    };
    return '↩ «$text»$mark\n$body';
  }
}
