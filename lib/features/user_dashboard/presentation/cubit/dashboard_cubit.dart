import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/user_dashboard/data/api_dashboard_repository.dart';
import 'package:hywork/features/user_dashboard/domain/user_dashboard.dart';

class DashboardState {
  const DashboardState({
    this.period = DashboardPeriod.month,
    this.data,
    this.loading = false,
    this.error = false,
    this.updatedAt,
  });

  final DashboardPeriod period;
  final UserDashboard? data;
  final bool loading;
  final bool error;

  /// When [data] last came from the server.
  final DateTime? updatedAt;
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository) : super(const DashboardState()) {
    load();
  }

  final ApiDashboardRepository _repository;
  int _revision = 0;

  Future<void> selectPeriod(DashboardPeriod period) async {
    if (period == state.period && state.data != null) return;
    emit(
      DashboardState(
        period: period,
        data: state.data,
        loading: true,
        updatedAt: state.updatedAt,
      ),
    );
    await load();
  }

  Future<void> load() async {
    final revision = ++_revision;
    final period = state.period;
    emit(
      DashboardState(
        period: period,
        data: state.data,
        loading: true,
        updatedAt: state.updatedAt,
      ),
    );
    try {
      final data = await _repository.load(period);
      if (isClosed || revision != _revision) return;
      emit(
        DashboardState(period: period, data: data, updatedAt: DateTime.now()),
      );
    } catch (_) {
      if (isClosed || revision != _revision) return;
      emit(
        DashboardState(
          period: period,
          data: state.data,
          error: true,
          updatedAt: state.updatedAt,
        ),
      );
    }
  }
}
