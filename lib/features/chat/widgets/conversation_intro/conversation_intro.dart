import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/widgets/chat_avatar/chat_avatar.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// Who the chat is with, above its very first message.
class ConversationIntro extends StatelessWidget {
  const ConversationIntro({
    super.key,
    required this.conversation,
    this.onViewProfile,
    this.note,
  });

  final ChatConversation conversation;
  final VoidCallback? onViewProfile;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hint = Theme.of(context).hintColor;
    final username = conversation.username?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ChatAvatar(image: conversation.avatarAsset, size: 92),
          const SizedBox(height: 12),
          Text(
            conversation.name,
            textAlign: TextAlign.center,
            textDirection: typingDirectionOf(conversation.name),
            style: AppTextStyles.pageTitleBold,
          ),
          if (username.isNotEmpty && username != conversation.name)
            Text(
              username,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: AppTextStyles.label.copyWith(color: hint),
            ),
          if (onViewProfile != null) ...[
            const SizedBox(height: 14),
            TextButton(
              onPressed: onViewProfile,
              style: TextButton.styleFrom(
                backgroundColor: colors.surfaceContainerHighest,
                foregroundColor: colors.onSurface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                ChatStrings.viewProfile,
                style: AppTextStyles.labelEmphasis,
              ),
            ),
          ],
          if (note != null) ...[
            const SizedBox(height: 20),
            Text(
              note!,
              textAlign: TextAlign.center,
              style: AppTextStyles.label.copyWith(color: hint),
            ),
          ],
        ],
      ),
    );
  }
}
