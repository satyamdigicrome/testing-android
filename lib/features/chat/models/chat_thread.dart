import 'package:hywork/features/chat/models/backend_chat.dart';
import 'package:hywork/features/chat/models/chat_message.dart';
import 'package:hywork/features/chat/models/chat_quote.dart';

/// The emoji each side put on a message.
class ChatReactions {
  const ChatReactions({this.mine, this.theirs});

  final String? mine, theirs;

  bool get isEmpty => mine == null && theirs == null;

  /// One of each emoji, as they are drawn on the message.
  List<String> get emojis => {?theirs, ?mine}.toList();
}

/// A message as drawn: what it replies to, the reactions to it and its place
/// among the messages sent together with it.
class ChatThreadEntry {
  const ChatThreadEntry({
    required this.message,
    required this.reactions,
    required this.startsGroup,
    required this.endsGroup,
    required this.showsTime,
    this.reply,
    this.replyTarget,
  });

  final ChatMessage message;
  final ChatReactions reactions;
  final bool startsGroup, endsGroup;

  /// Whether the date and time are written above the message.
  final bool showsTime;
  final ChatQuote? reply;

  /// The quoted message, or null when it is not loaded or was deleted.
  final ChatMessage? replyTarget;

  String get body => reply?.body ?? message.text;

  bool get isSystem => message.type == BackendChatMessageType.system;
}

/// Turns the raw messages, where replies and reactions are ordinary messages,
/// into what is drawn.
List<ChatThreadEntry> buildChatThread(
  List<ChatMessage> messages, {
  Map<String, String?> pendingReactions = const {},
}) {
  final quotes = [for (final message in messages) message.quote];
  final summaries = <int, String>{};
  String summaryOf(int index) =>
      summaries[index] ??= messages[index].quoteSummary;

  int? targetOf(int index) {
    final quote = quotes[index]!;
    final quotesMine = quote.ofSender == messages[index].isMine;
    for (var i = index - 1; i >= 0; i--) {
      final candidate = messages[i];
      if (!candidate.deleted &&
          candidate.isMine == quotesMine &&
          quotes[i]?.isReaction != true &&
          summaryOf(i) == quote.text) {
        return i;
      }
    }
    return null;
  }

  final mine = <String, String?>{};
  final theirs = <String, String?>{};
  final targets = <int, ChatMessage>{};
  final shown = <int>[];
  for (var i = 0; i < messages.length; i++) {
    if (messages[i].deleted) continue;
    final quote = quotes[i];
    final target = quote == null ? null : targetOf(i);
    if (quote == null || !quote.isReaction) {
      if (target != null) targets[i] = messages[target];
      shown.add(i);
    } else if (target != null) {
      (messages[i].isMine ? mine : theirs)[messages[target].id] =
          quote.body.isEmpty || quote.body == ChatQuote.removedReaction
          ? null
          : quote.body;
    }
  }
  mine.addAll(pendingReactions);

  bool showsTime(int position) {
    if (position == 0) return true;
    final before = messages[shown[position - 1]].sentAt;
    final now = messages[shown[position]].sentAt;
    return now.difference(before) >= const Duration(hours: 1) ||
        now.toLocal().day != before.toLocal().day;
  }

  bool joinsPrevious(int position) =>
      position > 0 &&
      position < shown.length &&
      !showsTime(position) &&
      quotes[shown[position]] == null &&
      messages[shown[position]].isMine ==
          messages[shown[position - 1]].isMine &&
      messages[shown[position]].type != BackendChatMessageType.system &&
      messages[shown[position - 1]].type != BackendChatMessageType.system;

  return List.unmodifiable([
    for (final (position, index) in shown.indexed)
      ChatThreadEntry(
        message: messages[index],
        reply: quotes[index],
        replyTarget: targets[index],
        reactions: ChatReactions(
          mine: mine[messages[index].id],
          theirs: theirs[messages[index].id],
        ),
        startsGroup: !joinsPrevious(position),
        endsGroup: !joinsPrevious(position + 1),
        showsTime: showsTime(position),
      ),
  ]);
}
