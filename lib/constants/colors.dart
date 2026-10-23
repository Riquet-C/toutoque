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
const successGreen = Color(0xFF27AE60);

const _white = Color(0xFFFFFFFF);

/// Ink laid on [errorRed], which stays dark in both schemes.
const onErrorRed = Color(0xFF101216);

/// What the pointer does to a surface. Material's own neutral overlay sits at
/// 4 %, which disappears on these grounds: the states take a wash of the accent
/// instead, so a hovered row reads as reachable rather than as dirt.
const double _kHoverOpacity = 0.08;
const double _kFocusOpacity = 0.12;
const double _kPressOpacity = 0.14;

/// A neutral grey scale and one accent. The starter carries no identity of its
/// own on purpose: a new project repaints these eight roles, and nothing else.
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

  static const light = AppPalette(
    ground: Color(0xFFF7F7F8),
    raised: _white,
    hairline: Color(0xFFE3E4E8),
    onGround: Color(0xFF17181B),
    onGroundSecondary: Color(0xFF4B4F58),
    onGroundTertiary: Color(0xFF6B7280),
    accent: Color(0xFF2563EB),
    onAccent: _white,
  );

  static const dark = AppPalette(
    ground: Color(0xFF131417),
    raised: Color(0xFF1C1E22),
    hairline: Color(0xFF2B2E34),
    onGround: Color(0xFFECEDEF),
    onGroundSecondary: Color(0xFFB3B7BE),
    onGroundTertiary: Color(0xFF878C95),
    // The light scheme's blue fails contrast on charcoal, so the dark one takes
    // a lifted instance of it.
    accent: Color(0xFF8AB4FF),
    onAccent: Color(0xFF101216),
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
    );
  }
}

extension PaletteOfContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
