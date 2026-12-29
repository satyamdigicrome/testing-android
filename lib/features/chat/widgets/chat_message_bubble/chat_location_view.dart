import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_location.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/shared/widgets/map_pin/map_pin.dart';
import 'package:hywork/shared/widgets/map_tiles/map_controls.dart';
import 'package:hywork/shared/widgets/map_tiles/map_tiles.dart';

class ChatLocationView extends StatelessWidget {
  const ChatLocationView({
    super.key,
    required this.location,
    required this.foreground,
    this.onOpen,
  });
  final ChatLocation location;
  final Color foreground;
  final VoidCallback? onOpen;
  Future<void> _open(BuildContext context) async {
    onOpen?.call();
    try {
      if (await launchUrl(
        location.mapUri,
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      // Reported below.
    }
    if (context.mounted) AppToast.error(context, AppStrings.locationOpenFailed);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppStrings.openLocation,
    button: true,
    child: InkWell(
      onTap: () => _open(context),
      child: SizedBox(
        width: 220,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(height: 130, child: _map(context)),
            ),
            const SizedBox(height: 8),
            Text(
              location.address,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              textDirection: typingDirectionOf(location.address),
              style: AppTextStyles.label.copyWith(color: foreground),
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 4),
            Text(
              AppStrings.openLocation,
              style: AppTextStyles.helper.copyWith(
                color: foreground,
                decoration: TextDecoration.underline,
                decorationColor: foreground,
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
      ),
    ),
  );

  /// A still picture of the map; a tap anywhere opens it in the map app.
  Widget _map(BuildContext context) {
    final point = LatLng(location.latitude, location.longitude);
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          FlutterMap(
            key: ValueKey(point),
            options: MapOptions(
              initialCenter: point,
              initialZoom: 15,
              backgroundColor: mapLandColor(context),
              backgroundGridOptions: mapGrid(context),
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.none,
              ),
            ),
            children: [
              const MapTiles(),
              MarkerLayer(
                markers: [
                  Marker(
                    point: point,
                    width: MapPin.width,
                    height: MapPin.height,
                    alignment: Alignment.topCenter,
                    child: const MapPin(),
                  ),
                ],
              ),
            ],
          ),
          const Positioned(
            right: 6,
            bottom: 6,
            child: MapAttribution(linked: false),
          ),
        ],
      ),
    );
  }
}
