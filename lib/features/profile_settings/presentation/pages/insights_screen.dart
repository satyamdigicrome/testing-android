import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/profile_settings_strings.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/user_dashboard/data/api_dashboard_repository.dart';
import 'package:hywork/features/user_dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:hywork/features/user_dashboard/presentation/widgets/dashboard_view.dart';

import '../widgets/common/settings_page.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => DashboardCubit(
      ApiDashboardRepository(context.read<ApiOrdersRepository>()),
    ),
    child: const SettingsPage(
      title: ProfileSettingsStrings.insights,
      child: DashboardView(),
    ),
  );
}
