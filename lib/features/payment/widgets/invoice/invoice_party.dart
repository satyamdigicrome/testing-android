import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/posts/presentation/widgets/common/seller_avatar.dart';
import 'package:hywork/shared/models/post/post_attributes.dart';
import 'package:hywork/shared/models/post/post_seller.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

import 'invoice_card.dart';

/// The buyer or the seller of an order: photo, name, username and place.
class InvoiceParty extends StatelessWidget {
  const InvoiceParty({super.key, required this.party});

  /// Whether the server sent anything to show about [party].
  static bool isKnown(PostSeller? party) =>
      party != null &&
      (party.name.trim().isNotEmpty || party.username.trim().isNotEmpty);

  final PostSeller party;

  @override
  Widget build(BuildContext context) {
    final username = party.username.trim();
    final location = party.location.trim();
    final name = party.name.trim().isEmpty ? username : party.name.trim();
    final details = [
      if (username.isNotEmpty) '@$username',
      if (location.isNotEmpty) shortPlaceName(location),
    ];
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                textDirection: typingDirectionOf(name),
                style: AppTextStyles.bodyBold,
              ),
              for (final detail in details)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    textDirection: typingDirectionOf(detail),
                    style: AppTextStyles.label.copyWith(
                      color: invoiceMutedColor(context),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SellerAvatar(asset: party.avatarAsset, name: name, size: 48),
      ],
    );
  }
}
