import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';

import 'package:hywork/core/localization/strings/post_detail_strings.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

/// The post's specifications: names down the right, values beside them, and a
/// thin line under every row.
class PostFeaturesTable extends StatelessWidget {
  const PostFeaturesTable({
    super.key,
    this.features = PostDetailStrings.features,
  });

  final List<(String, String)> features;

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).colorScheme.onSurface.withValues(alpha: .1);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            PostDetailStrings.featuresHeading,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: AppTextStyles.specificationsHeading.copyWith(
              fontSize: 18,
              fontWeight: AppTextStyles.bold,
            ),
          ),
          const SizedBox(height: 14),
          for (final (name, value) in features)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: line, width: .8)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  textDirection: TextDirection.ltr,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 9, child: _text(value)),
                    const SizedBox(width: 20),
                    Expanded(flex: 7, child: _text(name)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _text(String text) => Text(
    text,
    textAlign: TextAlign.right,
    textDirection: typingDirectionOf(text),
    style: AppTextStyles.label.copyWith(fontSize: 15, height: 1.4),
  );
}
