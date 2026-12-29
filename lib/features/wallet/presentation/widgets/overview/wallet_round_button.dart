import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// A round glass button on the wallet's dark panel. The [highlighted] one is
/// white, for the main action.
class WalletRoundButton extends StatelessWidget {
  const WalletRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.highlighted = false,
    this.badge = false,
    this.dimension = size,
  });

  static const size = 44.0;

  final String icon, label;
  final VoidCallback onPressed;
  final bool highlighted;

  /// A red dot, for something new.
  final bool badge;
  final double dimension;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: highlighted ? AppColors.white : AppColors.walletPanelTile,
        shape: CircleBorder(
          side: highlighted
              ? BorderSide.none
              : const BorderSide(color: AppColors.walletPanelEdge),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: dimension,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(
                  icon,
                  size: dimension * .46,
                  color: highlighted ? AppColors.black : AppColors.white,
                ),
                if (badge)
                  Positioned(
                    top: dimension * .24,
                    right: dimension * .26,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.notificationBadge,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(dimension: 8),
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
