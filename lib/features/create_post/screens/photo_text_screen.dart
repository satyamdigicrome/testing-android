import 'dart:io';

import 'package:flutter/material.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/create_post/models/photo_text.dart';
import 'package:hywork/features/create_post/widgets/post_preview/photo_edit_scaffold.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/app_text_field.dart';

/// Writes a text on [photo]: a finger moves it, two fingers resize it.
class PhotoTextScreen extends StatefulWidget {
  const PhotoTextScreen({super.key, required this.photo, required this.size});

  final File photo;

  /// The size of [photo] in pixels.
  final Size size;

  @override
  State<PhotoTextScreen> createState() => _PhotoTextScreenState();
}

class _PhotoTextScreenState extends State<PhotoTextScreen> {
  static const _colors = [
    (AppColors.white, 'سفید'),
    (AppColors.black, 'مشکی'),
    (AppColors.destructive, 'قرمز'),
    (AppColors.callMessage, 'زرد'),
    (AppColors.analyticsOnline, 'سبز'),
    (AppColors.profileFollow, 'آبی'),
  ];

  final _controller = TextEditingController();
  var _text = const PhotoText();
  double _sizeAtStart = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _photo() => AspectRatio(
    aspectRatio: widget.size.aspectRatio,
    child: LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        onScaleStart: (_) => _sizeAtStart = _text.size,
        onScaleUpdate: (details) => setState(() {
          _text = _text.copyWith(
            size: details.pointerCount > 1
                ? _sizeAtStart * details.scale
                : null,
            center:
                _text.center +
                Offset(
                  details.focalPointDelta.dx / constraints.maxWidth,
                  details.focalPointDelta.dy / constraints.maxHeight,
                ),
          );
        }),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: CustomPaint(
            foregroundPainter: _TextPainter(_text),
            child: Image(
              image: ResizeImage(
                FileImage(widget.photo),
                width: 1440,
                height: 1440,
                policy: ResizeImagePolicy.fit,
              ),
              fit: BoxFit.fill,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _colorDot(Color color, String name) {
    final colors = Theme.of(context).colorScheme;
    final selected = color == _text.color;
    return Semantics(
      button: true,
      selected: selected,
      label: '${CreatePostStrings.photoTextColor}: $name',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _text = _text.copyWith(color: color)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Container(
            width: 32,
            height: 32,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? colors.onSurface : colors.surface,
                width: 2,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PhotoEditScaffold(
      title: CreatePostStrings.photoText,
      onDone: () => Navigator.of(context).pop(_text),
      photo: _photo(),
      controls: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: CreatePostStrings.photoTextBackground,
                  isSelected: _text.boxed,
                  onPressed: () => setState(
                    () => _text = _text.copyWith(boxed: !_text.boxed),
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: _text.boxed
                        ? colors.onSurface
                        : colors.surfaceContainerHighest,
                  ),
                  icon: AppIcon(
                    AppIcons.photoText,
                    size: 22,
                    color: _text.boxed ? colors.surface : colors.onSurface,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        for (final (color, name) in _colors)
                          _colorDot(color, name),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Semantics(
              label: CreatePostStrings.photoTextSize,
              child: Slider(
                min: PhotoText.minSize,
                max: PhotoText.maxSize,
                value: _text.size,
                activeColor: colors.onSurface,
                inactiveColor: colors.surfaceContainerHighest,
                onChanged: (value) =>
                    setState(() => _text = _text.copyWith(size: value)),
              ),
            ),
            AppTextField(
              controller: _controller,
              hint: CreatePostStrings.photoTextHint,
              autofocus: true,
              maxLength: 80,
              textInputAction: TextInputAction.done,
              onChanged: (value) =>
                  setState(() => _text = _text.copyWith(text: value)),
            ),
            const SizedBox(height: 8),
            Text(
              CreatePostStrings.photoTextHelp,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.badgeLabel.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextPainter extends CustomPainter {
  const _TextPainter(this.text);

  final PhotoText text;

  @override
  void paint(Canvas canvas, Size size) => text.paint(canvas, size);

  @override
  bool shouldRepaint(_TextPainter oldDelegate) => oldDelegate.text != text;
}
