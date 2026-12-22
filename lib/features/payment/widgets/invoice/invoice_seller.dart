import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/features/cart/models/cart_item.dart';
import 'package:hywork/shared/models/post/post_seller.dart';

import 'invoice_card.dart';
import 'invoice_party.dart';

/// Who sells the order. A checkout can hold items of more than one seller.
class InvoiceSeller extends StatelessWidget {
  const InvoiceSeller({super.key, required this.sellers});

  InvoiceSeller.ofItems(List<CartItem> items, {super.key})
    : sellers = {
        for (final item in items)
          if (item.seller case final seller?) seller.id: seller,
      }.values.toList();

  final List<PostSeller> sellers;

  @override
  Widget build(BuildContext context) {
    final known = sellers.where(InvoiceParty.isKnown).toList();
    if (known.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: InvoiceSection(
        title: PaymentStrings.sellerInformation,
        child: InvoiceCard(
          child: Column(
            children: [
              for (var index = 0; index < known.length; index++) ...[
                if (index > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: InvoiceDashedDivider(),
                  ),
                InvoiceParty(party: known[index]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
