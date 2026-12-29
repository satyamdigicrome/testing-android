import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/persian_feature/persian_feature.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

import 'wallet_round_button.dart';

/// The frame of every wallet page: a dark panel with round bottom corners at
/// the top, in both themes, and the rest of the page below it.
class WalletPage extends StatefulWidget {
  const WalletPage({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required this.panel,
    required this.slivers,
    this.footer,
    this.onRefresh,
  });

  final String title;
  final String? subtitle;

  /// A button at the left of the title.
  final Widget? leading;
  final Widget panel;
  final List<Widget> slivers;
  final Widget? footer;
  final RefreshCallback? onRefresh;

  static const _maxWidth = 480.0;
  static const _barHeight = 64.0;

  /// The space at each side of the page's content.
  static double sidePadding(BuildContext context) =>
      math.max(16, (MediaQuery.sizeOf(context).width - _maxWidth) / 2);

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  final _scroll = ScrollController();
  final _panelKey = GlobalKey();

  /// The panel's colour at the bar's lower edge, so the two stay one surface
  /// while the panel scrolls below the bar.
  final _barColor = ValueNotifier(AppColors.walletPanelTop);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateBarColor);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _barColor.dispose();
    super.dispose();
  }

  void _updateBarColor() {
    final height = _panelKey.currentContext?.size?.height ?? 0;
    if (height == 0) return;
    _barColor.value = Color.lerp(
      AppColors.walletPanelTop,
      AppColors.walletPanelBottom,
      (_scroll.offset / height).clamp(0, 1),
    )!;
  }

  @override
  Widget build(BuildContext context) => PersianFeature(
    child: Builder(
      builder: (context) {
        final side = WalletPage.sidePadding(context);
        final leading = widget.leading;
        final footer = widget.footer;
        final scroll = CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            ValueListenableBuilder(
              valueListenable: _barColor,
              builder: (context, barColor, _) => SliverAppBar(
                pinned: true,
                automaticallyImplyLeading: false,
                toolbarHeight: WalletPage._barHeight,
                centerTitle: true,
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: barColor,
                systemOverlayStyle: Theme.of(context)
                    .appBarTheme
                    .systemOverlayStyle
                    ?.copyWith(
                      statusBarIconBrightness: Brightness.light,
                      statusBarBrightness: Brightness.dark,
                    ),
                leadingWidth: side + WalletRoundButton.size,
                leading: leading == null
                    ? null
                    : Align(alignment: Alignment.centerRight, child: leading),
                title: _Title(title: widget.title, subtitle: widget.subtitle),
                actions: [
                  WalletRoundButton(
                    icon: AppIcons.backRight,
                    label: AppStrings.back,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  SizedBox(width: side),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: Theme(
                data: AppTheme.dark,
                child: Container(
                  key: _panelKey,
                  padding: EdgeInsets.fromLTRB(side, 8, side, 24),
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.walletPanelTop,
                        AppColors.walletPanelBottom,
                      ],
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(36),
                    ),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: widget.panel,
                  ),
                ),
              ),
            ),
            for (final sliver in widget.slivers)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: side),
                sliver: sliver,
              ),
            SliverToBoxAdapter(
              child: SizedBox(
                height:
                    24 +
                    (footer == null ? MediaQuery.paddingOf(context).bottom : 0),
              ),
            ),
          ],
        );
        final refresh = widget.onRefresh;
        return Scaffold(
          body: refresh == null
              ? scroll
              : RefreshIndicator(
                  onRefresh: refresh,
                  edgeOffset:
                      MediaQuery.paddingOf(context).top + WalletPage._barHeight,
                  child: scroll,
                ),
          bottomNavigationBar: footer,
        );
      },
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.dialogTitle.copyWith(color: AppColors.white),
          ),
          if (subtitle != null && subtitle.isNotEmpty)
            Text(
              subtitle,
              textDirection: typingDirectionOf(subtitle),
              style: AppTextStyles.chatNote.copyWith(
                color: AppColors.walletPanelMuted,
              ),
            ),
        ],
      ),
    );
  }
}
