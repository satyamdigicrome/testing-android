import 'package:flutter/material.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/dashboard_strings.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';

/// An amount of [rial] as toman on one line, with a smaller unit. It shrinks
/// rather than wrap, and shows dots while the amounts are [hidden].
class WalletAmount extends StatelessWidget {
  const WalletAmount({
    super.key,
    required this.rial,
    required this.style,
    this.sign = '',
    this.hidden = false,
    this.unitColor,
    this.alignment = Alignment.centerRight,
  });

  final int rial;
  final TextStyle style;
  final String sign;
  final bool hidden;
  final Color? unitColor;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    // Kept together left to right, or the sign would land behind the number.
    final number = '\u2066$sign${DashboardStrings.toman(rial)}\u2069';
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: hidden ? '••••••' : number),
            if (!hidden)
              TextSpan(
                text: ' ${AppStrings.tomanPersian}',
                style: TextStyle(
                  fontSize: (style.fontSize ?? 16) * .5 + 3,
                  fontWeight: FontWeight.w400,
                  color: unitColor,
                ),
              ),
          ],
        ),
        maxLines: 1,
        softWrap: false,
        textDirection: TextDirection.rtl,
        semanticsLabel: hidden ? WalletStrings.amountHidden : null,
        style: style,
      ),
    );
  }
}
