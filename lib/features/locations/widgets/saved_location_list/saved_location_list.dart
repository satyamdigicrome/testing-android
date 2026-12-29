import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/locations/cubit/locations_cubit.dart';

class SavedLocationList extends StatelessWidget {
  const SavedLocationList({
    super.key,
    required this.locations,
    required this.selected,
    required this.onSelected,
    this.selectedKey,
  });
  final List<SavedLocation> locations;
  final String? selected;
  final ValueChanged<SavedLocation> onSelected;

  /// Given to the selected location, so the screen can scroll to it.
  final Key? selectedKey;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final location in locations)
        Padding(
          key: selected == location.label ? selectedKey : null,
          padding: const EdgeInsets.only(bottom: 4),
          child: OutlinedButton(
            onPressed: () => onSelected(location),
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerRight,
              minimumSize: const Size.fromHeight(42),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              backgroundColor: selected == location.label
                  ? Theme.of(context).colorScheme.surfaceContainerHighest
                  : null,
              side: Theme.of(
                context,
              ).inputDecorationTheme.enabledBorder?.borderSide,
              shape: const RoundedRectangleBorder(
                borderRadius: AppTheme.fieldBorderRadius,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  location.label,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.label,
                  textDirection: TextDirection.ltr,
                ),
                if (location.address?.address case final address?
                    when address.isNotEmpty)
                  Text(
                    address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.smallPrint.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
              ],
            ),
          ),
        ),
    ],
  );
}
