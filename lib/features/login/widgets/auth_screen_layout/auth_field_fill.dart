import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';

/// Lights up a field of the login pages while it is being written in.
abstract final class AuthFieldFill {
  static final color = WidgetStateColor.resolveWith(
    (states) => states.contains(WidgetState.focused)
        ? AppColors.walletPanelTile
        : AppColors.transparent,
  );
}
