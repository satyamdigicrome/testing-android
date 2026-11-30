import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/notification_strings.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

/// Confirms removal of one or more inbox notifications.
Future<bool> showNotificationDeleteDialog(
  BuildContext context, {
  int count = 1,
}) async {
  final theme = popupSheetTheme(context);
  final several = count > 1;
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => Theme(
          data: theme,
          child: AlertDialog(
            backgroundColor: theme.colorScheme.surface,
            title: Text(
              several
                  ? NotificationStrings.deleteMessagesTitle
                  : NotificationStrings.deleteTitle,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
            ),
            content: Text(
              several
                  ? NotificationStrings.deleteMessages(count)
                  : NotificationStrings.deleteMessage,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: AppStrings.cancel,
                      variant: AppButtonVariant.outlined,
                      onPressed: () => Navigator.pop(dialogContext, false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: AppStrings.delete,
                      onPressed: () => Navigator.pop(dialogContext, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ) ??
      false;
}
