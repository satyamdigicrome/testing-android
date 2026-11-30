import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/order_information_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/settings/domain/backend_settings.dart';

/// Backend shipping method picker. Reuses the existing radio-row layout.
Future<BackendShippingMethod?> showShippingMethodSheet(
  BuildContext context, {
  required List<BackendShippingMethod> methods,
  String? selectedKey,
}) {
  return showModalBottomSheet<BackendShippingMethod>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                OrderInformationStrings.shippingMethod,
                textAlign: TextAlign.right,
                textDirection: TextDirection.ltr,
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: 12),
              if (methods.isEmpty)
                const Text(
                  OrderInformationStrings.checkoutBlockedShipping,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.helper,
                )
              else
                for (final method in methods)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => Navigator.pop(context, method),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Theme.of(context).dividerColor,
                          ),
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
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                  width: 2,
                                ),
                              ),
                              child: method.key == selectedKey
                                  ? DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${method.name} · ${cartMoney(tomanHundredthsFromRial(method.cost))} ${CartStrings.toman}',
                                textAlign: TextAlign.right,
                                textDirection: TextDirection.ltr,
                                style: AppTextStyles.body,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      );
    },
  );
}
