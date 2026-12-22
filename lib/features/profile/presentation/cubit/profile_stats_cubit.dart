import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileStatsState {
  const ProfileStatsState({this.salesCount, this.customersCount});

  final int? salesCount, customersCount;
}

/// Sales and customer numbers shown on the signed-in account's own profile.
class ProfileStatsCubit extends Cubit<ProfileStatsState> {
  ProfileStatsCubit({required this._loadSales, required this._loadCustomers})
    : super(const ProfileStatsState());

  final Future<int?> Function() _loadSales, _loadCustomers;
  bool _loading = false;

  /// Reloads both numbers. A number that fails to load keeps its last value.
  Future<void> refresh() async {
    if (_loading || isClosed) return;
    _loading = true;
    await Future.wait([
      _update(
        _loadSales,
        (value) => ProfileStatsState(
          salesCount: value,
          customersCount: state.customersCount,
        ),
      ),
      _update(
        _loadCustomers,
        (value) => ProfileStatsState(
          salesCount: state.salesCount,
          customersCount: value,
        ),
      ),
    ]);
    _loading = false;
  }

  Future<void> _update(
    Future<int?> Function() load,
    ProfileStatsState Function(int value) next,
  ) async {
    try {
      final value = await load();
      if (isClosed || value == null) return;
      emit(next(value));
    } catch (_) {
      // Not fatal for the profile: the previous number stays on screen.
    }
  }
}
