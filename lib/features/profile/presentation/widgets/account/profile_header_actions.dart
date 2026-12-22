import 'package:hywork/features/profile/presentation/pages/profile_settings_screen.dart';
import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/profile_screen_strings.dart';
import 'package:hywork/features/chat/widgets/chat_inbox_button/chat_inbox_button.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class ProfileHeaderActions extends StatelessWidget {
  const ProfileHeaderActions({
    super.key,
    this.onMessagesPressed,
    this.onMenuPressed,
  });

  final VoidCallback? onMessagesPressed;
  final VoidCallback? onMenuPressed;

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ProfileSettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      // Notifications are on the home page's header, so not repeated here.
      children: [
        ChatInboxButton(onPressed: onMessagesPressed),

        const SizedBox(width: 8),

        IconButton(
          onPressed: onMenuPressed ?? () => _openSettings(context),
          tooltip: ProfileScreenStrings.moreOptions,
          icon: const AppIcon(AppIcons.menu, size: 30),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 42),
        ),
      ],
    );
  }
}
