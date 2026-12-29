import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import 'wallet_amount.dart';

/// The money that came in, or went out, in the chosen period.
class WalletFlowTile extends StatelessWidget {
  const WalletFlowTile({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.rial,
    required this.hidden,
    required this.onTap,
  });

  final String label, icon;
  final Color color;

  /// Null until it has loaded.
  final int? rial;
  final bool hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rial = this.rial;
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.walletPanelTile,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
          side: BorderSide(color: AppColors.walletPanelEdge),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.walletPanelTile,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: 34,
                        child: Center(
                          child: AppIcon(icon, size: 18, color: color),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.walletPanelMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (rial == null)
                  Text(
                    '—',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.pageTitleBold.copyWith(
                      color: AppColors.white,
                    ),
                  )
                else
                  WalletAmount(
                    rial: rial,
                    hidden: hidden,
                    unitColor: AppColors.walletPanelMuted,
                    style: AppTextStyles.pageTitleBold.copyWith(
                      color: AppColors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
