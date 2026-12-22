import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/cubit/conversation_cubit.dart';
import 'package:hywork/features/chat/cubit/voice_recording_cubit.dart';
import 'package:hywork/features/chat/widgets/chat_message_composer/chat_emoji_panel.dart';
import 'package:hywork/features/chat/widgets/chat_message_composer/chat_message_composer.dart';
import 'package:hywork/features/chat/widgets/chat_message_composer/chat_reply_bar.dart';
import 'package:hywork/features/chat/widgets/voice_recording_panel/voice_recording_panel.dart';

/// The [messages] with the message box, and any notices, around them.
class ConversationBody extends StatelessWidget {
  const ConversationBody({
    super.key,
    required this.conversation,
    required this.peerName,
    required this.messages,
    required this.recording,
    required this.messageController,
    required this.messageFocusNode,
    required this.onUnblock,
    required this.onCancelReply,
    required this.onCancelRecording,
    required this.onStopRecording,
    required this.onSendVoice,
    required this.onSend,
    required this.onCamera,
    required this.onRecord,
    required this.onEmoji,
    required this.onKeyboard,
    required this.onFiles,
    required this.onPhotos,
    this.composerEnabled = true,
  });
  final ConversationState conversation;
  final String peerName;
  final Widget messages;
  final VoiceRecordingState recording;
  final TextEditingController messageController;
  final FocusNode messageFocusNode;
  final bool composerEnabled;
  final VoidCallback onUnblock,
      onCancelReply,
      onCancelRecording,
      onStopRecording,
      onSendVoice,
      onSend,
      onCamera,
      onRecord,
      onEmoji,
      onKeyboard,
      onFiles,
      onPhotos;
  @override
  Widget build(BuildContext context) {
    final recordingActive = recording.phase != VoiceRecordingPhase.idle;
    final restriction = conversation.blocked
        ? null
        : conversation.restrictionLabel;
    final replyTo = conversation.replyTo;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          if (conversation.blocked)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      AppStrings.personBlocked,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.label,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  TextButton(
                    onPressed: onUnblock,
                    child: const Text(
                      AppStrings.unblockPerson,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          if (restriction != null && restriction.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  restriction,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.label,
                  textAlign: TextAlign.right,
                ),
              ),
            ),
          if (conversation.selectionMode)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  AppStrings.selectMessagesHelp,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.ltr,
                ),
              ),
            ),
          Expanded(child: messages),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: math.max(0, constraints.maxHeight - 60),
            ),
            child: SingleChildScrollView(
              child: recordingActive
                  ? VoiceRecordingPanel(
                      state: recording,
                      sending: conversation.sendingMedia,
                      onCancel: onCancelRecording,
                      onStop: onStopRecording,
                      onSend: onSendVoice,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (replyTo != null && composerEnabled)
                          ChatReplyBar(
                            message: replyTo,
                            peerName: peerName,
                            onCancel: onCancelReply,
                          ),
                        ChatMessageComposer(
                          controller: messageController,
                          focusNode: messageFocusNode,
                          onSend: onSend,
                          onCameraPressed: onCamera,
                          onRecord: onRecord,
                          onEmojiPressed: onEmoji,
                          onAttachmentPressed: onFiles,
                          onPhotosPressed: onPhotos,
                          onKeyboardRequested: onKeyboard,
                          enabled: composerEnabled,
                          busy: conversation.sendingMedia,
                          emojiVisible: conversation.emojiVisible,
                        ),
                      ],
                    ),
            ),
          ),
          if (conversation.emojiVisible &&
              MediaQuery.viewInsetsOf(context).bottom == 0 &&
              composerEnabled &&
              !recordingActive)
            ChatEmojiPanel(
              controller: messageController,
              height: math.min(280, math.max(0, constraints.maxHeight - 140)),
            ),
        ],
      ),
    );
  }
}
