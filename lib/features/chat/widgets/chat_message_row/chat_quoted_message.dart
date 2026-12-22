import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_thread.dart';
import 'package:hywork/features/chat/utils/chat_message_labels.dart';
import 'package:hywork/features/chat/widgets/chat_message_bubble/chat_photo.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// The message a reply answers, small and muted above it.
class ChatQuotedMessage extends StatelessWidget {
  const ChatQuotedMessage({
    super.key,
    required this.entry,
    required this.peerName,
    required this.onTap,
  });

  final ChatThreadEntry entry;
  final String peerName;
  final VoidCallback onTap;

  String get _title {
    final ofSender = entry.reply!.ofSender;
    if (entry.message.isMine) {
      return ofSender
          ? ChatStrings.youRepliedToYourself
          : ChatStrings.youRepliedTo(peerName);
    }
    return ofSender
        ? ChatStrings.repliedToThemselves(peerName)
        : ChatStrings.repliedToYou(peerName);
  }

  @override
  Widget build(BuildContext context) {
    final mine = entry.message.isMine;
    final colors = Theme.of(context).colorScheme;
    final hint = Theme.of(context).hintColor;
    final text = chatQuoteLabel(entry.reply!.text);
    final target = entry.replyTarget;
    final photo = target == null ? null : chatPhotoSource(target);
    final bar = Container(
      width: 3,
      decoration: BoxDecoration(
        color: colors.outline,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    final quote = Flexible(
      child: Opacity(
        opacity: .7,
        child: photo != null
            ? SizedBox(
                width: 84,
                height: 104,
                child: FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: ChatPhoto(
                    source: photo,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              )
            : Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: typingDirectionOf(text),
                  style: AppTextStyles.label.copyWith(color: colors.onSurface),
                ),
              ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              _title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.chatNote.copyWith(color: hint),
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: mine ? [quote, bar] : [bar, quote],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
