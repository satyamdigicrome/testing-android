import 'package:hywork/shared/models/post/post_item.dart';
import 'package:hywork/shared/models/post/post_seller.dart';

class TeamProviderSelection {
  const TeamProviderSelection({
    required this.post,
    required this.provider,
    this.quantity = 100,
  });

  final PostItem post;
  final PostSeller provider;
  final int quantity;

  TeamProviderSelection withQuantity(int value) =>
      TeamProviderSelection(post: post, provider: provider, quantity: value);
}
