import 'package:flutter/foundation.dart';

/// Seller decisions made before shipping. The API has no accept route, so a
/// placed order stays on Accept / Reject until the seller accepts it here.
class SellerOrderAcceptance {
  static final ids = <String>{};
  static final changes = ValueNotifier<int>(0);

  static bool contains(String id) => ids.contains(id);

  static void accept(String id) {
    if (ids.add(id)) changes.value++;
  }
}
