// dart format width=100
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/models/payment_method.dart';

class PaymentMethods extends StatelessWidget {
  const PaymentMethods({
    super.key,
    required this.selected,
    required this.onSelected,
    this.methods,
    this.labelBuilder,
  });

  final PaymentMethod selected;

  /// When set, only these methods are listed. Defaults to bank options.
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
            padding: const EdgeInsets.only(bottom: 9),
            child: Semantics(
              button: true,
              selected: method == selected,
              label: labelBuilder?.call(method) ?? method.label,
              child: InkWell(
                key: ValueKey('payment-${method.name}'),
                borderRadius: BorderRadius.circular(8),
                onTap: () => onSelected(method),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  constraints: const BoxConstraints(minHeight: 60),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.onSurface,
                            width: 2,
                          ),
                        ),
                        child: method == selected
                            ? DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              )
                            : null,
                      ),
                      const Spacer(),
                      if (method.isBank)
                        SvgPicture.asset(
                          method.asset,
                          width: 42,
                          height: 42,
                          semanticsLabel: labelBuilder?.call(method) ?? method.label,
                        )
                      else
                        Text(
                          labelBuilder?.call(method) ?? method.label,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.ltr,
                          style: AppTextStyles.bodyEmphasis,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
