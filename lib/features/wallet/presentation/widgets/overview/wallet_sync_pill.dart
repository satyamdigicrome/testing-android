import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/wallet_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/utils/chat_time_labels.dart';
import 'package:hywork/shared/widgets/app_loader/app_loader.dart';

/// Says how fresh the balance is, and loads it again when tapped.
class WalletSyncPill extends StatelessWidget {
  const WalletSyncPill({
    super.key,
    required this.loading,
    required this.failed,
    required this.updatedAt,
    required this.onTap,
  });

  final bool loading, failed;
  final DateTime? updatedAt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final updatedAt = this.updatedAt;
    return Material(
      color: AppColors.walletPanelTile,
      shape: const StadiumBorder(
        side: BorderSide(color: AppColors.walletPanelEdge),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: loading ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: [
              SizedBox.square(
                dimension: 10,
                child: loading
                    ? const AppLoader(
                        size: 10,
                        strokeWidth: 1.5,
                        color: AppColors.white,
                      )
                    : Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: failed
                                ? AppColors.walletPending
                                : AppColors.walletCredit,
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox.square(dimension: 7),
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  loading || (updatedAt == null && !failed)
                      ? WalletStrings.updating
                      : failed
                      ? WalletStrings.updateFailed
                      : WalletStrings.updated(chatClock(updatedAt!)),
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.chatNote.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
