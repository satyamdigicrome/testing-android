import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/profile_stats_cubit.dart';
import 'profile_stats.dart';

/// [ProfileStats] for the signed-in account, refreshed each time it is shown.
class AccountProfileStats extends StatefulWidget {
  const AccountProfileStats({super.key, required this.postCount});

  final String postCount;

  @override
  State<AccountProfileStats> createState() => _AccountProfileStatsState();
}

class _AccountProfileStatsState extends State<AccountProfileStats> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileStatsCubit?>()?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<ProfileStatsCubit?>()?.state;
    return ProfileStats(
      postCount: widget.postCount,
      salesCount: stats?.salesCount?.toString() ?? '—',
      customerCount: stats?.customersCount?.toString() ?? '—',
    );
  }
}
