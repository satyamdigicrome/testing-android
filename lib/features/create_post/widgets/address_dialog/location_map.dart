import 'package:hywork/shared/cubits/map_tiles_cubit.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/map_pin/map_pin.dart';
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

  void _zoomBy(double steps) {
    if (!_ready) return;
    final camera = _controller.camera;
    _controller.move(
      camera.center,
      (camera.zoom + steps).clamp(3, LocationMap.maxZoom).toDouble(),
    );
  }

  void _tileError() {
    if (_tiles.state.failed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_tiles.state.failed) _tiles.fail();
    });
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MapTilesCubit, MapTilesState>(
        bloc: _tiles,
        builder: (context, state) {
          final colors = Theme.of(context).colorScheme;
          return Stack(
            children: [
              FlutterMap(
                mapController: _controller,
                options: MapOptions(
                  initialCenter: widget.point ?? LocationMap.defaultCenter,
                  initialZoom: widget.point == null ? 13 : 16,
                  maxZoom: LocationMap.maxZoom,
                  backgroundColor: colors.surfaceContainerHighest,
                  onMapReady: () => _ready = true,
                  onTap: (_, point) => _select(point),
                ),
                children: [
                  MapTiles(
                    key: ValueKey(_tiles.state.attempt),
                    tileProvider: widget.tileProvider,
                    onError: _tileError,
                  ),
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
                bottom: widget.bottomOverlayHeight,
                right: 0,
                child: Material(
                  color: colors.surface,
                  child: InkWell(
                    onTap: () => launchUrl(
                      Uri.parse('https://www.openstreetmap.org/copyright'),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Text(
                        CreatePostStrings.mapAttribution,
                        style: AppTextStyles.smallPrint,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: _MapZoomButtons(
                  onZoomIn: () => _zoomBy(1),
                  onZoomOut: () => _zoomBy(-1),
                ),
              ),
              if (_tiles.state.failed)
                Positioned(
                  top: 6,
                  left: 58,
                  right: 6,
                  child: Material(
                    color: colors.surface,
                    child: Row(
                      children: [
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(8),
                            child: Text(
                              CreatePostStrings.mapUnavailable,
                              style: AppTextStyles.helper,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _tiles.retry(),
                          child: const Text(
                            CreatePostStrings.retry,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      );
}

class _MapZoomButtons extends StatelessWidget {
  const _MapZoomButtons({required this.onZoomIn, required this.onZoomOut});

  final VoidCallback onZoomIn, onZoomOut;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget button(String asset, String label, VoidCallback onPressed) =>
        IconButton(
          tooltip: label,
          onPressed: onPressed,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          padding: EdgeInsets.zero,
          icon: AppIcon(asset, size: 22, color: colors.onSurface),
        );
    return Material(
      color: colors.surface,
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(AppIcons.add, CreatePostStrings.zoomIn, onZoomIn),
          SizedBox(width: 40, child: Divider(height: 1, color: colors.outline)),
          button(AppIcons.minus, CreatePostStrings.zoomOut, onZoomOut),
        ],
      ),
    );
  }
}
