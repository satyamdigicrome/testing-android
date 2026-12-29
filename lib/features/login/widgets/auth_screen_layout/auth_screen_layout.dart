import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hywork/core/animations/screen_entrance/screen_entrance.dart';
import 'package:hywork/core/animations/staggered_animation/staggered_animation.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/persian_feature/persian_feature.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

import 'auth_artwork.dart';
import 'auth_panel.dart';

/// The frame of the login pages, dark in both themes: an illustration with
/// moving lights, and a panel with the page's [children] below it.
///
/// The panel takes the height it needs and the illustration the rest, so an
/// open keyboard makes the illustration smaller and keeps the fields in view.
class AuthScreenLayout extends StatelessWidget {
  const AuthScreenLayout({
    super.key,
    required this.illustration,
    required this.glow,
    this.illustrationScale = 1,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String illustration, title, subtitle;
  final (Color, Color) glow;
  final double illustrationScale;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.sheet(Brightness.dark);
    return Theme(
      data: theme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: theme.appBarTheme.systemOverlayStyle!,
        child: PersianFeature(
          child: ScreenEntrance(
            child: Scaffold(
              backgroundColor: AppColors.black,
              body: LayoutBuilder(builder: _body),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, BoxConstraints constraints) {
    final beside =
        constraints.maxWidth >= 700 &&
        constraints.maxWidth > constraints.maxHeight;
    final canLeave = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final top = MediaQuery.paddingOf(context).top;
    final panel = AuthPanel(
      title: title,
      subtitle: subtitle,
      beside: beside,
      children: children,
    );
    final artwork = Stack(
      children: [
        Positioned.fill(
          child: StaggeredEntrance(
            distance: 0,
            child: AuthArtwork(
              illustration: illustration,
              glow: glow.$1,
              secondGlow: glow.$2,
              scale: illustrationScale,
              padding: EdgeInsets.fromLTRB(
                24,
                top + 12,
                24,
                beside ? 24 : AppTheme.sheetRadius + 12,
              ),
            ),
          ),
        ),
        if (canLeave)
          Positioned(top: top + 8, right: 16, child: const _BackButton()),
      ],
    );
    if (beside) {
      return Row(
        textDirection: TextDirection.ltr,
        children: [
          Expanded(child: artwork),
          SizedBox(
            width: math.min(500, constraints.maxWidth * .55),
            child: panel,
          ),
        ],
      );
    }
    return CustomMultiChildLayout(
      delegate: _PanelBelow(minArtwork: top + (canLeave ? 60 : 16)),
      children: [
        LayoutId(id: _Part.artwork, child: artwork),
        LayoutId(id: _Part.panel, child: panel),
      ],
    );
  }
}

enum _Part { artwork, panel }

class _PanelBelow extends MultiChildLayoutDelegate {
  _PanelBelow({required this.minArtwork});

  final double minArtwork;

  @override
  void performLayout(Size size) {
    final artwork = math.min(minArtwork, size.height * .4);
    final panel = layoutChild(
      _Part.panel,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: size.height - artwork,
      ),
    );
    final edge = size.height - panel.height;
    // The lights go on behind the panel's round corners.
    layoutChild(
      _Part.artwork,
      BoxConstraints.tight(
        Size(size.width, math.min(size.height, edge + AppTheme.sheetRadius)),
      ),
    );
    positionChild(_Part.artwork, Offset.zero);
    positionChild(_Part.panel, Offset(0, edge));
  }

  @override
  bool shouldRelayout(_PanelBelow old) => old.minArtwork != minArtwork;
}

/// A round glass button, as on the wallet's dark panel.
class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppStrings.back,
    onPressed: () => Navigator.of(context).maybePop(),
    style: IconButton.styleFrom(
      fixedSize: const Size.square(44),
      padding: EdgeInsets.zero,
      backgroundColor: AppColors.walletPanelTile,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.walletPanelEdge),
      ),
    ),
    icon: const AppIcon(AppIcons.backRight, size: 20),
  );
}
