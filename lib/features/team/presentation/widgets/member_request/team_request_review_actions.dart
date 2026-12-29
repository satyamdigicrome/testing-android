import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/strings/team_strings.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/features/team/domain/team_request.dart';
import 'package:hywork/features/team/presentation/widgets/member_request/team_request_status_sheet.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class TeamRequestReviewActions extends StatelessWidget {
  const TeamRequestReviewActions({
    super.key,
    required this.request,
    required this.onStatus,
    required this.onCheckout,
    required this.onEdit,
  });

  final TeamRequest request;
  final VoidCallback onStatus, onCheckout, onEdit;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextButton.icon(
        onPressed: onStatus,
        icon: const AppIcon(AppIcons.chevronUp, size: 20),
        label: Text(
          TeamRequestStatusSheet.label(request.status),
          textAlign: TextAlign.right,
          textDirection: typingDirectionOf(
            TeamRequestStatusSheet.label(request.status),
          ),
        ),
      ),
      if (request.status == TeamRequestStatus.accepted)
        AppButton(label: TeamStrings.checkout, onPressed: onCheckout)
      else if (request.status == TeamRequestStatus.declined ||
          request.status == TeamRequestStatus.cancelled)
        AppButton(label: 'ویرایش درخواست', onPressed: onEdit),
    ],
  );
}
