import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/shared/cubits/map_tiles_cubit.dart';
import 'package:hywork/shared/widgets/map_pin/map_pin.dart';
import 'package:hywork/shared/widgets/map_tiles/map_controls.dart';
import 'package:hywork/shared/widgets/map_tiles/map_tiles.dart';

class LocationMap extends StatefulWidget {
  const LocationMap({
    super.key,
    required this.point,
    required this.onPointSelected,
    this.tileProvider,
    this.bottomOverlayHeight = 0,
  });
  final LatLng? point;
  final ValueChanged<LatLng> onPointSelected;

  final TileProvider? tileProvider;
  final double bottomOverlayHeight;
  static const defaultCenter = LatLng(35.6892, 51.3890);
  static const maxZoom = 19.0;
  @override
  State<LocationMap> createState() => _LocationMapState();
}

class _LocationMapState extends State<LocationMap> {
  final _controller = MapController();
  bool _ready = false;
  LatLng? _tapped;
  final _tiles = MapTilesCubit();
  @override
  void didUpdateWidget(LocationMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final point = widget.point;
    // A tapped spot stays where the finger was; only a point chosen elsewhere,
    // such as a saved address, moves the map.
    if (_ready &&
        point != null &&
        point != oldWidget.point &&
        point != _tapped) {
      _controller.move(point, _controller.camera.zoom);
    }
  }

  @override
  void dispose() {
    _tiles.close();
    _controller.dispose();
    super.dispose();
  }

  void _select(LatLng point) {
    _tapped = point;
    widget.onPointSelected(point);
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      FlutterMap(
        mapController: _controller,
        options: MapOptions(
          initialCenter: widget.point ?? LocationMap.defaultCenter,
          initialZoom: widget.point == null ? 13 : 16,
          maxZoom: LocationMap.maxZoom,
          interactionOptions: mapInteraction,
          backgroundColor: mapLandColor(context),
          backgroundGridOptions: mapGrid(context),
          onMapReady: () => _ready = true,
          onTap: (_, point) => _select(point),
        ),
        children: [
          MapTiles(tileProvider: widget.tileProvider, status: _tiles),
          if (widget.point != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: widget.point!,
                  width: MapPin.width,
                  height: MapPin.height,
                  alignment: Alignment.topCenter,
                  child: const IgnorePointer(child: MapPin()),
                ),
              ],
            ),
        ],
      ),
      Positioned(
        bottom: widget.bottomOverlayHeight + 8,
        right: 10,
        child: const MapAttribution(),
      ),
      Positioned(
        top: 10,
        left: 10,
        child: MapControls(
          controller: _controller,
          maxZoom: LocationMap.maxZoom,
        ),
      ),
      Positioned(
        top: 10,
        left: 20 + MapControls.width,
        right: 10,
        child: BlocBuilder<MapTilesCubit, bool>(
          bloc: _tiles,
          builder: (context, unavailable) => unavailable
              ? MapNotice(
                  message: CreatePostStrings.mapUnavailable,
                  onRetry: _tiles.retry,
                )
              : const SizedBox.shrink(),
        ),
      ),
    ],
  );
}
