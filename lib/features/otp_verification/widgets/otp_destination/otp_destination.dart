import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The number or address the code went to. A tap goes back to change it.
class OtpDestination extends StatelessWidget {
  const OtpDestination({
    super.key,
    required this.text,
    required this.isEmail,
    required this.label,
    required this.onTap,
  });

  final String text;

  /// An address keeps its Latin digits, a phone number has Persian ones.
  final bool isEmail;

  /// What a tap does, for screen readers.
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Semantics(
      button: true,
      enabled: onTap != null,
      label: '$text، $label',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: AppColors.walletPanelTile,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.walletPanelEdge),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.ltr,
                children: [
                  const AppIcon(AppIcons.edit, size: 16),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      style: isEmail
                          ? AppTextStyles.labelEmphasis.merge(
                              AppTextStyles.latinDigits,
                            )
                          : AppTextStyles.labelEmphasis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
