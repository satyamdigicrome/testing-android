import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors/app_colors.dart';
import '../app_text_styles/app_text_styles.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  /// The theme inside bottom sheets and dialogs: the same brightness as the
  /// app, on the sheet colour.
  static ThemeData sheet(Brightness brightness) =>
      _build(brightness, sheet: true);

  static Color sheetColor(Brightness brightness) =>
      brightness == Brightness.dark
      ? AppColors.darkSheet
      : AppColors.lightSheet;

  static Color sheetHandleColor(Brightness brightness) =>
      brightness == Brightness.dark
      ? AppColors.darkSheetHandle
      : AppColors.lightSheetHandle;

  /// Bottom sheets have large round top corners, as on Instagram.
  static const sheetRadius = 36.0;
  static const sheetBorderRadius = BorderRadius.vertical(
    top: Radius.circular(sheetRadius),
  );
  static const sheetShape = RoundedRectangleBorder(
    borderRadius: sheetBorderRadius,
  );

  /// The corners of every field in the app, and of the boxes that act as one,
  /// such as a row that opens a picker.
  static const fieldRadius = 20.0;
  static const fieldBorderRadius = BorderRadius.all(
    Radius.circular(fieldRadius),
  );
  static const _fieldBorderWidth = .8;

  static OutlineInputBorder fieldBorder(
    Color color, {
    double width = _fieldBorderWidth,
  }) => OutlineInputBorder(
    borderRadius: fieldBorderRadius,
    borderSide: BorderSide(color: color, width: width),
  );

  /// A filled field without an edge, such as the searches of the chats.
  static const filledFieldBorder = OutlineInputBorder(
    borderRadius: fieldBorderRadius,
    borderSide: BorderSide.none,
  );

  /// The same edge around a field that is not a text field.
  static BoxDecoration fieldBox(ColorScheme colors, {bool hasError = false}) =>
      BoxDecoration(
        borderRadius: fieldBorderRadius,
        border: Border.all(
          color: hasError ? colors.error : colors.outline,
          width: _fieldBorderWidth,
        ),
      );

  static ThemeData _build(Brightness brightness, {bool sheet = false}) {
    final isDark = brightness == Brightness.dark;
    final foreground = isDark ? AppColors.white : AppColors.black;
    final sheetColor = AppTheme.sheetColor(brightness);
    final background = sheet
        ? sheetColor
        : isDark
        ? AppColors.black
        : AppColors.white;
    final container = isDark
        ? (sheet
              ? AppColors.darkSheetContainer
              : AppColors.darkSurfaceContainer)
        : AppColors.lightSurfaceContainer;
    final border = isDark ? AppColors.darkOutline : AppColors.lightOutline;
    final line = isDark ? AppColors.darkLine : AppColors.lightLine;
    final placeholder = isDark
        ? AppColors.placeholderOnDark
        : AppColors.placeholderOnLight;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: foreground,
          brightness: brightness,
        ).copyWith(
          primary: foreground,
          onPrimary: background,
          primaryContainer: container,
          onPrimaryContainer: foreground,
          secondary: foreground,
          onSecondary: background,
          secondaryContainer: container,
          onSecondaryContainer: foreground,
          tertiary: foreground,
          onTertiary: background,
          tertiaryContainer: container,
          onTertiaryContainer: foreground,
          surface: background,
          onSurface: foreground,
          onSurfaceVariant: foreground,
          surfaceContainerLowest: background,
          surfaceContainerLow: container,
          surfaceContainer: container,
          surfaceContainerHigh: container,
          surfaceContainerHighest: container,
          surfaceDim: container,
          surfaceBright: background,
          surfaceTint: AppColors.transparent,
          outline: border,
          outlineVariant: border,
        );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: scheme,
    );
    final primaryButtonStyle = ButtonStyle(
      foregroundColor: WidgetStatePropertyAll(scheme.onPrimary),
      iconColor: WidgetStatePropertyAll(scheme.onPrimary),
      backgroundColor: WidgetStatePropertyAll(scheme.primary),
      surfaceTintColor: const WidgetStatePropertyAll(AppColors.transparent),
      elevation: const WidgetStatePropertyAll(0),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );
    final outlinedButtonStyle = ButtonStyle(
      foregroundColor: WidgetStatePropertyAll(foreground),
      iconColor: WidgetStatePropertyAll(foreground),
      backgroundColor: WidgetStatePropertyAll(background),
      surfaceTintColor: const WidgetStatePropertyAll(AppColors.transparent),
      side: WidgetStatePropertyAll(BorderSide(color: border)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: background,
      dividerColor: line,
      // As thin as the screen can draw: one pixel.
      dividerTheme: DividerThemeData(color: line, thickness: 0),
      tabBarTheme: TabBarThemeData(dividerColor: line, dividerHeight: .5),
      disabledColor: foreground,
      hintColor: placeholder,
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: sheetColor,
        modalBackgroundColor: sheetColor,
        surfaceTintColor: AppColors.transparent,
        shape: sheetShape,
        clipBehavior: Clip.antiAlias,
        dragHandleColor: sheetHandleColor(brightness),
        dragHandleSize: const Size(32, 3),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: sheetColor,
        surfaceTintColor: AppColors.transparent,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        border: fieldBorder(border),
        enabledBorder: fieldBorder(border),
        focusedBorder: fieldBorder(foreground, width: 1),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        labelStyle: AppTextStyles.inherit.copyWith(color: foreground),
        hintStyle: AppTextStyles.inherit.copyWith(color: placeholder),
        prefixIconColor: foreground,
        suffixIconColor: foreground,
      ),
      textTheme: base.textTheme
          .merge(AppTextStyles.materialTextTheme)
          .apply(bodyColor: foreground, displayColor: foreground),
      iconTheme: IconThemeData(color: foreground),
      primaryIconTheme: IconThemeData(color: foreground),
      appBarTheme: AppBarThemeData(
        centerTitle: false,
        backgroundColor: background,
        foregroundColor: foreground,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: AppColors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: brightness,
          systemNavigationBarColor: background,
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButtonStyle),
      filledButtonTheme: FilledButtonThemeData(style: primaryButtonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: outlinedButtonStyle),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(foreground),
          iconColor: WidgetStatePropertyAll(foreground),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(foreground),
          iconColor: WidgetStatePropertyAll(foreground),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: sheetColor,
        surfaceTintColor: AppColors.transparent,
        textStyle: AppTextStyles.inherit.copyWith(
          color: foreground,
          fontFamily: AppTextStyles.fontFamily,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: container,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: AppTextStyles.inherit.copyWith(
          color: foreground,
          fontFamily: AppTextStyles.fontFamily,
        ),
      ),
    );
  }
}
