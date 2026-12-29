import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/features/chat/models/backend_chat.dart';
import 'package:hywork/features/chat/models/chat_message.dart';
import 'package:hywork/features/chat/models/chat_quote.dart';
import 'package:hywork/features/work_timer/domain/work_timer_message.dart';

/// The line the chat list shows for a chat's last message.
String chatMessagePreview(ChatMessage? message) {
  if (message == null || !BackendChatMessageType.known.contains(message.type)) {
    return AppStrings.noMessages;
  }
  if (message.deleted) return ChatStrings.messageDeleted;
  final quote = message.quote;
  final preview = quote != null && quote.isReaction
      ? quote.body == ChatQuote.removedReaction
            ? ChatStrings.reactionRemoved
            : ChatStrings.reactedTo(quote.body, chatQuoteLabel(quote.text))
      : _content(message);
  return message.isMine && message.type != BackendChatMessageType.system
      ? ChatStrings.fromMe(preview)
      : preview;
}

String _content(ChatMessage message) {
  if (message.location != null) {
    return '${ChatLocation.mark} ${message.location!.address}';
  }
  if (message.hasImage) return message.quoteSummary;
  final body = message.body.trim();
  final work = WorkTimerMessage.fromText(body);
  if (work != null) return '${WorkTimerMessage.mark} ${work.title}';
  return body.isEmpty ? AppStrings.noMessages : body;
}

/// Leaves the map link out of a quoted location, and the part for the app out
/// of a work timer's message.
String chatQuoteLabel(String quote) => quote.startsWith(ChatLocation.mark)
    ? quote.split(' https://').first
    : quote.startsWith(WorkTimerMessage.mark)
    ? WorkTimerMessage.quote(quote)
    : quote;
