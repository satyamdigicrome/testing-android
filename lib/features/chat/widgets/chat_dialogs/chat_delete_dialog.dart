import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

/// Confirms hiding one or more chats from this device's inbox.
Future<bool> showChatDeleteDialog(BuildContext context, {int count = 1}) async {
  final theme = popupSheetTheme(context);
  final several = count > 1;
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => Theme(
          data: theme,
          child: AlertDialog(
            backgroundColor: theme.colorScheme.surface,
            title: Text(
              several ? ChatStrings.deleteChatsTitle : AppStrings.deleteChat,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
            ),
            content: Text(
              several
                  ? ChatStrings.deleteChats(count)
                  : AppStrings.deleteChatHelp,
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
