import 'package:flutter/material.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_loader/app_loader.dart';

/// One button of a [RoundOptionBar].
class RoundOption {
  const RoundOption({
    this.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.iconColor,
    this.selected = false,
    this.loading = false,
  });

  final Key? key;
  final String label, icon;

  /// Null while the option cannot be used.
  final VoidCallback? onPressed;
  final Color? iconColor;

  /// The option to use next stands out, like the open tab on Instagram.
  final bool selected;
  final bool loading;
}

/// A page's options in one round bar, like the navigation bar on Instagram.
/// The first option is on the right.
class RoundOptionBar extends StatelessWidget {
  const RoundOptionBar({super.key, required this.options});

  final List<RoundOption> options;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.surfaceContainerHighest,
        shape: StadiumBorder(
          side: BorderSide(color: colors.onSurface.withValues(alpha: .1)),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          textDirection: TextDirection.rtl,
          spacing: 4,
          children: [
            for (final option in options)
              Expanded(key: option.key, child: _Option(option)),
          ],
        ),
      ),
    );
  }
}

/// Holds a [RoundOptionBar] above the page, which goes on behind it and fades
/// out. For a scaffold with `extendBody`.
class FloatingOptionBar extends StatelessWidget {
  const FloatingOptionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = Theme.of(context).scaffoldBackgroundColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [page.withValues(alpha: 0), page],
          stops: const [0, .7],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option(this.option);

  final RoundOption option;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = option.selected ? colors.onPrimary : colors.onSurface;
    return Semantics(
      button: true,
      enabled: option.onPressed != null,
      child: Opacity(
        opacity: option.onPressed == null && !option.loading ? .4 : 1,
        child: Material(
          color: option.selected ? colors.primary : AppColors.transparent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: option.onPressed,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 3,
                children: [
                  SizedBox.square(
                    dimension: 22,
                    child: Center(
                      child: option.loading
                          ? AppLoader(size: 18, strokeWidth: 2, color: color)
                          : AppIcon(
                              option.icon,
                              size: 20,
                              color: option.iconColor ?? color,
                            ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      option.label,
                      maxLines: 1,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.badgeLabel.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
