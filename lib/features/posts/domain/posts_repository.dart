import 'package:hywork/features/create_post/models/gallery_attachment.dart';
import 'package:hywork/features/create_post/models/post_draft.dart';
import 'package:hywork/shared/models/post/post_item.dart';

import 'models/post_media_changes.dart';

abstract class PostsRepository {
  Future<List<PostItem>> load();

  Future<PostItem> update(
    String postId,
    PostDraft draft, {
    PostMediaChanges? mediaChanges,
  });

  Future<void> delete(String postId);

  Future<PostItem> publish(
    PostDraft draft,
    List<GalleryAttachment> attachments,
  );
}

class PostPublishException implements Exception {
  const PostPublishException(this.message);
  final String message;
}
