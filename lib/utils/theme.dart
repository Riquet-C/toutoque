import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../constants/colors.dart';

/// Font
const kDefaultFont = 'Wix Madefor Display';

/// Theme
///
/// Both schemes are the same theme read through a different [AppPalette]: a
/// role that gets a colour here gets one in the other scheme too, so nothing
/// can be styled for the light scheme alone.
class MyTheme {
  static final ThemeData light = _buildMyTheme(
    AppPalette.light,
    Brightness.light,
  );

  static final ThemeData dark = _buildMyTheme(AppPalette.dark, Brightness.dark);

  static ThemeData _buildMyTheme(AppPalette palette, Brightness brightness) {
    final ThemeData base = ThemeData(brightness: brightness);

    return base.copyWith(
      extensions: [palette],
      colorScheme: _buildColorScheme(palette, brightness),

      // appbar
      appBarTheme: AppBarTheme(
        backgroundColor: palette.ground,
        foregroundColor: palette.onGround,
        iconTheme: IconThemeData(color: palette.accent),
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),

      // scaffold
      scaffoldBackgroundColor: palette.ground,

      // card
      cardColor: palette.raised,

      // separators
      dividerColor: palette.hairline,

      // icon
      iconTheme: IconThemeData(color: palette.accent),

      // pointer states
      hoverColor: palette.hoverOverlay,
      focusColor: palette.focusOverlay,
      highlightColor: palette.pressOverlay,
      splashColor: palette.pressOverlay,

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.raised,
        contentTextStyle: TextStyle(
          color: palette.onGround,
          fontSize: Sizes.p14,
          fontWeight: FontWeight.w400,
          height: 1,
        ),
      ),

      textTheme: _buildTextTheme(base.textTheme, palette),

      inputDecorationTheme: _buildInputDecorationTheme(palette),
    );
  }

  static ColorScheme _buildColorScheme(
    AppPalette palette,
    Brightness brightness,
  ) {
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
    );

    return base.copyWith(
      primary: palette.accent,
      onPrimary: palette.onAccent,
      secondary: palette.onGroundSecondary,
      onSecondary: palette.ground,
      surface: palette.ground,
      onSurface: palette.onGround,
      surfaceContainerHighest: palette.raised,
      outline: palette.hairline,
      outlineVariant: palette.hairline,
      error: errorRed,
      onError: onErrorRed,
    );
  }

  static TextTheme _buildTextTheme(TextTheme base, AppPalette palette) {
    return base
        .copyWith(
          //Headline
          /// Title Bold Dialog
          headlineLarge: base.headlineLarge!.copyWith(
            color: palette.onGround,
            fontSize: Sizes.p17,
            fontWeight: FontWeight.w700,
            height: 1.6,
          ),

          /// Title page, Title Dialog not Bold, Body large button
          headlineMedium: base.headlineMedium!.copyWith(
            color: palette.onGround,
            fontSize: Sizes.p17,
            fontWeight: FontWeight.w600,
            height: 1.6,
          ),

          /// Title signin
          headlineSmall: base.headlineSmall!.copyWith(
            color: palette.onGround,
            fontSize: Sizes.p15,
            fontWeight: FontWeight.w700,
            height: 1.6,
          ),

          //title
          titleLarge: base.titleLarge!.copyWith(
            color: palette.onGround,
            fontSize: Sizes.p17,
            fontWeight: FontWeight.w400,
            height: 1.6,
          ),

          /// Subtitles, Title Cards, Top AppBar
          titleMedium: base.titleMedium!.copyWith(
            color: palette.onGround,
            fontSize: Sizes.p15,
            fontWeight: FontWeight.w600,
            height: 1.6,
          ),

          /// Button
          titleSmall: base.titleSmall!.copyWith(
            color: palette.onGround,
            fontSize: Sizes.p14,
            fontWeight: FontWeight.w600,
            height: 1.6,
          ),

          // Body
          bodyLarge: base.bodyLarge!.copyWith(
            color: palette.onGround,
            fontSize: Sizes.p15,
            fontWeight: FontWeight.w500,
            height: 1.6,
          ),

          /// Other Body
          bodyMedium: base.bodyMedium!.copyWith(
            color: palette.onGround,
            fontSize: Sizes.p15,
            fontWeight: FontWeight.w400,
            height: 1.6,
          ),

          /// Prose under a name: a summary, a notice
          bodySmall: base.bodySmall!.copyWith(
            color: palette.onGroundSecondary,
            fontSize: Sizes.p13,
            fontWeight: FontWeight.w500,
            height: 1.6,
          ),

          // Label
          /// RechercheBar, PlaceHolder, body cards...
          labelLarge: base.labelLarge!.copyWith(
            color: palette.onGround,
            fontSize: Sizes.p14,
            fontWeight: FontWeight.w400,
            height: 1.6,
          ),

          /// Label Selected
          labelMedium: base.labelMedium!.copyWith(
            color: palette.onGround,
            fontSize: Sizes.p13,
            fontWeight: FontWeight.w800,
            height: 1.6,
          ),

          /// Label Not Selected
          labelSmall: base.labelSmall!.copyWith(
            color: palette.onGroundTertiary,
            fontSize: Sizes.p13,
            fontWeight: FontWeight.w400,
            height: 1.6,
          ),
        )
        .apply(fontFamily: kDefaultFont);
  }

  static InputDecorationTheme _buildInputDecorationTheme(AppPalette palette) {
    return InputDecorationTheme(
      labelStyle: TextStyle(
        color: palette.onGroundSecondary,
        fontSize: Sizes.p13,
        fontWeight: FontWeight.w400,
        height: 1,
      ),
      hintStyle: TextStyle(
        color: palette.onGroundTertiary,
        fontSize: Sizes.p13,
        fontWeight: FontWeight.w400,
        height: 1,
      ),
      errorStyle: const TextStyle(
        color: errorRed,
        fontSize: Sizes.p13,
        fontWeight: FontWeight.w400,
        height: 1,
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: palette.onGroundTertiary),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: palette.accent),
      ),
    );
  }
}
