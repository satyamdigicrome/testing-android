import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/shared/widgets/app_button/app_button_loader.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

/// The outlined bar at the bottom of the dispute screens: the paperclip and
/// the round send button, and whatever the screen puts beside them.
class DisputeActionBar extends StatelessWidget {
  const DisputeActionBar({
    super.key,
    required this.sendLabel,
    required this.onSend,
    this.sending = false,
    this.attachButton,
    this.child,
  });

  static const buttonSize = 46.0;
  static const _inset = 6.0;

  final String sendLabel;
  final VoidCallback? onSend;
  final bool sending;
  final Widget? attachButton;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(buttonSize / 2 + _inset),
        border: Border.all(color: colors.outlineVariant, width: .8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_inset),
        child: Row(
          textDirection: TextDirection.ltr,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: buttonSize),
                child: child,
              ),
            ),
            ?attachButton,
            const SizedBox(width: 4),
            _SendButton(label: sendLabel, onPressed: onSend, sending: sending),
          ],
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.label,
    required this.onPressed,
    required this.sending,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: DisputeActionBar.buttonSize,
      child: Material(
        color: colors.primary,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: label,
          onPressed: sending ? null : onPressed,
          padding: EdgeInsets.zero,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: sending
                ? AppButtonLoader(color: colors.onPrimary)
                : AppIcon(AppIcons.send, size: 21, color: colors.onPrimary),
          ),
        ),
      ),
    );
  }
}
