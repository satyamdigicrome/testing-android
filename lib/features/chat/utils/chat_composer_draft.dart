import 'package:flutter/widgets.dart';

void clearSentComposerDraft(TextEditingController controller, String sentText) {
  final current = controller.text;
  if (current == sentText) {
    controller.clear();
    return;
  }
  if (sentText.isNotEmpty && current.startsWith(sentText)) {
    final remaining = current.substring(sentText.length);
    controller.value = TextEditingValue(
      text: remaining,
      selection: TextSelection.collapsed(offset: remaining.length),
    );
  }
}
