import 'package:flutter/material.dart';
import 'package:hywork/features/team/domain/team_request.dart';
import 'package:hywork/features/team/presentation/widgets/member_request/team_request_provider_card.dart';
import 'package:hywork/features/team/presentation/widgets/member_request/team_request_quantity.dart';

class TeamRequestProviderList extends StatelessWidget {
  const TeamRequestProviderList({
    super.key,
    required this.request,
    this.onQuantityChanged,
  });

  final TeamRequest request;
  final void Function(String providerId, int quantity)? onQuantityChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var index = 0; index < request.providers.length; index++) ...[
        if (index > 0)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),
        TeamRequestProviderCard(request: request.providers[index]),
        const SizedBox(height: 12),
        TeamRequestQuantity(
          selection: request.providers[index],
          onChanged: onQuantityChanged == null
              ? null
              : (value) => onQuantityChanged!(
                  request.providers[index].provider.id,
                  value,
                ),
        ),
      ],
    ],
  );
}
