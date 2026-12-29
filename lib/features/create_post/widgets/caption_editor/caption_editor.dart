import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/features/create_post/widgets/caption_editor/client_caption_toolbar.dart';
import 'package:hywork/features/create_post/widgets/link_dialog/link_dialog.dart';

class CaptionEditor extends StatefulWidget {
  const CaptionEditor({
    super.key,
    required this.controller,
    this.hasError = false,
  });
  final QuillController controller;
  final bool hasError;
  @override
  State<CaptionEditor> createState() => _CaptionEditorState();
}

class _CaptionEditorState extends State<CaptionEditor> {
  final _focusNode = FocusNode();
  final _scrollController = ScrollController();
  @override
  void dispose() {
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    locale: const Locale('en'),
    delegates: const [
      ...GlobalMaterialLocalizations.delegates,
      FlutterQuillLocalizations.delegate,
    ],
    child: Builder(
      builder: (context) {
        final placeholder = DefaultStyles.getInstance(context).placeHolder!;
        return DecoratedBox(
          // Above the toolbar, whose buttons scroll under the round corners.
          position: DecorationPosition.foreground,
          decoration: AppTheme.fieldBox(
            Theme.of(context).colorScheme,
            hasError: widget.hasError,
          ),
          child: ClipRRect(
            borderRadius: AppTheme.fieldBorderRadius,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QuillSimpleToolbar(
                  controller: widget.controller,
                  config: QuillSimpleToolbarConfig(
                    buttonOptions: clientCaptionButtons(context),
                    multiRowsDisplay: false,
                    showFontFamily: false,
                    showFontSize: false,
                    showSmallButton: false,
                    showInlineCode: false,
                    showColorButton: false,
                    showBackgroundColorButton: false,
                    showHeaderStyle: false,
                    showListCheck: false,
                    showCodeBlock: false,
                    showQuote: false,
                    showSubscript: false,
                    showSuperscript: false,
                    showSearchButton: false,
                    embedButtons: clientCaptionAlignmentButtons(context),
                    showDirection: true,
                  ),
                ),
                const Divider(height: 1),
                SizedBox(
                  height: 180,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: QuillEditor.basic(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      scrollController: _scrollController,
                      config: QuillEditorConfig(
                        placeholder: CreatePostStrings.writeCaption,
                        linkActionPickerDelegate: chooseCaptionLinkAction,
                        padding: const EdgeInsets.all(12),
                        customStyles: DefaultStyles(
                          placeHolder: placeholder.copyWith(
                            style: placeholder.style.copyWith(
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
