import 'package:hywork/shared/widgets/app_field_title/app_field_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/profile_post_strings.dart';
import 'package:hywork/features/create_post/models/post_draft.dart';
import 'package:hywork/features/create_post/cubit/create_post_cubit.dart';
import 'package:hywork/features/create_post/widgets/post_sheet_field/post_sheet_field.dart';

import '../../helpers/post_editor_validation.dart';

class PostEditorPricingFields extends StatelessWidget {
  const PostEditorPricingFields({
    super.key,
    this.backend = false,
    this.backendData,
    this.onTouched,
  });
  final bool backend;
  final Map<String, dynamic>? backendData;
  final ValueChanged<String>? onTouched;

  static String _unitName(PostUnit unit) =>
      ProfilePostStrings.unitNames[unit.name]!;

  @override
  Widget build(BuildContext context) {
    final editor = context.read<CreatePostCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTitledField(
          title: ProfilePostStrings.price,
          direction: TextDirection.rtl,
          child: TextFormField(
            initialValue: AppStrings.persianDigits(editor.state.price),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              hintText: ProfilePostStrings.priceHint,
            ),
            validator: PostEditorValidation.price,
            onChanged: editor.updatePrice,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
        ),
        const SizedBox(height: 16),
        AppTitledField(
          title: ProfilePostStrings.discount,
          direction: TextDirection.rtl,
          child: TextFormField(
            initialValue: AppStrings.persianDigits(editor.state.discount),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              hintText: ProfilePostStrings.discountHint,
            ),
            validator: PostEditorValidation.discount,
            onChanged: editor.updateDiscount,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
        ),
        const SizedBox(height: 16),
        AppTitledField(
          title: ProfilePostStrings.stock,
          direction: TextDirection.rtl,
          child: TextFormField(
            initialValue: AppStrings.persianDigits(editor.state.warehouseStock),
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: ProfilePostStrings.stockHint,
            ),
            validator: PostEditorValidation.stock,
            onChanged: editor.updateWarehouseStock,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
        ),
        const SizedBox(height: 16),
        AppTitledField(
          title: ProfilePostStrings.unit,
          direction: TextDirection.rtl,
          child: PostSheetField<PostUnit>(
            initialValue: backend
                ? PostUnit.fromName(
                    backendData?['unit'] is String
                        ? backendData!['unit'] as String
                        : null,
                  )
                : editor.state.unit,
            hint: ProfilePostStrings.unitHint,
            label: _unitName,
            choose: PostSheetField.list(
              title: ProfilePostStrings.unit,
              values: PostUnit.values,
              label: _unitName,
            ),
            onChanged: (value) {
              editor.selectUnit(value);
              onTouched?.call('unit');
            },
          ),
        ),
      ],
    );
  }
}
