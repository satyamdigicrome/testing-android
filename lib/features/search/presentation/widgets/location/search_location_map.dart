import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/location_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/widgets/address_dialog/location_map.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';
import 'package:hywork/shared/cubits/map_tiles_cubit.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

/// Interactive map of posts that already have verified public coordinates.
class SearchLocationMap extends StatefulWidget {
  const SearchLocationMap({
    super.key,
    required this.posts,
    required this.selectedId,
    required this.onMarkerTap,
    this.bottomInset = 0,
  });

  final List<PostItem> posts;
  final String? selectedId;
  final ValueChanged<String> onMarkerTap;
  final double bottomInset;

  @override
  State<SearchLocationMap> createState() => _SearchLocationMapState();
}

class _SearchLocationMapState extends State<SearchLocationMap> {
  final _controller = MapController();
  final _tiles = MapTilesCubit();
  bool _ready = false;
  String? _fittedKey;
  String? _cameraPostId;

  @override
  void didUpdateWidget(covariant SearchLocationMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_ready) return;
    final key = widget.posts.map((p) => p.id).join(',');
    if (key != _fittedKey && widget.posts.isNotEmpty) {
      _fittedKey = key;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitResults();
      });
    } else if (widget.selectedId != null &&
        widget.selectedId != _cameraPostId &&
        widget.selectedId != oldWidget.selectedId) {
      _moveToSelected();
    }
  }

  @override
  void dispose() {
    _tiles.close();
    _controller.dispose();
    super.dispose();
  }

  void _tileError() {
    if (_tiles.state.failed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_tiles.state.failed) _tiles.fail();
    });
  }

  LatLng? _pointFor(PostItem post) {
    if (!ApiPostsRepository.hasValidPublicCoordinates(post)) return null;
    return LatLng(
      post.details.address!.latitude!,
      post.details.address!.longitude!,
    );
  }

  void _fitResults() {
    final points = <LatLng>[for (final post in widget.posts) ?_pointFor(post)];
    if (points.isEmpty) return;
    if (points.length == 1) {
      _controller.move(points.first, 13);
      _cameraPostId = widget.selectedId;
      return;
    }
    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;
    for (final point in points.skip(1)) {
      minLat = minLat < point.latitude ? minLat : point.latitude;
      maxLat = maxLat > point.latitude ? maxLat : point.latitude;
      minLng = minLng < point.longitude ? minLng : point.longitude;
      maxLng = maxLng > point.longitude ? maxLng : point.longitude;
    }
    // Identical backend coordinates collapse to a single point.
    if ((maxLat - minLat).abs() < 1e-6 && (maxLng - minLng).abs() < 1e-6) {
      _controller.move(points.first, 13);
      _cameraPostId = widget.selectedId;
      return;
    }
    final bounds = LatLngBounds(LatLng(minLat, minLng), LatLng(maxLat, maxLng));
    _controller.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: EdgeInsets.fromLTRB(48, 48, 48, 48 + widget.bottomInset),
        maxZoom: 14,
      ),
    );
    _cameraPostId = widget.selectedId;
  }

  void _moveToSelected() {
    final id = widget.selectedId;
    if (id == null) return;
    PostItem? match;
    for (final post in widget.posts) {
      if (post.id == id) {
        match = post;
        break;
      }
    }
    final point = match == null ? null : _pointFor(match);
    if (point == null) return;
    _cameraPostId = id;
    final zoom = _controller.camera.zoom;
    _controller.move(point, zoom < 12 ? 13 : zoom);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MapTilesCubit, MapTilesState>(
      bloc: _tiles,
      builder: (context, tiles) {
        final colors = Theme.of(context).colorScheme;
        return Stack(
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: LocationMap.defaultCenter,
                initialZoom: 11,
                backgroundColor: colors.surfaceContainerHighest,
                onMapReady: () {
                  _ready = true;
                  if (widget.posts.isNotEmpty) {
                    _fittedKey = widget.posts.map((p) => p.id).join(',');
                    _fitResults();
                  }
                },
              ),
              children: [
                TileLayer(
                  key: ValueKey(tiles.attempt),
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.hywork.hywork',
                  errorTileCallback: (_, _, _) => _tileError(),
                ),
                MarkerLayer(
                  markers: [
                    for (final post in widget.posts)
                      if (_pointFor(post) case final point?)
                        Marker(
                          point: point,
                          width: 36,
                          height: 44,
                          alignment: Alignment.topCenter,
                          child: GestureDetector(
                            onTap: () => widget.onMarkerTap(post.id),
                            child: _LocationPin(
                              selected: post.id == widget.selectedId,
                            ),
                          ),
                        ),
                  ],
                ),
              ],
            ),
            Positioned(
              right: 0,
              bottom: widget.bottomInset + 4,
              child: Material(
                color: colors.surface.withValues(alpha: .92),
                child: InkWell(
                  onTap: () => launchUrl(
                    Uri.parse('https://www.openstreetmap.org/copyright'),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Text(
                      AppStrings.mapAttribution,
                      style: AppTextStyles.metadata,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ),
              ),
            ),
            if (tiles.failed)
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Text(
                      LocationStrings.mapUnavailable,
                      style: AppTextStyles.helper,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LocationPin extends StatelessWidget {
  const _LocationPin({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : const Color(0xFF2F80ED);
    return SizedBox(
      width: 36,
      height: 44,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Icon(
            Icons.location_on,
            size: selected ? 40 : 36,
            color: color,
            shadows: const [
              Shadow(
                blurRadius: 4,
                color: Color(0x66000000),
                offset: Offset(0, 1),
              ),
            ],
          ),
          Positioned(
            top: selected ? 11 : 10,
            child: Container(
              width: selected ? 9 : 8,
              height: selected ? 9 : 8,
              decoration: BoxDecoration(
                color: selected ? Colors.white : const Color(0xFF111111),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
