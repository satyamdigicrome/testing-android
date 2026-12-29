import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hywork/core/constants/app_assets/app_assets.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/auth_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_button/app_button_loader.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The other ways to log in, side by side below a line.
class LoginOtherWays extends StatelessWidget {
  const LoginOtherWays({
    super.key,
    required this.onGoogle,
    required this.onEmail,
    this.googleBusy = false,
  });

  final VoidCallback? onGoogle, onEmail;
  final bool googleBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const line = Expanded(child: Divider(color: AppColors.walletPanelEdge));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            line,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                AuthStrings.orContinueWith,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.label.copyWith(color: theme.hintColor),
              ),
            ),
            line,
          ],
        ),
        const SizedBox(height: 14),
        Row(
          textDirection: TextDirection.rtl,
          children: [
            Expanded(
              child: _Way(
                label: AuthStrings.google,
                description: AuthStrings.loginWithGoogle,
                icon: googleBusy
                    ? AppButtonLoader(
                        color: theme.colorScheme.onSurface,
                        size: 20,
                      )
                    : SvgPicture.asset(
                        AppAssets.googleLogo,
                        width: 20,
                        height: 20,
                        excludeFromSemantics: true,
                      ),
                onPressed: onGoogle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Way(
                label: AuthStrings.emailShort,
                description: AuthStrings.loginWithEmail,
                icon: const AppIcon(AppIcons.email, size: 20),
                onPressed: onEmail,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Way extends StatelessWidget {
  const _Way({
    required this.label,
    required this.description,
    required this.icon,
    required this.onPressed,
  });

  final String label, description;
  final Widget icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: description,
    excludeSemantics: true,
    onTap: onPressed,
    child: Material(
      color: AppColors.walletPanelTile,
      shape: const StadiumBorder(
        side: BorderSide(color: AppColors.walletPanelEdge),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              textDirection: TextDirection.rtl,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.button,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
