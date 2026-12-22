import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/features/chat/models/chat_message.dart';
import 'package:hywork/features/chat/utils/save_chat_photo.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// Where a message's photo is: the file it was sent from while the chat is
/// open, or its web address.
String? chatPhotoSource(ChatMessage message) {
  final attachment = message.attachment;
  if (attachment != null && attachment.type == ChatAttachmentType.image) {
    return attachment.path;
  }
  final url = message.imageUrl?.trim() ?? '';
  return url.isEmpty ? null : url;
}

ImageProvider _photoProvider(String source) =>
    Uri.tryParse(source)?.scheme.startsWith('http') == true
    ? NetworkImage(source)
    : FileImage(File(source));

class ChatPhoto extends StatelessWidget {
  const ChatPhoto({
    super.key,
    required this.source,
    required this.borderRadius,
    this.sending = false,
  });

  static const _placeholderSize = Size(200, 240);

  final String source;
  final BorderRadius borderRadius;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget placeholder({Widget? child}) => Container(
      width: _placeholderSize.width,
      height: _placeholderSize.height,
      alignment: Alignment.center,
      color: colors.surfaceContainerHighest,
      child: child,
    );
    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: 90,
              minHeight: 90,
              maxWidth: 240,
              maxHeight: 320,
            ),
            child: Image(
              image: _photoProvider(source),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              frameBuilder: (_, image, frame, synchronous) =>
                  frame == null && !synchronous ? placeholder() : image,
              errorBuilder: (_, _, _) => placeholder(
                child: const AppIcon(AppIcons.imageUnavailable, size: 32),
              ),
            ),
          ),
          if (sending)
            const Positioned.fill(
              child: ColoredBox(
                color: AppColors.photoScrim,
                child: Center(
                  child: SizedBox.square(
                    dimension: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

void openChatPhoto(BuildContext context, String source) {
  Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => _ChatPhotoViewer(source: source)),
  );
}

class _ChatPhotoViewer extends StatelessWidget {
  const _ChatPhotoViewer({required this.source});

  final String source;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.black,
    appBar: AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.black,
      foregroundColor: AppColors.white,
      leading: Builder(
        builder: (context) => IconButton(
          tooltip: ChatStrings.download,
          onPressed: () => saveChatPhoto(context, source),
          icon: const AppIcon(AppIcons.download, color: AppColors.white),
        ),
      ),
      actions: [
        IconButton(
          tooltip: AppStrings.back,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const AppIcon(
            AppIcons.backRight,
            size: AppIcons.backSize,
            color: AppColors.white,
          ),
        ),
      ],
    ),
    body: SizedBox.expand(
      child: InteractiveViewer(
        maxScale: 5,
        child: Image(
          image: _photoProvider(source),
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Center(
            child: AppIcon(
              AppIcons.imageUnavailable,
              size: 48,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    ),
  );
}
