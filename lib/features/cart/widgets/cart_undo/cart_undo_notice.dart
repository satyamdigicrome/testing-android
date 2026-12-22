// dart format width=100
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/responsiveness/app_responsiveness/app_responsiveness.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/cart/cubit/cart_cubit.dart';
import 'package:hywork/features/cart/models/cart_snapshot.dart';
import 'package:hywork/shared/cubits/countdown_cubit.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class CartUndoNotice extends StatelessWidget {
  const CartUndoNotice({super.key, required this.removal});

  final CartRemoval removal;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final remaining = (removal.expiresAt.difference(DateTime.now()).inMilliseconds / 1000)
        .ceil()
        .clamp(1, CartCubit.undoDuration.inSeconds);
    return BlocProvider(
      create: (_) => CountdownCubit(remaining, startImmediately: true),
      child: Material(
        color: colors.onSurface,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: AppResponsiveBuilder(
            builder: (context, responsive) {
              final information = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    removal.item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.bodyEmphasis.copyWith(color: colors.surface),
                    textDirection: typingDirectionOf(removal.item.title),
                  ),
                  Text(
                    CartStrings.removed,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.helper.copyWith(color: colors.surface),
                    textDirection: TextDirection.ltr,
                  ),
                ],
              );
              final actions = Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => context.read<CartCubit>().undoRemove(removal.item.id),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.surface,
                      textStyle: AppTextStyles.labelBold.copyWith(
                        fontFamily: AppTextStyles.fontFamily,
                      ),
                    ),
                    child: const Text(
                      CartStrings.undo,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  BlocBuilder<CountdownCubit, CountdownState>(
                    builder: (context, state) => Text(
                      CartStrings.undoCountdown(state.seconds),
                      style: AppTextStyles.label.copyWith(
                        color: colors.surface.withValues(alpha: .65),
                      ),
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              );
              if (responsive.width < 320 || MediaQuery.textScalerOf(context).scale(16) > 20) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [information, const SizedBox(height: 4), actions],
                );
              }
              return Row(
                children: [
                  actions,
                  const SizedBox(width: 12),
                  Expanded(child: information),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
