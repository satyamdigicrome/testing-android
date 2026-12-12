import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_assets/app_assets.dart';
import 'package:hywork/core/localization/strings/auth_strings.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => AppIcon(
    AppAssets.hyworkLogo,
    size: size,
    color: color,
    semanticLabel: AuthStrings.logo,
  );
}
