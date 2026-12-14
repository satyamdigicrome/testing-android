import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/notification_strings.dart';
import 'package:hywork/features/notifications/cubit/notifications_cubit.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

enum NotificationMenuAction { markAllRead }

class NotificationHeader extends StatelessWidget {
  const NotificationHeader({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 4, 16, 14),
    child: Row(
      textDirection: TextDirection.ltr,
      children: [
        BlocBuilder<NotificationsCubit, NotificationsState>(
          buildWhen: (previous, current) =>
              previous.unreadCount != current.unreadCount ||
              previous.items != current.items,
          builder: (context, state) => _HeaderMenu(
            hasUnread:
                state.badgeCount > 0 ||
                state.items.any((item) => item.unreadCount > 0),
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            NotificationStrings.title,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
            style: AppTextStyles.screenTitle,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: AppStrings.back,
          onPressed: () => Navigator.of(context).pop(),
          icon: const AppIcon(AppIcons.backRight, size: AppIcons.backSize),
        ),
      ],
    ),
  );
}

class _HeaderMenu extends StatelessWidget {
  const _HeaderMenu({required this.hasUnread});

  final bool hasUnread;

  @override
  Widget build(BuildContext context) => PopupMenuButton<NotificationMenuAction>(
    tooltip: AppStrings.moreOptions,
    icon: const AppIcon(AppIcons.more, size: 24),
    onSelected: (action) {
      switch (action) {
        case NotificationMenuAction.markAllRead:
          unawaited(context.read<NotificationsCubit>().markAllRead());
      }
    },
    itemBuilder: (context) => [
      PopupMenuItem(
        value: NotificationMenuAction.markAllRead,
        enabled: hasUnread,
        child: const Text(
          AppStrings.markAllRead,
          textAlign: TextAlign.right,
          textDirection: TextDirection.ltr,
        ),
      ),
    ],
  );
}
