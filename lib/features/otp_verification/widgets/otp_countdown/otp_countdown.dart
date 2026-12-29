import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/auth_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/cubits/countdown_cubit.dart';
import 'package:hywork/shared/widgets/app_button/app_button_loader.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The time until a new code can be requested, then the button that requests
/// it. This is the page's only visible timer: how long the code itself stays
/// valid is counted here as well, and [onExpired] tells when it has run out.
class OtpCountdown extends StatefulWidget {
  const OtpCountdown({super.key, this.onResend, this.onExpired});

  final Future<bool> Function()? onResend;
  final VoidCallback? onExpired;

  static const resendAfter = 60;
  static const validFor = 300;

  @override
  State<OtpCountdown> createState() => _OtpCountdownState();
}

class _OtpCountdownState extends State<OtpCountdown> {
  final _expiry = CountdownCubit(OtpCountdown.validFor, startImmediately: true);
  final _resend = CountdownCubit(
    OtpCountdown.resendAfter,
    startImmediately: true,
  );

  bool _resending = false;

  Future<void> _requestResend() async {
    if (_resending || widget.onResend == null) return;
    setState(() => _resending = true);
    var accepted = false;
    try {
      accepted = await widget.onResend!();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _resending = false);
    if (!accepted) return;
    _resend.start();
    _expiry.start();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = (seconds % 60).toString().padLeft(2, '0');

    return AppStrings.persianDigits('$minutes:$remaining');
  }

  @override
  void dispose() {
    _expiry.close();
    _resend.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<CountdownCubit, CountdownState>(
        bloc: _expiry,
        listenWhen: (previous, current) =>
            previous.seconds > 0 && current.seconds == 0,
        listener: (_, _) => widget.onExpired?.call(),
        child: BlocBuilder<CountdownCubit, CountdownState>(
          bloc: _resend,
          builder: (context, state) => ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Align(
              alignment: Alignment.centerRight,
              heightFactor: 1,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: state.seconds == 0
                    ? _button(context)
                    : _timer(context, state.seconds),
              ),
            ),
          ),
        ),
      );

  Widget _timer(BuildContext context, int seconds) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      key: const ValueKey('timer'),
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.rtl,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: seconds / OtpCountdown.resendAfter),
          duration: const Duration(seconds: 1),
          builder: (context, left, _) => CustomPaint(
            size: const Size.square(20),
            painter: _RingPainter(left, colors.onSurface),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: AuthStrings.resendIn,
              children: [
                TextSpan(
                  text: _formatTime(seconds),
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: AppTextStyles.semiBold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: AppTextStyles.label.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _button(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Wrap(
      key: const ValueKey('button'),
      textDirection: TextDirection.rtl,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          AuthStrings.noCode,
          textDirection: TextDirection.rtl,
          style: AppTextStyles.label.copyWith(
            color: Theme.of(context).hintColor,
          ),
        ),
        TextButton(
          onPressed: _resending || widget.onResend == null
              ? null
              : _requestResend,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: [
              SizedBox.square(
                dimension: 16,
                child: _resending
                    ? AppButtonLoader(color: color, size: 16)
                    : AppIcon(AppIcons.refresh, size: 16, color: color),
              ),
              const SizedBox(width: 6),
              Text(
                AuthStrings.resendCode,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.labelEmphasis.copyWith(color: color),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A ring that empties as the time runs out.
class _RingPainter extends CustomPainter {
  const _RingPainter(this.left, this.color);

  /// From 1, all of the time left, to 0.
  final double left;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 2.2;
    final ring = (Offset.zero & size).deflate(stroke / 2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(ring, line..color = color.withValues(alpha: .16));
    canvas.drawArc(
      ring,
      -math.pi / 2,
      -math.pi * 2 * left.clamp(0, 1),
      false,
      line..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.left != left || old.color != color;
}
