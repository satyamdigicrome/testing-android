import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/features/chat/cubit/chat_inbox_cubit.dart';
import 'package:hywork/features/chat/data/api_chats_repository.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/widgets/chat_avatar/chat_avatar.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

Future<void> openPostShareSheet(
  BuildContext context, {
  required String postId,
  required String postText,
  String? postUrl,
}) {
  final chats = context.read<ApiChatsRepository?>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: FractionallySizedBox(
          heightFactor: 0.78,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SizedBox.expand(
                child: ShareSheet(
                  postId: postId,
                  postText: postText,
                  postUrl: postUrl,
                  chats: chats,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class ShareSheet extends StatefulWidget {
  const ShareSheet({
    super.key,
    required this.postId,
    required this.postText,
    this.postUrl,
    this.chats,
  });

  final String postId;
  final String postText;
  final String? postUrl;

  /// The account's chats, to send the post to as on Instagram. Without it
  /// only the outside apps are offered.
  final ApiChatsRepository? chats;

  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  final TextEditingController _searchController = TextEditingController();
  late final ChatInboxCubit? _inbox = widget.chats == null
      ? null
      : ChatInboxCubit(
          widget.chats!,
          isCurrentAccount: widget.chats!.isCurrentAccount,
        );
  final _selected = <String, ChatConversation>{};
  bool _sending = false;

  String get _shareText {
    final text = widget.postText.trim();
    final url = widget.postUrl?.trim();

    return [
      text.isEmpty ? 'Check out this post on HYWORK!' : text,
      if (url != null && url.isNotEmpty) url,
    ].join('\n\n');
  }

  void _showError(String message) {
    if (!mounted) return;
    AppToast.error(context, message);
  }

  void _toggle(ChatConversation chat) => setState(() {
    if (_selected.remove(chat.id) == null) _selected[chat.id] = chat;
  });

  /// Sends the post to every chosen chat as a message.
  Future<void> _sendToChats() async {
    final chats = widget.chats;
    if (chats == null || _selected.isEmpty || _sending) return;
    setState(() => _sending = true);
    final failed = <String>[];
    for (final chat in _selected.values.toList()) {
      try {
        await chats.sendMessage(chat.id, text: _shareText);
        if (mounted) setState(() => _selected.remove(chat.id));
      } catch (_) {
        failed.add(chat.id);
      }
    }
    if (!mounted) return;
    setState(() => _sending = false);
    if (failed.isEmpty) {
      // The toast sits on the app's top layer, so it stays after the sheet.
      AppToast.success(context, ChatStrings.sent);
      Navigator.of(context).pop();
    } else {
      _showError(ChatStrings.shareFailed);
    }
  }

  Future<void> _sharePost() async {
    try {
      final renderObject = context.findRenderObject();

      final origin = renderObject is RenderBox
          ? renderObject.localToGlobal(Offset.zero) & renderObject.size
          : null;

      final result = await SharePlus.instance.share(
        ShareParams(
          text: _shareText,
          subject: "پست های‌ورک",
          sharePositionOrigin: origin,
        ),
      );

      if (!mounted) return;

      if (result.status == ShareResultStatus.success) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      _showError("باز کردن گزینه‌های اشتراک‌گذاری ممکن نشد.");
    }
  }

  Future<void> _openExternal(Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!mounted) return;

      if (opened) {
        Navigator.of(context).pop();
      } else {
        _showError("باز کردن این گزینه اشتراک‌گذاری ممکن نشد.");
      }
    } catch (_) {
      _showError("باز کردن این گزینه اشتراک‌گذاری ممکن نشد.");
    }
  }

  Future<void> _shareWhatsApp() {
    return _openExternal(Uri.https('wa.me', '/', {'text': _shareText}));
  }

  Future<void> _shareTelegram() {
    return _openExternal(
      Uri.https('t.me', '/share/url', {
        'url': widget.postUrl?.trim() ?? '',
        'text': widget.postText.trim(),
      }),
    );
  }

  Future<void> _shareMessages() {
    return _openExternal(
      Uri(scheme: 'sms', queryParameters: {'body': _shareText}),
    );
  }

  Future<void> _copyPost() async {
    final url = widget.postUrl?.trim();
    final hasLink = url != null && url.isNotEmpty;

    await Clipboard.setData(ClipboardData(text: hasLink ? url : _shareText));

    if (!mounted) return;

    AppToast.success(context, hasLink ? "لینک پست کپی شد" : "متن پست کپی شد");
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _inbox?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final background = AppTheme.sheetColor(theme.brightness);
    final foreground = isDark ? AppColors.white : AppColors.black;
    final field = isDark
        ? AppColors.darkSheetContainer
        : AppColors.lightSurfaceContainer;
    final muted = isDark
        ? AppColors.placeholderOnDark
        : AppColors.placeholderOnLight;
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );

    return Material(
      color: background,
      borderRadius: AppTheme.sheetBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const AppSheetHandle(),
            const SizedBox(height: 16),

            // Instagram's search: a filled rounded box, the icon at the start.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TypingDirection(
                controller: _searchController,
                builder: (context, controller, direction) => TextField(
                  controller: controller,
                  textDirection: direction,
                  textAlign: direction == TextDirection.rtl
                      ? TextAlign.right
                      : TextAlign.left,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => _inbox?.search(value),
                  style: AppTextStyles.bodyText.copyWith(color: foreground),
                  decoration: InputDecoration(
                    hintText: 'جستجو',
                    hintTextDirection: TextDirection.rtl,
                    hintStyle: AppTextStyles.bodyText.copyWith(color: muted),
                    isDense: true,
                    filled: true,
                    fillColor: field,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(right: 10, left: 6),
                      child: AppIcon(AppIcons.search, size: 20, color: muted),
                    ),
                    suffixIconConstraints: const BoxConstraints(minHeight: 40),
                    border: pill,
                    enabledBorder: pill,
                    focusedBorder: pill,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            Expanded(child: _people(foreground, muted, field)),

            Divider(height: 1, color: foreground.withValues(alpha: .1)),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: _selected.isEmpty ? _apps(foreground, field) : _sendBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _people(Color foreground, Color muted, Color field) {
    final inbox = _inbox;
    if (inbox == null) {
      return _note(ChatStrings.noChatFound, muted);
    }
    return BlocBuilder<ChatInboxCubit, ChatInboxState>(
      bloc: inbox,
      builder: (context, state) {
        final chats = [
          for (final chat in state.conversations)
            if (chat.canSend && !chat.isBlocked) chat,
        ];
        if (chats.isEmpty) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null) {
            return Center(
              child: TextButton(
                onPressed: inbox.retry,
                child: const Text(AppStrings.retry),
              ),
            );
          }
          return _note(ChatStrings.noChatFound, muted);
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 300) inbox.loadMore();
            return false;
          },
          // Right to left, so the first chat is at the top right.
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 8,
                mainAxisExtent: 124,
              ),
              itemCount: chats.length,
              itemBuilder: (context, index) => Directionality(
                textDirection: TextDirection.ltr,
                child: _ShareRecipient(
                  key: ValueKey('share-${chats[index].id}'),
                  chat: chats[index],
                  selected: _selected.containsKey(chats[index].id),
                  foreground: foreground,
                  muted: muted,
                  onTap: _sending ? null : () => _toggle(chats[index]),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _note(String text, Color muted) => Center(
    child: Text(
      text,
      style: AppTextStyles.bodyText.copyWith(color: muted),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
    ),
  );

  Widget _sendBar() => Padding(
    key: const ValueKey('share-send'),
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
    child: SizedBox(
      width: double.infinity,
      height: 46,
      child: FilledButton(
        onPressed: _sending ? null : _sendToChats,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.chatOwnBubble,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.chatOwnBubble.withValues(
            alpha: .5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _sending
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.white,
                ),
              )
            : Text(
                _selected.length == 1
                    ? ChatStrings.send
                    : '${ChatStrings.send} (${AppStrings.persianDigits('${_selected.length}')})',
                style: AppTextStyles.labelEmphasis,
                textDirection: TextDirection.rtl,
              ),
      ),
    ),
  );

  Widget _apps(Color foreground, Color field) => SizedBox(
    key: const ValueKey('share-apps'),
    height: 104,
    child: ListView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      children: [
        _shareOption(
          label: widget.postUrl?.trim().isNotEmpty == true
              ? "کپی لینک"
              : "کپی متن",
          icon: AppIcons.link,
          color: field,
          iconColor: foreground,
          foreground: foreground,
          onTap: _copyPost,
        ),
        _shareOption(
          label: "واتساپ",
          icon: AppIcons.phone,
          color: const Color(0xFF25D366),
          foreground: foreground,
          onTap: _shareWhatsApp,
        ),
        _shareOption(
          label: "تلگرام",
          icon: AppIcons.send,
          color: const Color(0xFF229ED9),
          foreground: foreground,
          onTap: _shareTelegram,
        ),
        _shareOption(
          label: "پیامک",
          icon: AppIcons.postComment,
          color: field,
          iconColor: foreground,
          foreground: foreground,
          onTap: _shareMessages,
        ),
        _shareOption(
          label: "اشتراک‌گذاری",
          icon: AppIcons.postShare,
          color: field,
          iconColor: foreground,
          foreground: foreground,
          onTap: _sharePost,
        ),
      ],
    ),
  );

  Widget _shareOption({
    required String label,
    required String icon,
    required Color color,
    required Color foreground,
    required VoidCallback onTap,
    Color iconColor = AppColors.white,
  }) {
    return SizedBox(
      width: 76,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: AppIcon(icon, size: 24, color: iconColor),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: foreground,
                fontSize: 12,
              ),
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }
}

/// One chat in the share grid: a large round photo and the name below. A
/// chosen chat gets Instagram's blue check on its photo.
class _ShareRecipient extends StatelessWidget {
  const _ShareRecipient({
    super.key,
    required this.chat,
    required this.selected,
    required this.foreground,
    required this.muted,
    required this.onTap,
  });

  final ChatConversation chat;
  final bool selected;
  final Color foreground, muted;
  final VoidCallback? onTap;

  static const _photo = 76.0;

  @override
  Widget build(BuildContext context) {
    final background = AppTheme.sheetColor(Theme.of(context).brightness);
    return Semantics(
      button: true,
      selected: selected,
      label: chat.name,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            children: [
              SizedBox.square(
                dimension: _photo,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedScale(
                      scale: selected ? .92 : 1,
                      duration: const Duration(milliseconds: 140),
                      child: ChatAvatar(image: chat.avatarAsset, size: _photo),
                    ),
                    if (selected)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: AppColors.chatOwnBubble,
                            shape: BoxShape.circle,
                            border: Border.all(color: background, width: 2.5),
                          ),
                          alignment: Alignment.center,
                          child: const AppIcon(
                            AppIcons.check,
                            size: 14,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  chat.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  textDirection: typingDirectionOf(chat.name),
                  style: AppTextStyles.caption.copyWith(
                    color: foreground,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
