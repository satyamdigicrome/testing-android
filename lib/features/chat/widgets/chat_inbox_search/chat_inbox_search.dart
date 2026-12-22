import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/cubit/chat_inbox_cubit.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class ChatInboxSearch extends StatelessWidget {
  const ChatInboxSearch({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 42),
        child: TypingDirection(
          controller: controller,
          builder: (context, controller, direction) => TextField(
            controller: controller,
            textDirection: direction,
            textAlign: TextAlign.right,
            textInputAction: TextInputAction.search,
            onChanged: (value) => context.read<ChatInboxCubit>().search(value),
            style: AppTextStyles.bodyText,
            decoration: InputDecoration(
              hintText: AppStrings.search,
              hintTextDirection: TextDirection.rtl,
              hintStyle: AppTextStyles.bodyText.copyWith(
                color: Theme.of(context).hintColor,
              ),
              suffixIcon: const Padding(
                padding: EdgeInsets.all(14),
                child: AppIcon(AppIcons.search, size: 20),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              filled: true,
              fillColor: colors.surfaceContainerHighest,
              isDense: true,
              border: border,
              enabledBorder: border,
              focusedBorder: border,
            ),
          ),
        ),
      ),
    );
  }
}
