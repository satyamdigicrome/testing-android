import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/profile_screen_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/features/chat/utils/open_seller_conversation.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

class SellerMessageButton extends StatelessWidget {
  const SellerMessageButton({
    super.key,
    required this.seller,
    required this.height,
  });

  final PostSeller seller;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonStyle = theme.outlinedButtonTheme.style ?? const ButtonStyle();
    return Theme(
      data: theme.copyWith(
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: buttonStyle.copyWith(
            backgroundColor: WidgetStatePropertyAll(
              theme.brightness == Brightness.dark
                  ? theme.colorScheme.surfaceContainerHighest
                  : AppColors.profileMessageBackground,
            ),
            foregroundColor: WidgetStatePropertyAll(
              theme.colorScheme.onSurface,
            ),
            minimumSize: WidgetStatePropertyAll(Size(64, height)),
            side: const WidgetStatePropertyAll(BorderSide.none),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ),
      child: AppButton(
        label: ProfileScreenStrings.message,
        height: height,
        variant: AppButtonVariant.outlined,
        onPressed: () => openSellerConversation(context, seller),
      ),
    );
  }
}
