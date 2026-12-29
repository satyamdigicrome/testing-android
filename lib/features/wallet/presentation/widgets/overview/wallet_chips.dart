import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

/// A row of equally wide choices on the wallet's dark panel, from right to
/// left. The chosen one is white.
class WalletChips<T> extends StatelessWidget {
  const WalletChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T> onSelected;

  static const _radius = BorderRadius.all(Radius.circular(20));

  @override
  Widget build(BuildContext context) => Row(
    textDirection: TextDirection.rtl,
    children: [
      for (final (index, MapEntry(:key, :value))
          in options.entries.indexed) ...[
        if (index > 0) const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            button: true,
            selected: key == selected,
            child: Material(
              color: key == selected
                  ? AppColors.white
                  : AppColors.walletPanelTile,
              shape: RoundedRectangleBorder(
                borderRadius: _radius,
                side: BorderSide(
                  color: key == selected
                      ? AppColors.white
                      : AppColors.walletPanelEdge,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelected(key),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.badgeLabel.copyWith(
                        color: key == selected
                            ? AppColors.black
                            : AppColors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}
