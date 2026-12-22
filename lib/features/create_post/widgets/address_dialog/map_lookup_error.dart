import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';

class MapLookupError extends StatelessWidget {
  const MapLookupError({super.key, required this.message, this.onRetry});

  final String message;

  /// Null when looking the address up again would not help.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (onRetry != null)
        TextButton(
          onPressed: onRetry,
          child: const Text(
            CreatePostStrings.retry,
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
          ),
        ),
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: Text(
            message,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
        ),
      ),
    ],
  );
}
