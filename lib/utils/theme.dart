import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../constants/colors.dart';

/// Titles and gram figures
const kDisplayFont = 'Fredoka';

/// Everything else
const kTextFont = 'Hanken Grotesk';

const _countFigureSize = 72.0;
const _totalFigureSize = 44.0;
const _ingredientFigureSize = 26.0;
const _screenTitleSize = 28.0;
const _dialogTitleSize = 22.0;
const _sectionTitleSize = 19.0;
const _textLineHeight = 1.5;
const _labelLineHeight = 1.2;
const _buttonHeight = 54.0;
const _focusedFieldBorderWidth = 2.0;
const _toastElevation = 6.0;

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
    final ThemeData base = ThemeData(
      brightness: brightness,
      fontFamily: kTextFont,
    );
    final textTheme = _buildTextTheme(base.textTheme, palette);

    return base.copyWith(
      extensions: [palette],
      colorScheme: _buildColorScheme(palette, brightness),

      // appbar
      appBarTheme: AppBarTheme(
        backgroundColor: palette.ground,
        foregroundColor: palette.onGround,
        iconTheme: IconThemeData(color: palette.onGround),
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
      iconTheme: IconThemeData(color: palette.onGround),

      // pointer states
      hoverColor: palette.hoverOverlay,
      focusColor: palette.focusOverlay,
      highlightColor: palette.pressOverlay,
      splashColor: palette.pressOverlay,

      snackBarTheme: _buildSnackBarTheme(palette),

      textTheme: textTheme,

      filledButtonTheme: _buildFilledButtonTheme(palette, textTheme),
      textButtonTheme: _buildTextButtonTheme(palette, textTheme),

      inputDecorationTheme: _buildInputDecorationTheme(palette),

      navigationBarTheme: _buildNavigationBarTheme(palette, textTheme),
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
    TextStyle display(TextStyle? style, double size, double height) =>
        style!.copyWith(
          color: palette.onGround,
          fontFamily: kDisplayFont,
          fontSize: size,
          fontWeight: FontWeight.w600,
          height: height,
        );

    TextStyle text(
      TextStyle? style,
      double size,
      FontWeight weight, {
      Color? color,
      double height = _textLineHeight,
    }) => style!.copyWith(
      color: color ?? palette.onGround,
      fontFamily: kTextFont,
      fontSize: size,
      fontWeight: weight,
      height: height,
    );

    return base.copyWith(
      /// A count that sums up a screen, like the days a batch covers
      displayLarge: display(base.displayLarge, _countFigureSize, 1),

      /// What goes in the bowl, in grams
      displayMedium: display(base.displayMedium, _totalFigureSize, 1),

      /// The grams of one ingredient
      displaySmall: display(base.displaySmall, _ingredientFigureSize, 1.2),

      /// Screen title
      headlineLarge: display(base.headlineLarge, _screenTitleSize, 1.15),

      /// Dialog title
      headlineMedium: display(base.headlineMedium, _dialogTitleSize, 1.2),

      /// Section title
      headlineSmall: display(base.headlineSmall, _sectionTitleSize, 1.3),

      /// App bar title
      titleLarge: text(base.titleLarge, Sizes.p17, FontWeight.w600),

      titleMedium: text(base.titleMedium, Sizes.p16, FontWeight.w600),

      titleSmall: text(base.titleSmall, Sizes.p15, FontWeight.w600),

      /// An ingredient name, and what a field holds
      bodyLarge: text(base.bodyLarge, Sizes.p16, FontWeight.w500),

      bodyMedium: text(base.bodyMedium, Sizes.p15, FontWeight.w400),

      /// Prose under a name: a summary, a notice
      bodySmall: text(
        base.bodySmall,
        Sizes.p13,
        FontWeight.w400,
        color: palette.onGroundSecondary,
      ),

      /// Buttons
      labelLarge: text(
        base.labelLarge,
        Sizes.p17,
        FontWeight.w600,
        height: _labelLineHeight,
      ),

      /// Segmented choices and tabs
      labelMedium: text(
        base.labelMedium,
        Sizes.p15,
        FontWeight.w500,
        height: _labelLineHeight,
      ),

      /// Field labels and placeholders
      labelSmall: text(
        base.labelSmall,
        Sizes.p13,
        FontWeight.w500,
        color: palette.onGroundTertiary,
        height: _labelLineHeight,
      ),
    );
  }

  static FilledButtonThemeData _buildFilledButtonTheme(
    AppPalette palette,
    TextTheme textTheme,
  ) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        minimumSize: const Size(kMinInteractiveDimension, _buttonHeight),
        shape: const StadiumBorder(),
        textStyle: textTheme.labelLarge,
      ),
    );
  }

  static TextButtonThemeData _buildTextButtonTheme(
    AppPalette palette,
    TextTheme textTheme,
  ) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.onGround,
        minimumSize: const Size(kMinInteractiveDimension, _buttonHeight),
        shape: const StadiumBorder(),
        textStyle: textTheme.labelLarge,
      ),
    );
  }

  static InputDecorationTheme _buildInputDecorationTheme(AppPalette palette) {
    OutlineInputBorder outline(Color color, {double width = Sizes.p1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.p20),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecorationTheme(
      filled: true,
      fillColor: palette.raised,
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
      errorMaxLines: 3,
      border: outline(palette.onGroundTertiary),
      enabledBorder: outline(palette.onGroundTertiary),
      focusedBorder: outline(palette.onGround, width: _focusedFieldBorderWidth),
      errorBorder: outline(errorRed),
      focusedErrorBorder: outline(errorRed, width: _focusedFieldBorderWidth),
    );
  }

  /// Toasts: a raised card floating above the tab bar.
  static SnackBarThemeData _buildSnackBarTheme(AppPalette palette) {
    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.raised,
      elevation: _toastElevation,
      insetPadding: const EdgeInsets.all(kDefaultSmallPadding),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.p20),
        side: BorderSide(color: palette.hairline, width: Sizes.p1),
      ),
    );
  }

  /// The chosen tab sits in an apricot stadium, the others stay quiet.
  static NavigationBarThemeData _buildNavigationBarTheme(
    AppPalette palette,
    TextTheme textTheme,
  ) {
    bool isSelected(Set<WidgetState> states) =>
        states.contains(WidgetState.selected);

    return NavigationBarThemeData(
      backgroundColor: palette.ground,
      surfaceTintColor: palette.ground,
      elevation: 0,
      indicatorColor: palette.accent,
      indicatorShape: const StadiumBorder(),
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed)
            ? palette.pressOverlay
            : palette.hoverOverlay,
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: Sizes.p24,
          color: isSelected(states)
              ? palette.onAccent
              : palette.onGroundSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => textTheme.labelSmall!.copyWith(
          color: isSelected(states)
              ? palette.onGround
              : palette.onGroundSecondary,
          fontWeight: isSelected(states) ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }
}
