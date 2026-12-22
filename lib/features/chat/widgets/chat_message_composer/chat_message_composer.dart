import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// The message box: a camera button, the text, and the ways to attach
/// something, which give way to the send button once there is text.
class ChatMessageComposer extends StatelessWidget {
  const ChatMessageComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.onCameraPressed,
    required this.onEmojiPressed,
    required this.onAttachmentPressed,
    required this.onPhotosPressed,
    required this.onRecord,
    required this.onKeyboardRequested,
    this.enabled = true,
    this.busy = false,
    this.emojiVisible = false,
  });

  static const _height = 46.0;
  static const _actionWidth = 36.0;

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend,
      onCameraPressed,
      onEmojiPressed,
      onAttachmentPressed,
      onPhotosPressed,
      onRecord,
      onKeyboardRequested;
  final bool enabled;

  /// Whether photos are being prepared. Writing goes on meanwhile.
  final bool busy;
  final bool emojiVisible;

  Widget _action(String tooltip, String icon, VoidCallback onPressed) =>
      IconButton(
        tooltip: tooltip,
        onPressed: enabled ? onPressed : null,
        constraints: const BoxConstraints.tightFor(
          width: _actionWidth,
          height: _height,
        ),
        padding: EdgeInsets.zero,
        // Android otherwise widens every button to 48, which spreads the
        // icons apart.
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: AppIcon(icon, size: 24),
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      bottom: !emojiVisible,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
        child: Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(_height / 2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _CameraButton(
                busy: busy,
                onPressed: enabled && !busy ? onCameraPressed : null,
              ),
              Expanded(child: _field(context)),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: value.text.trim().isEmpty
                      ? [
                          _action(
                            AppStrings.recordVoice,
                            AppIcons.microphone,
                            onRecord,
                          ),
                          _action(
                            AppStrings.photosVideos,
                            AppIcons.image,
                            onPhotosPressed,
                          ),
                          _emojiAction(),
                          _action(
                            AppStrings.attachFile,
                            AppIcons.addCircle,
                            onAttachmentPressed,
                          ),
                          const SizedBox(width: 6),
                        ]
                      : [
                          _emojiAction(),
                          _SendButton(onPressed: enabled ? onSend : null),
                        ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emojiAction() => _action(
    emojiVisible ? AppStrings.keyboard : AppStrings.emoji,
    emojiVisible ? AppIcons.keyboard : AppIcons.emoji,
    onEmojiPressed,
  );

  Widget _field(BuildContext context) => TypingDirection(
    controller: controller,
    builder: (context, controller, direction) => TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      textDirection: direction,
      textAlign: TextAlign.right,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
      minLines: 1,
      maxLines: 5,
      onTap: onKeyboardRequested,
      style: AppTextStyles.bodyText,
      decoration: InputDecoration(
        hintText: ChatStrings.messageHint,
        hintTextDirection: TextDirection.rtl,
        hintMaxLines: 1,
        hintStyle: AppTextStyles.bodyText.copyWith(
          color: Theme.of(context).hintColor,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.fromLTRB(4, 12, 8, 12),
      ),
    ),
  );
}

class _CameraButton extends StatelessWidget {
  const _CameraButton({required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(5),
    child: SizedBox.square(
      dimension: ChatMessageComposer._height - 10,
      child: Material(
        color: AppColors.chatOwnBubble,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: AppStrings.camera,
          onPressed: onPressed,
          padding: EdgeInsets.zero,
          icon: busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              : const AppIcon(
                  AppIcons.composerCamera,
                  size: 20,
                  color: AppColors.white,
                ),
        ),
      ),
    ),
  );
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(5),
    child: SizedBox(
      width: 54,
      height: ChatMessageComposer._height - 10,
      child: Material(
        color: AppColors.chatOwnBubble,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: AppStrings.sendMessage,
          onPressed: onPressed,
          padding: EdgeInsets.zero,
          icon: const AppIcon(AppIcons.send, size: 20, color: AppColors.white),
        ),
      ),
    ),
  );
}
