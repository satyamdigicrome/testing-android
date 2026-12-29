import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/work_timer_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_loader/app_loader.dart';

import '../cubit/work_timer_state.dart';
import '../utils/work_money.dart';
import 'work_timer_dial.dart';
import 'work_timer_digits.dart';
import 'work_timer_dot.dart';

/// The timer as one round button. A tap starts it, and goes on after a pause;
/// everything else is in the bar at the bottom of the screen.
class WorkTimerCircle extends StatefulWidget {
  const WorkTimerCircle({
    super.key,
    required this.state,
    required this.worked,
    required this.size,
    this.onTap,
  });

  final WorkTimerState state;
  final Duration worked;
  final double size;

  /// Null when a tap has nothing to do.
  final VoidCallback? onTap;

  /// Room around the face for the waves of a running timer.
  static const halo = 14.0;

  @override
  State<WorkTimerCircle> createState() => _WorkTimerCircleState();
}

class _WorkTimerCircleState extends State<WorkTimerCircle>
    with SingleTickerProviderStateMixin {
  late final _waves = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  bool _pressed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate();
  }

  @override
  void didUpdateWidget(WorkTimerCircle old) {
    super.didUpdateWidget(old);
    _animate();
  }

  void _animate() {
    if (widget.state.counting && !MediaQuery.disableAnimationsOf(context)) {
      if (!_waves.isAnimating) _waves.repeat();
    } else {
      _waves.reset();
    }
  }

  void _tap() {
    HapticFeedback.mediumImpact();
    widget.onTap!();
  }

  @override
  void dispose() {
    _waves.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state, size = widget.size;
    final billing = state.billing!;
    final fixed = billing.rate == null;
    return Semantics(
      button: widget.onTap != null,
      label: widget.onTap == null
          ? null
          : state.timer == null
          ? WorkTimerStrings.start
          : WorkTimerStrings.resume,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _WavesPainter(
            _waves,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          child: Padding(
            padding: const EdgeInsets.all(WorkTimerCircle.halo),
            child: AnimatedScale(
              scale: _pressed ? .96 : 1,
              duration: const Duration(milliseconds: 120),
              child: ClipOval(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: const ValueKey('work-timer-circle'),
                    onTap: widget.onTap == null ? null : _tap,
                    onHighlightChanged: (down) =>
                        setState(() => _pressed = down),
                    splashFactory: NoSplash.splashFactory,
                    overlayColor: const WidgetStatePropertyAll(
                      AppColors.transparent,
                    ),
                    child: WorkTimerDial(
                      size: size,
                      laps: fixed
                          ? widget.worked.inSeconds / 60
                          : widget.worked.inSeconds / billing.ordered.inSeconds,
                      repeats: fixed,
                      active: state.counting,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        // Larger text would run over the marks.
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.15,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: state.timer == null && state.canControl
                                ? _Start(state: state)
                                : _Time(
                                    state: state,
                                    worked: widget.worked,
                                    fontSize: size * .165,
                                    canResume: widget.onTap != null,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What the provider taps before the work has started.
class _Start extends StatelessWidget {
  const _Start({required this.state});

  final WorkTimerState state;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox.square(
        dimension: 60,
        child: Center(
          child: state.loading
              ? const AppLoader(
                  size: 32,
                  strokeWidth: 3,
                  color: AppColors.white,
                )
              : const AppIcon(AppIcons.play, size: 56, color: AppColors.white),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        WorkTimerStrings.start,
        textDirection: TextDirection.rtl,
        style: AppTextStyles.sectionTitle.copyWith(color: AppColors.white),
      ),
      if (_rate(state) case final rate?) ...[const SizedBox(height: 6), rate],
    ],
  );
}

class _Time extends StatelessWidget {
  const _Time({
    required this.state,
    required this.worked,
    required this.fontSize,
    required this.canResume,
  });

  final WorkTimerState state;
  final Duration worked;
  final double fontSize;
  final bool canResume;

  @override
  Widget build(BuildContext context) {
    final timer = state.timer;
    final (label, color) = timer == null
        ? (WorkTimerStrings.notStarted, AppColors.walletPanelMuted)
        : timer.finished
        ? (WorkTimerStrings.finished, AppColors.walletPanelMuted)
        : state.stoppedAt != null
        ? (WorkTimerStrings.stopped, AppColors.walletPanelMuted)
        : timer.running
        ? (WorkTimerStrings.running, AppColors.walletCredit)
        : (WorkTimerStrings.paused, AppColors.walletPending);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.rtl,
          spacing: 7,
          children: [
            WorkTimerDot(color: color, pulsing: state.counting),
            Text(
              label,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.badgeLabel.copyWith(color: AppColors.white),
            ),
          ],
        ),
        const SizedBox(height: 6),
        WorkTimerDigits(
          worked,
          style: AppTextStyles.workTimer.copyWith(
            fontSize: fontSize,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 6),
        if (canResume)
          Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            spacing: 6,
            children: [
              const AppIcon(AppIcons.play, size: 14, color: AppColors.white),
              Text(
                WorkTimerStrings.tapToResume,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.badgeLabel.copyWith(
                  color: AppColors.white,
                ),
              ),
            ],
          )
        else
          ?_rate(state),
      ],
    );
  }
}

Widget? _rate(WorkTimerState state) {
  final rate = state.billing!.rate;
  if (rate == null) return null;
  return Text(
    '${workMoney(rate.rial)} ${AppStrings.toman} / ${WorkTimerStrings.unit(rate.unit)}',
    textDirection: TextDirection.rtl,
    style: AppTextStyles.badgeLabel.copyWith(color: AppColors.walletPanelMuted),
  );
}

/// Two rings that leave the face one after the other while the timer runs.
class _WavesPainter extends CustomPainter {
  _WavesPainter(this.waves, {required this.color}) : super(repaint: waves);

  final AnimationController waves;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (!waves.isAnimating) return;
    final center = size.center(Offset.zero);
    final face = size.shortestSide / 2 - WorkTimerCircle.halo;
    for (final start in const [0.0, .5]) {
      final way = (waves.value + start) % 1;
      canvas.drawCircle(
        center,
        face + WorkTimerCircle.halo * way,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = color.withValues(alpha: .35 * (1 - way)),
      );
    }
  }

  @override
  bool shouldRepaint(_WavesPainter old) =>
      old.waves != waves || old.color != color;
}
