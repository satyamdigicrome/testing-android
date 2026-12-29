import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/shared/models/post/post_attributes.dart';

export 'package:hywork/shared/models/post/post_attributes.dart';
export 'package:hywork/shared/models/post/post_unit.dart';

export 'preparation_time.dart';

enum InventoryStatus {
  inStock(AppStrings.stockAvailable),
  outOfStock(AppStrings.stockUnavailable),
  preOrder(AppStrings.preOrder);

  const InventoryStatus(this.label);
  final String label;
}

class AddressSelection {
  const AddressSelection({required this.selected, required this.saved});
  final PostAddress selected;
  final List<PostAddress> saved;
}

class ScheduleSelection {
  const ScheduleSelection(this.schedule);
  final PostSchedule? schedule;
}
