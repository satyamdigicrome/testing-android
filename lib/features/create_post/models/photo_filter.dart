import 'package:hywork/core/localization/strings/create_post_strings.dart';

/// A look for a photo: a colour matrix, as [ColorFilter.matrix] takes it.
enum PhotoFilter {
  original(CreatePostStrings.filterOriginal, null),
  bright(CreatePostStrings.filterBright, [
    1.12, 0, 0, 0, 14, //
    0, 1.12, 0, 0, 14,
    0, 0, 1.12, 0, 14,
    0, 0, 0, 1, 0,
  ]),
  vivid(CreatePostStrings.filterVivid, [
    1.394, -.358, -.036, 0, 0, //
    -.106, 1.142, -.036, 0, 0,
    -.106, -.358, 1.464, 0, 0,
    0, 0, 0, 1, 0,
  ]),
  contrast(CreatePostStrings.filterContrast, [
    1.28, 0, 0, 0, -36, //
    0, 1.28, 0, 0, -36,
    0, 0, 1.28, 0, -36,
    0, 0, 0, 1, 0,
  ]),
  warm(CreatePostStrings.filterWarm, [
    1.12, 0, 0, 0, 10, //
    0, 1.03, 0, 0, 4,
    0, 0, .88, 0, 0,
    0, 0, 0, 1, 0,
  ]),
  cool(CreatePostStrings.filterCool, [
    .9, 0, 0, 0, 0, //
    0, 1.02, 0, 0, 2,
    0, 0, 1.14, 0, 10,
    0, 0, 0, 1, 0,
  ]),
  fade(CreatePostStrings.filterFade, [
    .82, .04, .02, 0, 34, //
    .02, .82, .02, 0, 34,
    .02, .04, .8, 0, 36,
    0, 0, 0, 1, 0,
  ]),
  vintage(CreatePostStrings.filterVintage, [
    .393, .769, .189, 0, 0, //
    .349, .686, .168, 0, 0,
    .272, .534, .131, 0, 0,
    0, 0, 0, 1, 0,
  ]),
  mono(CreatePostStrings.filterMono, [
    .2126, .7152, .0722, 0, 0, //
    .2126, .7152, .0722, 0, 0,
    .2126, .7152, .0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  const PhotoFilter(this.label, this.matrix);

  final String label;

  /// Null leaves the photo as it is.
  final List<double>? matrix;
}
