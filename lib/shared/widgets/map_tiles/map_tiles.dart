import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/shared/cubits/map_tiles_cubit.dart';

/// How the app's maps move: dragging and zooming, but never turning, so north
/// stays up.
final mapInteraction = InteractionOptions(
  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
  cursorKeyboardRotationOptions: CursorKeyboardRotationOptions.disabled(),
);

/// The colour of the land, shown while its pictures are on their way.
Color mapLandColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? AppColors.mapLandDark
    : AppColors.mapLandLight;

/// Faint lines on the land until then.
PlaceholderGridOptions mapGrid(BuildContext context) => PlaceholderGridOptions(
  color: Theme.of(context).brightness == Brightness.dark
      ? AppColors.mapGridDark
      : AppColors.mapGridLight,
);

/// The street map in quiet colours: charcoal in the dark theme, pale in the
/// light one.
class MapTiles extends StatelessWidget {
  const MapTiles({super.key, this.tileProvider, this.status});

  final TileProvider? tileProvider;

  /// Follows whether the pictures arrive, and asks again for those that don't.
  final MapTilesCubit? status;

  /// The colours turned upside down in brightness only, so that parks stay
  /// green and water blue, then softened.
  static const _dark = ColorFilter.matrix([
    ...[.019, -.762, -.077, 0, 229.1],
    ...[-.227, -.516, -.077, 0, 230.1],
    ...[-.227, -.762, .169, 0, 235.1],
    ...[0, 0, 0, 1, 0],
  ]);

  /// The same softness for the light theme.
  static const _light = ColorFilter.matrix([
    ...[.474, .451, .046, 0, 8],
    ...[.134, .790, .046, 0, 8],
    ...[.134, .451, .385, 0, 9],
    ...[0, 0, 0, 1, 0],
  ]);

  /// From near, the side streets are white, brighter than the land, so [_dark]
  /// would turn them black. This draws over them what [_dark] turns into a gray
  /// lighter than the land, as the streets are from afar.
  static const _streets = ColorFilter.matrix([
    ...[0, 0, 0, 0, 188],
    ...[0, 0, 0, 0, 188],
    ...[0, 0, 0, 0, 190],
    ...[3.61, 12.16, 1.23, 0, -4097],
  ]);
  static const _streetsFrom = 12;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ColorFiltered(
      colorFilter: dark ? _dark : _light,
      child: TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.hywork.hywork',
        tileProvider: tileProvider,
        errorTileCallback: (tile, _, _) => status?.tileFailed(tile),
        tileBuilder: (_, picture, tile) {
          status?.tileShown(tile);
          if (!dark || tile.coordinates.z < _streetsFrom) return picture;
          return Stack(
            fit: StackFit.expand,
            children: [
              picture,
              ColorFiltered(colorFilter: _streets, child: picture),
            ],
          );
        },
      ),
    );
  }
}
