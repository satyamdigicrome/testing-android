import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';
import 'package:hywork/features/posts/presentation/widgets/actions/post_owner_action_tile.dart';
import 'package:hywork/shared/widgets/app_textfield/app_text_field.dart';

/// Asks for a link and its text, starting with what is selected, and puts them
/// into the caption.
Future<void> insertCaptionLink(
  BuildContext context,
  QuillController controller,
) async {
  final current = QuillTextLink.prepare(controller);
  final link = await showPostDialog<QuillTextLink>(
    context,
    LinkDialog(text: current.text, link: current.link),
  );
  link?.submit(controller);
}

/// What can be done with a link in the caption, shown on holding it.
Future<LinkMenuAction> chooseCaptionLinkAction(
  BuildContext context,
  String link,
  Object _,
) async {
  final action = await showAppBottomSheet<LinkMenuAction>(
    context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (action, label, icon) in const [
              (
                LinkMenuAction.launch,
                CreatePostStrings.openLink,
                AppIcons.globe,
              ),
              (LinkMenuAction.copy, CreatePostStrings.copyLink, AppIcons.copy),
              (
                LinkMenuAction.remove,
                CreatePostStrings.removeLink,
                AppIcons.trash,
              ),
            ])
              PostOwnerActionTile(
                label: label,
                icon: icon,
                onTap: () => Navigator.of(sheetContext).pop(action),
              ),
          ],
        ),
      ),
    ),
  );
  return action ?? LinkMenuAction.none;
}

class LinkDialog extends StatefulWidget {
  const LinkDialog({super.key, this.text = '', this.link});

  final String text;
  final String? link;

  @override
  State<LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends State<LinkDialog> {
  final _form = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.text);
  late final _link = TextEditingController(text: widget.link);

  static final _scheme = RegExp(r'^(https?://|mailto:|tel:|sms:)\S+$');
  static final _site = RegExp(r'^[^\s/:.]+(\.[^\s/:.]+)+(:\d+)?([/?#]\S*)?$');

  @override
  void dispose() {
    _text.dispose();
    _link.dispose();
    super.dispose();
  }

  /// The link as typed, with `https://` when only a site was typed; null while
  /// it is not a link.
  String? get _address {
    final link = AppStrings.latinDigits(_link.text).trim();
    if (_scheme.hasMatch(link.toLowerCase())) return link;
    return _site.hasMatch(link) ? 'https://$link' : null;
  }

  void _done() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(QuillTextLink(_text.text.trim(), _address));
  }

  @override
  Widget build(BuildContext context) => PostDialog(
    title: widget.link == null
        ? CreatePostStrings.addLink
        : CreatePostStrings.editLink,
    actions: PostDialogActions(onDone: _done),
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _text,
            title: CreatePostStrings.linkText,
            hint: CreatePostStrings.linkTextHint,
            autofocus: widget.text.isEmpty,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                value!.trim().isEmpty ? CreatePostStrings.linkTextHint : null,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _link,
            title: CreatePostStrings.link,
            hint: CreatePostStrings.linkHint,
            autofocus: widget.text.isNotEmpty,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _done(),
            validator: (_) =>
                _address == null ? CreatePostStrings.linkInvalid : null,
          ),
        ],
      ),
    ),
  );
}
