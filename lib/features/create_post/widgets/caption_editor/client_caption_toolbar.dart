import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/features/create_post/widgets/link_dialog/link_dialog.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

QuillToolbarToggleStyleButtonOptions _toggle(String asset, String tooltip) =>
    QuillToolbarToggleStyleButtonOptions(
      tooltip: tooltip,
      childBuilder: (dynamic _, dynamic value) {
        final extra = value as QuillToolbarToggleStyleButtonExtraOptions;
        return _CaptionIconButton(
          asset: asset,
          tooltip: tooltip,
          selected: extra.isToggled,
          onPressed: extra.onPressed,
        );
      },
    );

QuillSimpleToolbarButtonOptions clientCaptionButtons(BuildContext context) {
  final labels = FlutterQuillLocalizations.of(context)!;
  return QuillSimpleToolbarButtonOptions(
    bold: _toggle(AppIcons.bold, labels.bold),
    italic: _toggle(AppIcons.italic, labels.italic),
    underLine: _toggle(AppIcons.underline, labels.underline),
    strikeThrough: _toggle(AppIcons.strikethrough, labels.strikeThrough),
    // The editor is already right to left, so this switches a line to left to
    // right, for example for English text.
    direction: _toggle(AppIcons.textDirection, labels.textDirection),
    linkStyle: QuillToolbarLinkStyleButtonOptions(
      tooltip: CreatePostStrings.link,
      childBuilder: (dynamic _, dynamic value) {
        final extra = value as QuillToolbarLinkStyleButtonExtraOptions;
        return _CaptionIconButton(
          asset: AppIcons.link,
          tooltip: CreatePostStrings.link,
          selected: QuillTextLink.isSelected(extra.controller),
          onPressed: () => insertCaptionLink(extra.context, extra.controller),
        );
      },
    ),
    undoHistory: QuillToolbarHistoryButtonOptions(
      tooltip: CreatePostStrings.undo,
      childBuilder: (dynamic _, dynamic value) {
        final extra = value as QuillToolbarHistoryButtonExtraOptions;
        return _CaptionIconButton(
          asset: AppIcons.undo,
          tooltip: CreatePostStrings.undo,
          onPressed: extra.canPressed ? extra.onPressed : null,
        );
      },
    ),
    redoHistory: QuillToolbarHistoryButtonOptions(
      tooltip: CreatePostStrings.redo,
      childBuilder: (dynamic _, dynamic value) {
        final extra = value as QuillToolbarHistoryButtonExtraOptions;
        return _CaptionIconButton(
          asset: AppIcons.redo,
          tooltip: CreatePostStrings.redo,
          onPressed: extra.canPressed ? extra.onPressed : null,
        );
      },
    ),
    base: QuillToolbarBaseButtonOptions(
      iconTheme: QuillIconTheme(
        iconButtonSelectedData: IconButtonData(
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(
              Theme.of(context).colorScheme.primary,
            ),
            foregroundColor: WidgetStatePropertyAll(
              Theme.of(context).colorScheme.onPrimary,
            ),
            iconColor: WidgetStatePropertyAll(
              Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        ),
        iconButtonUnselectedData: IconButtonData(
          style: ButtonStyle(
            foregroundColor: WidgetStatePropertyAll(
              Theme.of(context).colorScheme.onSurface,
            ),
            iconColor: WidgetStatePropertyAll(
              Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Captions are typed right to left, where Quill's "left" alignment means the
/// start of the line: the right edge. These buttons swap the two so each one
/// moves the text to the side its icon shows.
List<EmbedButtonBuilder> clientCaptionAlignmentButtons(BuildContext context) {
  final labels = FlutterQuillLocalizations.of(context)!;
  final base = clientCaptionButtons(context).base;
  EmbedButtonBuilder button(Attribute attribute, String icon, String label) =>
      (context, embedContext) => QuillToolbarToggleStyleButton(
        controller: embedContext.controller,
        attribute: attribute,
        baseOptions: base,
        options: _toggle(icon, label),
      );
  return [
    button(Attribute.rightAlignment, AppIcons.alignLeft, labels.alignLeft),
    button(Attribute.centerAlignment, AppIcons.alignCenter, labels.alignCenter),
    button(Attribute.leftAlignment, AppIcons.alignRight, labels.alignRight),
    button(
      Attribute.justifyAlignment,
      AppIcons.alignJustify,
      labels.alignJustify,
    ),
  ];
}

class _CaptionIconButton extends StatelessWidget {
  const _CaptionIconButton({
    required this.asset,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
  });
  final String asset, tooltip;
  final VoidCallback? onPressed;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      isSelected: selected,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: selected ? colors.primary : AppColors.transparent,
        foregroundColor: selected ? colors.onPrimary : colors.onSurface,
        disabledForegroundColor: colors.onSurface.withValues(alpha: .4),
      ),
      icon: AppIcon(asset, size: 20),
    );
  }
}
