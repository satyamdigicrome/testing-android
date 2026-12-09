import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

/// Title shown above a form field, so the field keeps its name after the user
/// types into it (a placeholder alone disappears).
///
/// Usage:
/// ```dart
/// Column(
///   crossAxisAlignment: CrossAxisAlignment.stretch,
///   children: [AppFieldTitle(ProfileEditStrings.name), TextFormField(...)],
/// )
/// ```
class AppFieldTitle extends StatelessWidget {
  const AppFieldTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
    child: Text(
      text,
      // Same right-aligned convention as the rest of the app's form copy.
      textAlign: TextAlign.right,
      textDirection: TextDirection.ltr,
      style: AppTextStyles.labelMedium.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

/// A form field with its [AppFieldTitle] above it. Keep a placeholder (hint)
/// inside the field too: the title names the field, the hint shows what to
/// type.
class AppTitledField extends StatelessWidget {
  const AppTitledField({
    super.key,
    required this.title,
    required this.child,
    this.direction,
  });

  final String title;
  final Widget child;

  /// Optional ambient direction for [child] (many forms wrap fields in a
  /// `Directionality` so their decoration lays out right-to-left).
  final TextDirection? direction;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppFieldTitle(title),
      if (direction == null)
        child
      else
        Directionality(textDirection: direction!, child: child),
    ],
  );
}
