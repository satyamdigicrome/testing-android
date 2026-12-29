import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/create_post_strings.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/features/create_post/models/post_draft.dart';
import 'package:hywork/features/create_post/cubit/create_post_cubit.dart';
import 'package:hywork/features/create_post/widgets/post_sheet_field/post_sheet_field.dart';
import 'package:hywork/features/create_post/widgets/preparation_time_dialog/preparation_time_dialog.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class PostEditorOptionsFields extends StatelessWidget {
  const PostEditorOptionsFields({super.key, this.backendData, this.onTouched});
  final Map<String, dynamic>? backendData;
  final ValueChanged<String>? onTouched;

  static String _inventoryName(InventoryStatus status) => switch (status) {
    InventoryStatus.inStock => ProfilePostStrings.inStock,
    InventoryStatus.outOfStock => ProfilePostStrings.outOfStock,
    InventoryStatus.preOrder => ProfilePostStrings.preOrder,
  };

  @override
  Widget build(BuildContext context) {
    final editor = context.read<CreatePostCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTitledField(
          title: ProfilePostStrings.preparation,
          direction: TextDirection.rtl,
          child: PostSheetField<PreparationTime>(
            initialValue: backendData == null
                ? editor.state.preparationTime
                : PreparationTime.fromLabel(backendData!['preparationTime']),
            hint: ProfilePostStrings.preparationHint,
            label: (value) => value == PreparationTime.none
                ? ProfilePostStrings.noPreparation
                : CreatePostStrings.preparationLabel(value.days),
            choose: showPreparationTimeSheet,
            onChanged: (value) {
              editor.selectPreparationTime(value);
              onTouched?.call('preparationTime');
            },
          ),
        ),
        const SizedBox(height: 16),
        AppTitledField(
          title: ProfilePostStrings.inventory,
          direction: TextDirection.rtl,
          child: PostSheetField<InventoryStatus>(
            initialValue: backendData == null
                ? editor.state.inventoryStatus
                : switch (backendData!['inventoryStatus']) {
                    'available' => InventoryStatus.inStock,
                    'out_of_stock' => InventoryStatus.outOfStock,
                    _ => null,
                  },
            hint: ProfilePostStrings.inventoryHint,
            label: _inventoryName,
            choose: PostSheetField.list(
              title: ProfilePostStrings.inventory,
              values: InventoryStatus.values,
              label: _inventoryName,
            ),
            onChanged: (value) {
              editor.selectInventoryStatus(value);
              onTouched?.call('inventoryStatus');
            },
          ),
        ),
        const SizedBox(height: 16),
        AppTitledField(
          title: ProfilePostStrings.tags,
          direction: TextDirection.rtl,
          child: TypingDirection(
            initialText: editor.state.tags.join(', '),
            builder: (context, controller, direction) => TextFormField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: ProfilePostStrings.tagsHint,
              ),
              onChanged: (value) => editor.setTags(
                value
                    .split(RegExp('[,،]'))
                    .map((tag) => tag.trim().replaceFirst(RegExp(r'^#+'), ''))
                    .where((tag) => tag.isNotEmpty)
                    .toSet()
                    .toList(),
              ),
              textAlign: TextAlign.right,
              textDirection: direction,
            ),
          ),
        ),
      ],
    );
  }
}
