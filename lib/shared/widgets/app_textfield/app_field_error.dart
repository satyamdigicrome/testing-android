import 'package:flutter/widgets.dart';

import 'typing_direction.dart';

/// The message under an input that failed validation, written in the
/// direction of its own language so the full stop ends the sentence.
///
/// The input gives it its error style.
class AppFieldError extends StatelessWidget {
  const AppFieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Text(
    message,
    textAlign: TextAlign.right,
    textDirection: typingDirectionOf(message),
    overflow: TextOverflow.ellipsis,
  );
}
