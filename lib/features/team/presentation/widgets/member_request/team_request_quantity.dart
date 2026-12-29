import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';
import 'package:hywork/features/cart/widgets/cart_dialogs/cart_dialogs.dart';
import 'package:hywork/features/cart/widgets/cart_items/cart_quantity_stepper.dart';
import 'package:hywork/features/post_detail/presentation/helpers/post_cart_item.dart';
import 'package:hywork/features/team/domain/team_provider_selection.dart';
import 'package:hywork/shared/models/post/post_unit.dart';

/// How much of a seller's post the team asks for: the cart's quantity control
/// while [onChanged] is given, otherwise only the amount.
class TeamRequestQuantity extends StatelessWidget {
  const TeamRequestQuantity({
    super.key,
    required this.selection,
    this.onChanged,
  });

  final TeamProviderSelection selection;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final post = selection.post, change = onChanged;
    final item = postCartItem(
      post,
      seller: selection.provider,
    )?.withQuantity(selection.quantity);
    if (item == null || change == null) {
      final unit =
          post.details.unit ??
          (post.isService ? PostUnit.session : PostUnit.piece);
      return Text(
        '${cartQuantity(selection.quantity)} ${unit.label}',
        textAlign: TextAlign.right,
        textDirection: TextDirection.rtl,
        style: AppTextStyles.bodyBold,
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: CartQuantityStepper(
        item: item,
        onChanged: (value) async {
          change(value);
          return true;
        },
        onEdit: () async {
          final value = await showCartAmountDialog(
            context,
            value: item.quantity,
            wholeUnits: item.wholeUnits,
            maximum: item.maxQuantity,
          );
          if (value != null && context.mounted) change(value);
        },
      ),
    );
  }
}
