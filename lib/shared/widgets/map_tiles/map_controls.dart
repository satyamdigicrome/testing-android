import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

import 'map_surface.dart';

/// Zooms the map, and with [onShowAll] shows everything marked on it.
class MapControls extends StatelessWidget {
  const MapControls({
    super.key,
    required this.controller,
    this.minZoom = 3,
    this.maxZoom = 19,
    this.onShowAll,
  });

  static const width = 42.0;

  final MapController controller;
  final double minZoom, maxZoom;
  final VoidCallback? onShowAll;

  void _zoomBy(double steps) {
    final camera = controller.camera;
    controller.move(
      camera.center,
      (camera.zoom + steps).clamp(minZoom, maxZoom).toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget button(String icon, String label, VoidCallback onPressed) =>
        IconButton(
          tooltip: label,
          onPressed: onPressed,
          constraints: const BoxConstraints.tightFor(width: width, height: 42),
          padding: EdgeInsets.zero,
          icon: AppIcon(icon, size: 21, color: colors.onSurface),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onShowAll case final onShowAll?) ...[
          MapSurface(
            child: button(
              AppIcons.target,
              CreatePostStrings.showAllOnMap,
              onShowAll,
            ),
          ),
          const SizedBox(height: 10),
        ],
        MapSurface(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              button(AppIcons.add, CreatePostStrings.zoomIn, () => _zoomBy(1)),
              const SizedBox(
                width: 22,
                child: Divider(height: 1),
              ),
              button(
                AppIcons.minus,
                CreatePostStrings.zoomOut,
                () => _zoomBy(-1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A message over the top of the map.
class MapNotice extends StatelessWidget {
  const MapNotice({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return MapSurface(
      child: Padding(
        padding: EdgeInsets.fromLTRB(onRetry == null ? 14 : 4, 4, 14, 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              AppIcon(
                onRetry == null ? AppIcons.info : AppIcons.warning,
                size: 20,
                color: colors.onSurface,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.helper.copyWith(
                    color: colors.onSurface,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.right,
                  textDirection: typingDirectionOf(message),
                ),
              ),
              if (onRetry != null)
                TextButton(
                  onPressed: onRetry,
                  child: Text(
                    CreatePostStrings.retry,
                    style: AppTextStyles.labelBold.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Names the source of the map, which its licence asks for.
class MapAttribution extends StatelessWidget {
  const MapAttribution({super.key, this.linked = true});

  /// Whether a tap opens the licence.
  final bool linked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppTheme.sheetColor(theme.brightness).withValues(alpha: .78),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: linked
            ? () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          child: Text(
            CreatePostStrings.mapAttribution,
            style: AppTextStyles.micro.copyWith(
              color: theme.colorScheme.onSurface,
            ),
            textDirection: TextDirection.ltr,
            textScaler: TextScaler.noScaling,
          ),
        ),
      ),
    );
  }
}
