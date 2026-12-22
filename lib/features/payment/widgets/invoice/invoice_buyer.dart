import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/order_information_strings.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/models/payment_details.dart';
import 'package:hywork/shared/models/post/post_seller.dart';

import 'invoice_card.dart';
import 'invoice_party.dart';

/// Who buys the order: their account when it is known, then who and where to
/// deliver to.
class InvoiceBuyer extends StatelessWidget {
  const InvoiceBuyer({super.key, required this.details, this.buyer});
  final PaymentDetails details;
  final PostSeller? buyer;

  @override
  Widget build(BuildContext context) {
    final customer = details.customer;
    final name = customer?.fullName.trim() ?? '';
    final mobile = (customer?.mobile ?? details.phone ?? '').trim();
    final address = (customer?.address ?? details.address ?? '').trim();
    final places = [
      (OrderInformationStrings.postalCode, customer?.postalCode.trim() ?? ''),
      (OrderInformationStrings.city, customer?.city.trim() ?? ''),
      (OrderInformationStrings.province, customer?.province.trim() ?? ''),
    ].where((place) => place.$2.isNotEmpty).toList();
    final party = InvoiceParty.isKnown(buyer) ? buyer : null;
    final blocks = [
      if (party != null) InvoiceParty(party: party),
      // The account already says it when they order for themselves.
      if (name.isNotEmpty && name != party?.name.trim())
        _iconField(AppIcons.personOutline, OrderInformationStrings.name, name),
      if (mobile.isNotEmpty)
        _iconField(AppIcons.phone, OrderInformationStrings.mobile, mobile),
      if (address.isNotEmpty)
        _iconField(AppIcons.location, OrderInformationStrings.address, address),
      if (places.isNotEmpty) _places(context, places),
    ];
    if (blocks.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: InvoiceSection(
        title: PaymentStrings.buyerInformation,
        child: InvoiceCard(
          child: Column(
            children: [
              for (var index = 0; index < blocks.length; index++) ...[
                if (index > 0)
                  index == 1 && party != null
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: InvoiceDashedDivider(),
                        )
                      : const SizedBox(height: 16),
                blocks[index],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconField(String icon, String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: InvoiceField(label: label, value: value),
      ),
      const SizedBox(width: 12),
      InvoiceIconTile(icon),
    ],
  );

  Widget _places(BuildContext context, List<(String, String)> places) =>
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < places.length; index++) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                flex: places[index].$1 == OrderInformationStrings.postalCode
                    ? 4
                    : 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: invoiceTileColor(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        places[index].$1,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.ltr,
                        style: AppTextStyles.badgeLabel.copyWith(
                          color: invoiceMutedColor(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          places[index].$2,
                          textDirection: TextDirection.ltr,
                          style: AppTextStyles.labelEmphasis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}
