import 'package:hywork/features/create_post/models/gallery_attachment.dart';

class PostMediaChanges {
  PostMediaChanges({
    required Iterable<String> retainedPaths,
    required Iterable<GalleryAttachment> additions,
  }) : retainedPaths = List.unmodifiable(retainedPaths),
       additions = List.unmodifiable(additions);
  final List<String> retainedPaths;
  final List<GalleryAttachment> additions;
}
