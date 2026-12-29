import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';

/// Whether a map can't be loaded.
///
/// On a weak connection single pictures of the map often fail. Those are only
/// asked for again; the map counts as unavailable when none arrive any more.
class MapTilesCubit extends Cubit<bool> {
  MapTilesCubit() : super(false);

  static const _firstWait = Duration(seconds: 2);
  static const _longestWait = Duration(seconds: 32);

  final _failed = Set<TileImage>.identity();
  final _notAsked = Set<TileImage>.identity();
  Timer? _timer, _askTimer;
  Duration _wait = _firstWait;
  DateTime? _failingSince, _lastArrival;

  void tileFailed(TileImage tile) {
    if (isClosed) return;
    _failed.add(tile);
    _failingSince ??= DateTime.now();
    _timer ??= Timer(_wait, _check);
  }

  /// Called while the map is being built, for every picture in view.
  void tileShown(TileImage tile) {
    if (tile.loadStarted == null) return _askSoon(tile);
    final arrival = tile.loadFinishedAt;
    if (arrival == null || tile.loadError) return;
    if (_lastArrival?.isBefore(arrival) ?? true) {
      _lastArrival = arrival;
      _wait = _firstWait;
      if (state) scheduleMicrotask(() => _show(false));
    }
  }

  /// After a jump to another place the map can lose track of a picture: it is
  /// in view, but was never asked for, and would stay empty until the next
  /// touch.
  void _askSoon(TileImage tile) {
    if (isClosed) return;
    _notAsked.add(tile);
    _askTimer ??= Timer(const Duration(milliseconds: 250), () {
      _askTimer = null;
      final tiles = _notAsked.toList();
      _notAsked.clear();
      for (final tile in tiles) {
        if (tile.loadStarted == null) tile.load();
      }
    });
  }

  /// Asks for the missing pictures now.
  void retry() {
    _wait = _firstWait;
    _show(false);
    _loadAgain();
  }

  void _check() {
    final arrived = _lastArrival?.isAfter(_failingSince!) ?? false;
    if (_wait < _longestWait) _wait *= 2;
    _show(!arrived);
    _loadAgain();
  }

  void _loadAgain() {
    _timer?.cancel();
    _timer = null;
    _failingSince = null;
    final tiles = _failed.toList();
    _failed.clear();
    // Pictures the map has let go of since then ignore this.
    for (final tile in tiles) {
      tile.load();
    }
  }

  void _show(bool unavailable) {
    if (!isClosed) emit(unavailable);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _askTimer?.cancel();
    _failed.clear();
    _notAsked.clear();
    return super.close();
  }
}
