import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/location_strings.dart';
import 'package:hywork/features/locations/data/saved_locations_store.dart';
import 'package:hywork/shared/models/post/post_attributes.dart';

class SavedLocation {
  const SavedLocation(this.label, [this.address]);

  final String label;

  /// Null until a spot has been marked on the map for this label.
  final PostAddress? address;
}

class LocationsState {
  const LocationsState({this.locations = const [], this.selected});
  final List<SavedLocation> locations;
  final String? selected;
}

class LocationsCubit extends Cubit<LocationsState> {
  /// Without a [store] the list lasts only as long as this cubit.
  LocationsCubit([this._store])
    : super(
        LocationsState(
          locations: [
            for (final label in LocationStrings.initialLabels)
              SavedLocation(label),
          ],
        ),
      ) {
    _load();
  }

  final SavedLocationsStore? _store;

  Future<void> _load() async {
    final saved = await _store?.read();
    if (isClosed || saved == null || saved.isEmpty) return;
    emit(
      LocationsState(
        locations: List.unmodifiable(saved),
        selected: state.selected,
      ),
    );
  }

  /// Saves [address] under [name], replacing an earlier address with that
  /// name, and keeps the list on the device. Returns false when the list could
  /// not be written.
  Future<bool> save(String name, PostAddress? address) async {
    if (name.isEmpty) return false;
    final location = SavedLocation(name, address);
    final known = state.locations.any((saved) => saved.label == name);
    emit(
      LocationsState(
        locations: List.unmodifiable([
          for (final saved in state.locations)
            saved.label == name ? location : saved,
          if (!known) location,
        ]),
        selected: name,
      ),
    );
    try {
      await _store?.write(state.locations);
      return true;
    } catch (_) {
      return false;
    }
  }

  void select(SavedLocation location) => emit(
    LocationsState(locations: state.locations, selected: location.label),
  );
}
