import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hywork/core/localization/persian_feature/persian_feature.dart';
import 'package:hywork/core/localization/strings/location_strings.dart';
import 'package:hywork/features/create_post/cubit/post_address_cubit.dart';
import 'package:hywork/features/create_post/services/address_geocoder.dart';
import 'package:hywork/features/create_post/widgets/address_dialog/location_map.dart';
import 'package:hywork/features/locations/cubit/locations_cubit.dart';
import 'package:hywork/features/locations/data/saved_locations_store.dart';
import 'package:hywork/features/locations/widgets/location_label_card/location_label_card.dart';
import 'package:hywork/features/locations/widgets/saved_location_list/saved_location_list.dart';
import 'package:hywork/features/profile_settings/presentation/widgets/common/settings_detail_header.dart';
import 'package:hywork/shared/models/post/post_attributes.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:latlong2/latlong.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key, this.geocoder, this.tileProvider});

  final AddressGeocoder? geocoder;
  final TileProvider? tileProvider;

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  final _label = TextEditingController();
  final _address = TextEditingController();
  final _labelFocus = FocusNode();
  late final LocationsCubit _locations;
  final _savedItem = GlobalKey();
  late final _pin = PostAddressCubit(null, const [], geocoder: widget.geocoder);

  @override
  void initState() {
    super.initState();
    _locations = LocationsCubit(SavedLocationsStore.of(context));
  }

  @override
  void dispose() {
    _locations.close();
    _pin.close();
    _labelFocus.dispose();
    _label.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _mark(LatLng point) async {
    FocusScope.of(context).unfocus();
    // The address shown so far belongs to another spot.
    _address.clear();
    final address = await _pin.resolvePin(point);
    if (!mounted || address == null) return;
    _address.text = address;
  }

  Future<void> _save() async {
    final name = _label.text.trim();
    if (name.isEmpty) {
      _labelFocus.requestFocus();
      AppToast.info(context, LocationStrings.labelNeeded);
      return;
    }
    if (_pin.state.resolvingAddress) return;
    final text = _address.text.trim();
    if (text.isEmpty) {
      AppToast.info(context, LocationStrings.addressNeeded);
      return;
    }
    final point = _pin.state.point;
    FocusScope.of(context).unfocus();
    final saved = await _locations.save(
      name,
      PostAddress(
        address: text,
        latitude: point?.latitude,
        longitude: point?.longitude,
      ),
    );
    if (!mounted) return;
    if (!saved) {
      AppToast.error(context, LocationStrings.saveFailed);
      return;
    }
    AppToast.success(context, LocationStrings.saved(name));
    // Show the saved spot: a new name goes to the end of the list.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final item = _savedItem.currentContext;
      if (item == null || !item.mounted) return;
      Scrollable.ensureVisible(
        item,
        alignment: .5,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _select(SavedLocation location) {
    FocusScope.of(context).unfocus();
    _locations.select(location);
    _label.text = location.label;
    _address.text = location.address?.address ?? '';
    _pin.select(location.address ?? const PostAddress(address: ''));
  }

  @override
  Widget build(BuildContext context) => PersianFeature(
    child: Scaffold(
      appBar: const SettingsDetailHeader(title: LocationStrings.title),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 24),
              child: Column(
                children: [
                  BlocBuilder<PostAddressCubit, PostAddressState>(
                    bloc: _pin,
                    builder: (context, pin) => Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: ClipRRect(
                            borderRadius: AppTheme.fieldBorderRadius,
                            child: LocationMap(
                              point: pin.point,
                              tileProvider: widget.tileProvider,
                              onPointSelected: _mark,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        LocationLabelCard(
                          label: _label,
                          labelFocus: _labelFocus,
                          address: _address,
                          findingAddress: pin.resolvingAddress,
                          error: pin.error,
                          onRetry: switch (pin) {
                            PostAddressState(
                              lookupFailed: true,
                              :final point?,
                            ) =>
                              () => _mark(point),
                            _ => null,
                          },
                          onAddressChanged: _pin.clearError,
                          onSave: _save,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  BlocBuilder<LocationsCubit, LocationsState>(
                    bloc: _locations,
                    builder: (context, state) => SavedLocationList(
                      locations: state.locations,
                      selected: state.selected,
                      selectedKey: _savedItem,
                      onSelected: _select,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
