import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_message.dart';
import 'package:hywork/features/chat/utils/chat_message_labels.dart';
import 'package:hywork/features/chat/widgets/chat_message_bubble/chat_photo.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// Shows over the message box which message is being replied to.
class ChatReplyBar extends StatelessWidget {
  const ChatReplyBar({
    super.key,
    required this.message,
    required this.peerName,
    required this.onCancel,
  });

  final ChatMessage message;
  final String peerName;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = chatQuoteLabel(message.quoteSummary);
    final photo = chatPhotoSource(message);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.dividerColor, width: .5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
        child: Row(
          children: [
            IconButton(
              tooltip: ChatStrings.cancelReply,
              onPressed: onCancel,
              icon: const AppIcon(AppIcons.close, size: 20),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ChatStrings.replyingTo(
                      message.isMine ? ChatStrings.yourself : peerName,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.labelEmphasis,
                  ),
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    textDirection: typingDirectionOf(text),
                    style: AppTextStyles.label.copyWith(color: theme.hintColor),
                  ),
                ],
              ),
            ),
            if (photo != null) ...[
              const SizedBox(width: 10),
              SizedBox.square(
                dimension: 40,
                child: FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: ChatPhoto(
                    source: photo,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
