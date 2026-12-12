import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/user_dashboard/data/api_dashboard_repository.dart';
import 'package:hywork/features/user_dashboard/domain/user_dashboard.dart';

class DashboardState {
  const DashboardState({
    this.period = DashboardPeriod.month,
    this.data,
    this.loading = false,
    this.error = false,
  });

  final DashboardPeriod period;
  final UserDashboard? data;
  final bool loading;
  final bool error;
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository) : super(const DashboardState()) {
    load();
  }

  final ApiDashboardRepository _repository;
  int _revision = 0;

  Future<void> selectPeriod(DashboardPeriod period) async {
    if (period == state.period && state.data != null) return;
    emit(DashboardState(period: period, data: state.data, loading: true));
    await load();
  }

  Future<void> load() async {
    final revision = ++_revision;
    final period = state.period;
    emit(DashboardState(period: period, data: state.data, loading: true));
    try {
      final data = await _repository.load(period);
      if (isClosed || revision != _revision) return;
      emit(DashboardState(period: period, data: data));
    } catch (_) {
      if (isClosed || revision != _revision) return;
      emit(DashboardState(period: period, data: state.data, error: true));
    }
  }
}
