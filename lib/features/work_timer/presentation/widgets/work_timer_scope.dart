import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/orders/cubit/order_detail_cubit.dart';

import '../../data/work_timer_repository.dart';
import '../cubit/work_timer_cubit.dart';

/// Gives a page of one order the order's work timer.
class WorkTimerScope extends StatelessWidget {
  const WorkTimerScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => WorkTimerCubit(
      context.read<WorkTimerRepository>(),
      context.read<OrderDetailCubit>(),
    ),
    child: child,
  );
}
