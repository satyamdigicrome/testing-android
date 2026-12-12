import 'package:flutter/foundation.dart';

class SellerOrderAcceptance {
  static final ids = <String>{};
  static final changes = ValueNotifier<int>(0);

  static bool contains(String id) => ids.contains(id);

  static void accept(String id) {
    if (ids.add(id)) changes.value++;
  }
}
