import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// The street map in gray, light or dark like the theme.
class MapTiles extends StatelessWidget {
  const MapTiles({super.key, this.tileProvider, this.onError});

  final TileProvider? tileProvider;
  final VoidCallback? onError;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final sign = dark ? -1.0 : 1.0, offset = dark ? 255.0 : 0.0;
    final gray = [.2126 * sign, .7152 * sign, .0722 * sign, 0.0, offset];
    return ColorFiltered(
      colorFilter: ColorFilter.matrix([
        ...gray,
        ...gray,
        ...gray,
        ...[0, 0, 0, 1, 0],
      ]),
      child: TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.hywork.hywork',
        tileProvider: tileProvider,
        errorTileCallback: (_, _, _) => onError?.call(),
      ),
    );
  }
}
