import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The theme for bottom sheets and dialogs opened from [context]: gray in dark
/// mode and white in light mode, as on Instagram.
ThemeData popupSheetTheme(BuildContext context) =>
    AppTheme.sheet(Theme.of(context).brightness);

Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
  bool isScrollControlled = false,
  bool showDragHandle = false,
}) {
  ContextMenuController.removeAny();
  FocusScope.of(context).unfocus();
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    isScrollControlled: isScrollControlled,
    backgroundColor: AppColors.transparent,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: AppTheme.sheetShape,
    clipBehavior: Clip.antiAlias,
    builder: (sheetContext) {
      final theme = popupSheetTheme(context);
      return Theme(
        data: theme,
        child: Material(
          color: theme.colorScheme.surface,
          child: Localizations.override(
            context: sheetContext,
            locale: const Locale('en'),
            child: showDragHandle
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppSheetHandle(),
                      const SizedBox(height: 12),
                      Flexible(child: builder(sheetContext)),
                    ],
                  )
                : builder(sheetContext),
          ),
        ),
      );
    },
  );
}

Future<T?> showPostDialog<T>(
  BuildContext context,
  Widget dialog, {
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  return showAppBottomSheet<T>(
    context,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: dialog,
    ),
  );
}

class PostDialog extends StatelessWidget {
  const PostDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.textDirection,
    this.fill = false,
  });
  final String title;
  final Widget child;
  final Widget? actions;
  final TextDirection? textDirection;

  /// Takes the whole height it is given, with the [actions] at the bottom.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    // Clear of the phone's own buttons.
    final padding = EdgeInsets.fromLTRB(
      20,
      0,
      20,
      math.max(20, MediaQuery.paddingOf(context).bottom + 8),
    );
    // Instagram's sheet top: the handle and the title in the middle.
    final header = AppSheetHeader(title: title, textDirection: textDirection);
    if (fill) {
      return LayoutBuilder(
        builder: (context, constraints) => constraints.maxHeight < 240
            ? _scrolling(padding, header)
            : Padding(
                padding: padding,
                child: Column(
                  children: [
                    header,
                    Expanded(child: SingleChildScrollView(child: child)),
                    if (actions != null) ...[
                      const SizedBox(height: 16),
                      actions!,
                    ],
                  ],
                ),
              ),
      );
    }
    final available =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom -
        MediaQuery.paddingOf(context).top;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: (available * .94).clamp(0, double.infinity),
      ),
      child: _scrolling(padding, header),
    );
  }

  Widget _scrolling(EdgeInsets padding, Widget header) => SingleChildScrollView(
    padding: padding,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        child,
        if (actions != null) ...[const SizedBox(height: 24), actions!],
      ],
    ),
  );
}

class PostDialogActions extends StatelessWidget {
  const PostDialogActions({
    super.key,
    required this.onDone,
    this.doneLabel = CreatePostStrings.done,
  });
  final VoidCallback? onDone;
  final String doneLabel;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: AppButton(
          label: CreatePostStrings.cancel,
          variant: AppButtonVariant.outlined,
          height: 44,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: AppButton(label: doneLabel, height: 44, onPressed: onDone),
      ),
    ],
  );
}

class PostChoiceTile extends StatelessWidget {
  const PostChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });
  final String label;
  final bool selected, enabled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: ListTile(
      enabled: enabled,
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: SizedBox.square(
        dimension: 24,
        child: selected
            ? DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.onSurface
                      .withValues(alpha: .22),
                ),
                child: const Center(child: AppIcon(AppIcons.check, size: 16)),
              )
            : null,
      ),
      title: Text(
        label,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.right,
      ),
    ),
  );
}

class PostChoiceDialog<T> extends StatelessWidget {
  const PostChoiceDialog({
    super.key,
    required this.title,
    required this.values,
    required this.label,
    this.selected,
    this.isSelected,
    this.isEnabled,
    this.tall = false,
  });
  final String title;
  final List<T> values;
  final String Function(T) label;
  final T? selected;

  /// For more than one tick, in place of [selected].
  final bool Function(T)? isSelected;
  final bool Function(T)? isEnabled;
  final bool tall;
  @override
  Widget build(BuildContext context) => PostDialog(
    title: title,
    child: SizedBox(
      height: tall ? MediaQuery.sizeOf(context).height * .7 : null,
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final value in values)
            PostChoiceTile(
              label: label(value),
              selected: isSelected?.call(value) ?? value == selected,
              enabled: isEnabled?.call(value) ?? true,
              onTap: () => Navigator.of(context).pop(value),
            ),
          const SizedBox(height: 42),
        ],
      ),
    ),
  );
}
