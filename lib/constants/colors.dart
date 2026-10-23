/// Two doors, and nothing else:
///
/// - a surface or a piece of text: `context.palette`, whichever scheme is in
///   force.
/// - a state that means the same thing in both schemes: [errorRed],
///   [successGreen].
///
/// `colorScheme` is what Material widgets read internally, and the theme fills
/// it from the palette. Never write a `Color(0x…)` outside this file.
library;

import 'package:flutter/material.dart';

/// Fixed on purpose: a failure and a success read the same in both schemes.
const errorRed = Color(0xFFEB5757);
const successGreen = Color(0xFF4E8A68);

const _white = Color(0xFFFFFFFF);
const _plum = Color(0xFF38213A);

/// Ink laid on [errorRed], which stays dark in both schemes.
const onErrorRed = Color(0xFF101216);

/// What the pointer does to a surface. Material's own neutral overlay sits at
/// 4 %, which disappears on these grounds: the states take a wash of the accent
/// instead, so a hovered row reads as reachable rather than as dirt.
const double _kHoverOpacity = 0.08;
const double _kFocusOpacity = 0.12;
const double _kPressOpacity = 0.14;

/// Apricot and plum: a warm ground, plum ink, one apricot accent.
///
/// The light apricot is too pale to read on the ground (1.9:1): it only ever
/// fills a surface that carries [onAccent], never text, an icon or an outline.
///
/// One value per role in every scheme, so a role can never exist in one scheme
/// and be missing in the other.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.ground,
    required this.raised,
    required this.hairline,
    required this.onGround,
    required this.onGroundSecondary,
    required this.onGroundTertiary,
    required this.accent,
    required this.onAccent,
    required this.bowlRim,
    required this.completed,
  });

  /// The page itself.
  final Color ground;

  /// Anything lifted off the page: a card, a sheet, a field.
  final Color raised;

  /// Separators.
  final Color hairline;

  final Color onGround;

  /// Prose under a name: a summary, a notice.
  final Color onGroundSecondary;

  /// Labels, placeholders, field outlines, and whatever is disabled.
  final Color onGroundTertiary;

  final Color accent;
  final Color onAccent;

  /// The thick enamel-like rim around the meal being served, and nothing else.
  final Color bowlRim;

  /// What is done, like a meal already served.
  final Color completed;

  static const light = AppPalette(
    ground: Color(0xFFFFF6EC),
    raised: _white,
    hairline: Color(0xFFF0DCC6),
    onGround: _plum,
    onGroundSecondary: Color(0xFF5E4560),
    onGroundTertiary: Color(0xFF7A627B),
    accent: Color(0xFFF3A35B),
    onAccent: _plum,
    bowlRim: _plum,
    completed: Color(0xFF3F7458),
  );

  static const dark = AppPalette(
    ground: Color(0xFF241823),
    raised: Color(0xFF30212F),
    hairline: Color(0xFF46334A),
    onGround: Color(0xFFF7EAE6),
    onGroundSecondary: Color(0xFFD5C0CF),
    onGroundTertiary: Color(0xFFAD96A9),
    accent: Color(0xFFF5AE6B),
    onAccent: _plum,
    bowlRim: Color(0xFFF5AE6B),
    completed: Color(0xFF7DB896),
  );

  /// Hover, focus and press, for whatever paints them: the theme hands these to
  /// every ink, so a call site never mixes its own.
  Color get hoverOverlay => accent.withValues(alpha: _kHoverOpacity);

  Color get focusOverlay => accent.withValues(alpha: _kFocusOpacity);

  Color get pressOverlay => accent.withValues(alpha: _kPressOpacity);

  @override
  AppPalette copyWith({
    Color? ground,
    Color? raised,
    Color? hairline,
    Color? onGround,
    Color? onGroundSecondary,
    Color? onGroundTertiary,
    Color? accent,
    Color? onAccent,
    Color? bowlRim,
    Color? completed,
  }) {
    return AppPalette(
      ground: ground ?? this.ground,
      raised: raised ?? this.raised,
      hairline: hairline ?? this.hairline,
      onGround: onGround ?? this.onGround,
      onGroundSecondary: onGroundSecondary ?? this.onGroundSecondary,
      onGroundTertiary: onGroundTertiary ?? this.onGroundTertiary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      bowlRim: bowlRim ?? this.bowlRim,
      completed: completed ?? this.completed,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;

    return AppPalette(
      ground: Color.lerp(ground, other.ground, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      onGround: Color.lerp(onGround, other.onGround, t)!,
      onGroundSecondary: Color.lerp(
        onGroundSecondary,
        other.onGroundSecondary,
        t,
      )!,
      onGroundTertiary: Color.lerp(
        onGroundTertiary,
        other.onGroundTertiary,
        t,
      )!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      bowlRim: Color.lerp(bowlRim, other.bowlRim, t)!,
      completed: Color.lerp(completed, other.completed, t)!,
    );
  }
}

extension PaletteOfContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
