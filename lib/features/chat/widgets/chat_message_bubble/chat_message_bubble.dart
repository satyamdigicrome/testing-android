import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_message.dart';
import 'package:hywork/features/chat/models/chat_thread.dart';
import 'package:hywork/features/chat/widgets/chat_message_bubble/chat_attachment_view.dart';
import 'package:hywork/features/chat/widgets/chat_message_bubble/chat_location_view.dart';
import 'package:hywork/features/chat/widgets/chat_message_bubble/chat_message_text.dart';
import 'package:hywork/features/chat/widgets/chat_message_bubble/chat_photo.dart';
import 'package:hywork/features/work_timer/domain/work_timer_message.dart';
import 'package:hywork/features/work_timer/presentation/widgets/work_timer_message_view.dart';

/// What a message holds: text in a bubble, a photo of its own shape, or a few
/// large emoji. Messages sent together have flat corners where they meet.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({super.key, required this.entry, this.onOpen});

  static const _round = Radius.circular(20);
  static const _flat = Radius.circular(5);
  static final _emojiOnly = RegExp(
    r'^(?:\p{Extended_Pictographic}|\p{Emoji_Modifier}|\p{Regional_Indicator}|'
    r'[‍️⃣\s])+$',
    unicode: true,
  );

  final ChatThreadEntry entry;

  /// Called before something in the message opens another screen or app.
  final VoidCallback? onOpen;

  static double maxWidth(BuildContext context) =>
      math.min(420, MediaQuery.sizeOf(context).width * .7);

  static bool _isLargeEmoji(String body) =>
      body.characters.length <= 3 && _emojiOnly.hasMatch(body);

  @override
  Widget build(BuildContext context) {
    final message = entry.message;
    final mine = message.isMine;
    final colors = Theme.of(context).colorScheme;
    final foreground = mine ? AppColors.white : colors.onSurface;
    final photo = chatPhotoSource(message);
    final body = entry.body.trim();
    final attachment = photo == null ? message.attachment : null;
    final work = photo == null ? WorkTimerMessage.fromText(body) : null;
    final top = entry.startsGroup ? _round : _flat;
    final bottom = entry.endsGroup ? _round : _flat;
    BorderRadius corners(Radius top, Radius bottom) => BorderRadius.only(
      topLeft: mine ? _round : top,
      bottomLeft: mine ? _round : bottom,
      topRight: mine ? top : _round,
      bottomRight: mine ? bottom : _round,
    );

    Widget bubble(
      Widget child, {
      EdgeInsets? padding,
      bool underPhoto = false,
    }) => Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: mine ? AppColors.chatOwnBubble : colors.surfaceContainerHighest,
        borderRadius: corners(underPhoto ? _flat : top, bottom),
      ),
      child: child,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        spacing: 2,
        children: [
          if (photo != null)
            ChatPhoto(
              source: photo,
              borderRadius: corners(top, body.isEmpty ? bottom : _flat),
              sending: message.deliveryStatus == ChatDeliveryStatus.sending,
            ),
          if (attachment != null)
            bubble(
              ChatAttachmentView(
                id: message.id,
                attachment: attachment,
                foreground: foreground,
                onOpen: onOpen,
              ),
            ),
          if (message.location != null)
            bubble(
              ChatLocationView(
                location: message.location!,
                foreground: foreground,
                onOpen: onOpen,
              ),
              padding: const EdgeInsets.all(10),
            )
          else if (work != null)
            bubble(
              WorkTimerMessageView(message: work, foreground: foreground),
              padding: const EdgeInsets.all(12),
            )
          else if (body.isNotEmpty)
            photo == null && _isLargeEmoji(body)
                ? Text(
                    body,
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.messageEmoji,
                  )
                : bubble(
                    ChatMessageText(
                      body,
                      style: AppTextStyles.messageBody.copyWith(
                        color: foreground,
                      ),
                    ),
                    underPhoto: photo != null,
                  ),
        ],
      ),
    );
  }
}
