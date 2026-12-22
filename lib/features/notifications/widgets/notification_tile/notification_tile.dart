import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import 'package:hywork/features/notifications/models/app_notification.dart';
import 'package:hywork/features/notifications/widgets/notification_avatar/notification_avatar.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
    this.onLongPress,
    this.selected = false,
    this.selecting = false,
  });
  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final bool selecting;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ColoredBox(
        color: selected
            ? colors.primary.withValues(alpha: .12)
            : colors.surface.withValues(alpha: 0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (selecting) ...[
                AppIcon(
                  selected ? AppIcons.check : AppIcons.radio,
                  size: 22,
                  color: selected ? colors.primary : colors.onSurface,
                ),
                const SizedBox(width: 10),
              ],
              SizedBox(
                width: 58,
                child: Text(
                  notification.timeLabel,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.smallPrintMedium.copyWith(
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: .6),
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      notification.localizedTitle(
                        Localizations.localeOf(context),
                      ),
                      textDirection: typingDirectionOf(
                        notification.localizedTitle(
                          Localizations.localeOf(context),
                        ),
                      ),
                      textAlign: TextAlign.right,
                      style: AppTextStyles.bodyBold,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      notification.localizedMessage(
                        Localizations.localeOf(context),
                      ),
                      textDirection: typingDirectionOf(
                        notification.localizedMessage(
                          Localizations.localeOf(context),
                        ),
                      ),
                      textAlign: TextAlign.right,
                      style: AppTextStyles.notificationBody,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              NotificationAvatar(notification: notification),
            ],
          ),
        ),
      ),
    );
  }
}
