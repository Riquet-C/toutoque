import 'package:flutter/material.dart';

/// Constant sizes to be used in the app (paddings, gaps, rounded corners etc.)
class Sizes {
  static const p1 = 1.5;
  static const p4 = 4.0;
  static const p8 = 8.0;
  static const p10 = 10.0;
  static const p12 = 12.0;
  static const p13 = 13.0;
  static const p14 = 14.0;
  static const p15 = 15.0;
  static const p16 = 16.0;
  static const p17 = 17.0;
  static const p20 = 20.0;
  static const p24 = 24.0;
  static const p32 = 32.0;
  static const p36 = 36.0;
  static const p40 = 40.0;
  static const p48 = 48.0;
  static const p64 = 64.0;
}

/// Constant gap widths
const gapW4 = SizedBox(width: Sizes.p4);
const gapW8 = SizedBox(width: Sizes.p8);
const gapW12 = SizedBox(width: Sizes.p12);
const gapW16 = SizedBox(width: Sizes.p16);
const gapW20 = SizedBox(width: Sizes.p20);
const gapW24 = SizedBox(width: Sizes.p24);
const gapW36 = SizedBox(width: Sizes.p36);
const gapW48 = SizedBox(width: Sizes.p48);
const gapW64 = SizedBox(width: Sizes.p64);

/// Constant gap heights
const gapH4 = SizedBox(height: Sizes.p4);
const gapH8 = SizedBox(height: Sizes.p8);
const gapH12 = SizedBox(height: Sizes.p12);
const gapH16 = SizedBox(height: Sizes.p16);
const gapH20 = SizedBox(height: Sizes.p20);
const gapH24 = SizedBox(height: Sizes.p24);
const gapH36 = SizedBox(height: Sizes.p36);
const gapH48 = SizedBox(height: Sizes.p48);
const gapH64 = SizedBox(height: Sizes.p64);

/// Padding
const kDefaultTinyPadding = Sizes.p10;
const kDefaultSmallPadding = Sizes.p16;
const kDefaultPadding = Sizes.p20;
const kDefaultLargePadding = Sizes.p36;
const kDefaultPaddingAll = EdgeInsets.all(kDefaultPadding);

/// Shadow
final defaultShadow = BoxShadow(
  color: Colors.black.withValues(alpha: 0.25),
  blurRadius: 20,
);

/// Radius
const kLargeBorderRadius = Sizes.p40;
const kMediumBorderRadius = Sizes.p20;
const kDefaultRadius = Sizes.p10;
final kInputBorderRadiusCircular = BorderRadius.circular(kMediumBorderRadius);
final boxRadius = BorderRadius.circular(Sizes.p20);

final borderRadiusDefault = BorderRadius.circular(kDefaultRadius);
final radiusDefault = const Radius.circular(kDefaultRadius);
