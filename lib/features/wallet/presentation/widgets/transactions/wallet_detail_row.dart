import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

/// One line of a wallet sheet: what it is on the right, [value] on the left.
class WalletDetailRow extends StatelessWidget {
  const WalletDetailRow({super.key, required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 46),
    child: Row(
      textDirection: TextDirection.rtl,
      children: [
        Text(
          label,
          textDirection: TextDirection.rtl,
          style: AppTextStyles.label.copyWith(
            color: Theme.of(context).hintColor,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: value),
        ),
      ],
    ),
  );
}
