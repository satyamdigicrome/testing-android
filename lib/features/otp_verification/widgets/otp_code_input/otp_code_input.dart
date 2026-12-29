import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:pinput/pinput.dart';

enum OtpCodeStatus {
  /// Waiting for the code.
  entry,

  /// The code is being checked, or no code can be entered now.
  locked,

  /// The code was wrong: the boxes turn red and shake.
  refused,

  /// The code was right: the boxes turn green.
  accepted,
}

/// The six boxes of a code, filled from left to right as the code is read.
class OtpCodeInput extends StatefulWidget {
  const OtpCodeInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.status,
    required this.onChanged,
    required this.onCompleted,
  });

  static const length = 6;

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Read by screen readers.
  final String label;
  final OtpCodeStatus status;
  final ValueChanged<String> onChanged;
  final VoidCallback onCompleted;

  @override
  State<OtpCodeInput> createState() => _OtpCodeInputState();
}

class _OtpCodeInputState extends State<OtpCodeInput>
    with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  static const _gap = 8.0;

  @override
  void didUpdateWidget(OtpCodeInput old) {
    super.didUpdateWidget(old);
    if (widget.status == OtpCodeStatus.refused &&
        old.status != OtpCodeStatus.refused) {
      HapticFeedback.mediumImpact();
      if (!MediaQuery.disableAnimationsOf(context)) _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final colors = Theme.of(context).colorScheme;
      const gaps = _gap * (OtpCodeInput.length - 1);
      final width = math.min(
        64.0,
        math.max(24.0, (constraints.maxWidth - gaps) / OtpCodeInput.length),
      );

      PinTheme box({Color? edge, Color? fill, Color? glow}) => PinTheme(
        width: width,
        height: math.max(60, MediaQuery.textScalerOf(context).scale(26) + 24),
        textStyle: AppTextStyles.otpCode.copyWith(
          color: colors.onSurface,
          fontWeight: AppTextStyles.semiBold,
        ),
        decoration: AppTheme.fieldBox(colors).copyWith(
          color: fill ?? AppColors.transparent,
          border: edge == null ? null : Border.all(color: edge, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: glow ?? AppColors.transparent,
              blurRadius: 18,
              // Only around the box: the inside keeps its own colour.
              blurStyle: BlurStyle.outer,
            ),
          ],
        ),
      );

      final accepted = widget.status == OtpCodeStatus.accepted;
      final filled = accepted
          ? box(
              edge: AppColors.authAccepted,
              fill: AppColors.authAccepted.withValues(alpha: .14),
              glow: AppColors.authAccepted.withValues(alpha: .3),
            )
          : box(edge: colors.onSurface, fill: AppColors.walletPanelTile);
      final refused = box(
        edge: AppColors.destructive,
        fill: AppColors.destructive.withValues(alpha: .14),
        glow: AppColors.destructive.withValues(alpha: .3),
      );

      return Semantics(
        label: widget.label,
        child: AnimatedBuilder(
          animation: _shake,
          builder: (context, child) => Transform.translate(
            offset: Offset(
              math.sin(_shake.value * math.pi * 6) * 9 * (1 - _shake.value),
              0,
            ),
            child: child,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Pinput(
              length: OtpCodeInput.length,
              controller: widget.controller,
              focusNode: widget.focusNode,
              autofocus: true,
              readOnly: widget.status != OtpCodeStatus.entry,
              forceErrorState: widget.status == OtpCodeStatus.refused,
              hapticFeedbackType: HapticFeedbackType.selectionClick,
              animationDuration: const Duration(milliseconds: 200),
              animationCurve: Curves.easeOutBack,
              defaultPinTheme: box(),
              focusedPinTheme: box(
                edge: colors.onSurface,
                glow: colors.onSurface.withValues(alpha: .22),
              ),
              submittedPinTheme: filled,
              errorPinTheme: refused,
              separatorBuilder: (_) => const SizedBox(width: _gap),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩]')),
              ],
              onChanged: widget.onChanged,
              onCompleted: (_) => widget.onCompleted(),
            ),
          ),
        ),
      );
    },
  );
}
