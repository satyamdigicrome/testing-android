// dart format width=100
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/models/payment_method.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_card.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The ways to pay, as cards in the invoice style: the bank's logo, its name
/// and a check mark on the chosen one.
class PaymentMethods extends StatelessWidget {
  const PaymentMethods({
    super.key,
    required this.selected,
    required this.onSelected,
    this.methods,
    this.labelBuilder,
  });

  final PaymentMethod selected;

  final List<PaymentMethod>? methods;
  final String Function(PaymentMethod)? labelBuilder;
  final ValueChanged<PaymentMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    final options =
        methods ?? PaymentMethod.values.where((method) => method.isBank).toList(growable: false);
    return Column(
      children: [
        for (final method in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _MethodTile(
              key: ValueKey('payment-${method.name}'),
              method: method,
              label: labelBuilder?.call(method) ?? method.label,
              selected: method == selected,
              onTap: () => onSelected(method),
            ),
          ),
      ],
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    super.key,
    required this.method,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: selected ? colors.onSurface : AppColors.transparent, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _Check(selected: selected),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.ltr,
                    style: selected ? AppTextStyles.bodyBold : AppTextStyles.bodyEmphasis,
                  ),
                ),
                const SizedBox(width: 12),
                _Logo(method: method),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.method});
  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    if (!method.isBank) {
      return InvoiceIconTile(
        method == PaymentMethod.cashOnDelivery ? AppIcons.bankNote : AppIcons.walletPayment,
      );
    }
    // Bank logos are drawn for a white background.
    return Container(
      width: 42,
      height: 42,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
      child: SvgPicture.asset(method.asset, excludeFromSemantics: true),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? colors.onSurface : AppColors.transparent,
        border: Border.all(color: selected ? colors.onSurface : colors.outline, width: 1.5),
      ),
      child: selected ? AppIcon(AppIcons.check, size: 14, color: colors.surface) : null,
    );
  }
}
