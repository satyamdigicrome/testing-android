import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/app_sheet/app_sheet_header.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/team/domain/team_request.dart';
import 'package:hywork/features/team/presentation/cubit/team_request_cubit.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';
import 'package:hywork/features/create_post/widgets/post_dialog/post_dialog.dart';

class TeamRequestStatusSheet extends StatelessWidget {
  const TeamRequestStatusSheet({
    super.key,
    required this.cubit,
    required this.onCheckout,
  });

  final TeamRequestCubit cubit;
  final VoidCallback onCheckout;

  static String label(TeamRequestStatus status) => switch (status) {
    TeamRequestStatus.draft => 'پیش‌نویس درخواست',
    TeamRequestStatus.awaiting => 'در انتظار پذیرش',
    TeamRequestStatus.accepted => 'درخواست شما پذیرفته شد.',
    TeamRequestStatus.declined => 'درخواست شما رد شد.',
    TeamRequestStatus.cancelled => 'درخواست لغو شد.',
    TeamRequestStatus.paid => 'پرداخت آزمایشی انجام شد.',
  };

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<TeamRequestCubit, TeamRequest>(
    bloc: cubit,
    builder: (context, request) => SafeArea(
      top: false,
      child: SizedBox(
        height: (MediaQuery.sizeOf(context).height * .5).clamp(280.0, 480.0),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            children: [
              const AppSheetHeader(title: 'پیش‌نمایش'),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label(request.status),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyText,
                          textDirection: typingDirectionOf(
                            label(request.status),
                          ),
                        ),
                        if (request.status == TeamRequestStatus.awaiting) ...[
                          const SizedBox(height: 20),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            children: [
                              TextButton(
                                onPressed: () =>
                                    cubit.previewResponse(accepted: true),
                                child: const Text(
                                  'پیش‌نمایش پذیرش',
                                  textDirection: TextDirection.ltr,
                                  textAlign: TextAlign.right,
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    cubit.previewResponse(accepted: false),
                                child: const Text(
                                  'پیش‌نمایش رد',
                                  textDirection: TextDirection.ltr,
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (request.status == TeamRequestStatus.accepted)
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'انصراف',
                        variant: AppButtonVariant.outlined,
                        onPressed: () {
                          cubit.cancelRequest();
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        label: 'پرداخت',
                        onPressed: () {
                          Navigator.of(context).pop();
                          onCheckout();
                        },
                      ),
                    ),
                  ],
                )
              else if (request.status == TeamRequestStatus.awaiting)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      cubit.cancelRequest();
                      Navigator.of(context).pop();
                    },
                    icon: const AppIcon(AppIcons.close, size: 20),
                    label: const Text(
                      'لغو درخواست',
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                    ),
                  ),
                )
              else
                AppButton(
                  label: request.status == TeamRequestStatus.paid
                      ? 'تأیید'
                      : 'ویرایش درخواست',
                  onPressed: () {
                    if (request.status != TeamRequestStatus.paid) cubit.edit();
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> showTeamRequestStatus(
  BuildContext context,
  TeamRequestCubit cubit, {
  required VoidCallback onCheckout,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: popupSheetTheme(context).colorScheme.surface,
  constraints: const BoxConstraints(maxWidth: 720),
  shape: AppTheme.sheetShape,
  clipBehavior: Clip.antiAlias,
  barrierColor: AppColors.black.withValues(alpha: .4),
  builder: (sheetContext) => Theme(
    data: popupSheetTheme(context),
    child: Material(
      color: popupSheetTheme(context).colorScheme.surface,
      child: TeamRequestStatusSheet(cubit: cubit, onCheckout: onCheckout),
    ),
  ),
);
