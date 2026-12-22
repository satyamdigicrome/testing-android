import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/models/chat_location.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/shared/widgets/map_pin/map_pin.dart';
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
    final colors = Theme.of(context).colorScheme;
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
              backgroundColor: colors.surfaceContainerHighest,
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
          Positioned(
            right: 0,
            bottom: 0,
            child: ColoredBox(
              color: colors.surface.withValues(alpha: .8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                child: Text(
                  CreatePostStrings.mapAttribution,
                  style: AppTextStyles.smallPrint.copyWith(
                    color: colors.onSurface,
                  ),
                  textScaler: TextScaler.noScaling,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
