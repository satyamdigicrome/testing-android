import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hywork/core/localization/strings/location_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/features/create_post/widgets/address_dialog/location_map.dart';
import 'package:hywork/features/posts/data/api_posts_repository.dart';
import 'package:hywork/features/posts/presentation/widgets/common/seller_avatar.dart';
import 'package:hywork/features/search/data/search_catalog.dart';
import 'package:hywork/shared/cubits/map_tiles_cubit.dart';
import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/widgets/map_tiles/map_controls.dart';
import 'package:hywork/shared/widgets/map_tiles/map_tiles.dart';
import 'package:latlong2/latlong.dart';

class SearchLocationMap extends StatefulWidget {
  const SearchLocationMap({
    super.key,
    required this.posts,
    required this.selectedId,
    required this.onMarkerTap,
    this.bottomInset = 0,
    this.notice,
    this.tileProvider,
  });

  final List<PostItem> posts;
  final String? selectedId;
  final ValueChanged<String> onMarkerTap;
  final double bottomInset;

  /// Shown over the top of the map.
  final Widget? notice;
  final TileProvider? tileProvider;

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
    final key = _postsKey;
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

  String get _postsKey => widget.posts.map((post) => post.id).join(',');

  LatLng? _pointFor(PostItem post) {
    if (!ApiPostsRepository.hasValidPublicCoordinates(post)) return null;
    return LatLng(
      post.details.address!.latitude!,
      post.details.address!.longitude!,
    );
  }

  /// Shows every result, with room for the pins, which stand on their point,
  /// and for the buttons and cards.
  CameraFit? get _resultsFit {
    final points = {for (final post in widget.posts) ?_pointFor(post)};
    if (points.isEmpty) return null;
    return CameraFit.coordinates(
      coordinates: points.toList(),
      padding: EdgeInsets.fromLTRB(64, 88, 40, 32 + widget.bottomInset),
      maxZoom: points.length == 1 ? 13 : 14,
    );
  }

  void _fitResults() {
    final fit = _resultsFit;
    if (fit == null) return;
    _controller.fitCamera(fit);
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
    // In the middle of the part above the cards.
    _controller.move(
      point,
      zoom < 12 ? 13 : zoom,
      offset: Offset(0, (_SellerPin.height - widget.bottomInset) / 2),
    );
  }

  Marker? _markerFor(PostItem post) {
    final point = _pointFor(post);
    if (point == null) return null;
    final seller = SearchCatalog.sellerFor(post);
    return Marker(
      key: ValueKey(post.id),
      point: point,
      width: _SellerPin.width,
      height: _SellerPin.height,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: () => widget.onMarkerTap(post.id),
        child: _SellerPin(
          avatar: seller?.avatarAsset ?? '',
          name: seller?.name ?? post.title,
          selected: post.id == widget.selectedId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      FlutterMap(
        mapController: _controller,
        options: MapOptions(
          initialCenter: LocationMap.defaultCenter,
          initialZoom: 11,
          initialCameraFit: _resultsFit,
          maxZoom: LocationMap.maxZoom,
          interactionOptions: mapInteraction,
          backgroundColor: mapLandColor(context),
          backgroundGridOptions: mapGrid(context),
          onMapReady: () {
            _ready = true;
            _fittedKey = _postsKey;
            _cameraPostId = widget.selectedId;
          },
        ),
        children: [
          MapTiles(tileProvider: widget.tileProvider, status: _tiles),
          MarkerLayer(
            markers: [
              // The selected pin last, so it is drawn on top.
              for (final post in [
                ...widget.posts.where((p) => p.id != widget.selectedId),
                ...widget.posts.where((p) => p.id == widget.selectedId),
              ])
                ?_markerFor(post),
            ],
          ),
        ],
      ),
      Positioned(
        right: 14,
        bottom: widget.bottomInset + 8,
        child: const MapAttribution(),
      ),
      Positioned(
        left: 14,
        bottom: widget.bottomInset + 8,
        child: MapControls(
          controller: _controller,
          maxZoom: LocationMap.maxZoom,
          onShowAll: widget.posts.isEmpty ? null : _fitResults,
        ),
      ),
      Positioned(
        top: 14,
        left: 14,
        right: 14,
        child: Column(
          spacing: 10,
          children: [
            ?widget.notice,
            BlocBuilder<MapTilesCubit, bool>(
              bloc: _tiles,
              builder: (context, unavailable) => unavailable
                  ? MapNotice(
                      message: LocationStrings.mapUnavailable,
                      onRetry: _tiles.retry,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    ],
  );
}

/// The seller's round photo with a short point below it. The point's tip is
/// the bottom centre of the box, so place it with `Alignment.topCenter`. The
/// chosen seller's is larger and has a ring in the strongest colour.
class _SellerPin extends StatelessWidget {
  const _SellerPin({
    required this.avatar,
    required this.name,
    required this.selected,
  });

  static const width = 50.0;
  static const height = 60.0;
  static const _tail = 9.0;
  static const _border = 3.0;

  final String avatar, name;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ring = selected
        ? theme.colorScheme.onSurface
        : theme.brightness == Brightness.dark
        ? AppColors.mapPinRingDark
        : AppColors.white;
    return AnimatedScale(
      scale: selected ? 1.12 : .88,
      alignment: Alignment.bottomCenter,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            bottom: 0,
            child: CustomPaint(
              size: const Size(16, _tail + 2),
              painter: _PinTailPainter(ring),
            ),
          ),
          Container(
            width: width,
            height: width,
            padding: const EdgeInsets.all(_border),
            decoration: BoxDecoration(
              color: ring,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: .35),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SellerAvatar(
              asset: avatar,
              name: name,
              size: width - _border * 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _PinTailPainter extends CustomPainter {
  const _PinTailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PinTailPainter old) => old.color != color;
}
