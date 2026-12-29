import 'package:flutter/material.dart';
import 'package:hywork/shared/widgets/app_button/app_button.dart';

/// The wide main button of the login pages. It is gray until it can be used
/// and gives way a little under the finger.
class AuthButton extends StatefulWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  static const height = 56.0;

  @override
  State<AuthButton> createState() => _AuthButtonState();
}

class _AuthButtonState extends State<AuthButton> {
  bool _pressed = false;

  void _press(bool pressed) {
    if (_pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final usable = widget.onPressed != null;
    final bright = usable || widget.isLoading;
    final content = WidgetStatePropertyAll(
      bright ? colors.onPrimary : theme.hintColor,
    );
    return Listener(
      onPointerDown: (_) => _press(usable),
      onPointerUp: (_) => _press(false),
      onPointerCancel: (_) => _press(false),
      child: AnimatedScale(
        scale: _pressed && usable ? .97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Theme(
          data: theme.copyWith(
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: theme.elevatedButtonTheme.style?.copyWith(
                shape: const WidgetStatePropertyAll(StadiumBorder()),
                backgroundColor: WidgetStatePropertyAll(
                  bright ? colors.primary : colors.surfaceContainer,
                ),
                foregroundColor: content,
                iconColor: content,
              ),
            ),
          ),
          child: AppButton(
            label: widget.label,
            height: AuthButton.height,
            isLoading: widget.isLoading,
            onPressed: widget.onPressed,
          ),
        ),
      ),
    );
  }
}
