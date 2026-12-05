import 'package:flutter/material.dart';

/// NeoDesk type scale (brand/design-system/tokens.json). Sizes are logical
/// pixels; heights are line-height / font-size. Colours come from NdColors.
class NdFonts {
  NdFonts._();

  static const String display = 'Geologica';
  static const String sans = 'Onest';
  static const String mono = 'JetBrainsMono';
}

class NdText {
  NdText._();

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static const TextStyle title = TextStyle(
    fontFamily: NdFonts.display,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.28,
  );

  static const TextStyle heading = TextStyle(
    fontFamily: NdFonts.display,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(
    fontFamily: NdFonts.sans,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
    fontFeatures: _tabular,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: NdFonts.sans,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    fontFeatures: _tabular,
  );

  static const TextStyle label = TextStyle(
    fontFamily: NdFonts.sans,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
  );

  /// Device ID on the home screen, shown in groups of three: `482 913 077`.
  static const TextStyle deviceId = TextStyle(
    fontFamily: NdFonts.mono,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w500,
    letterSpacing: 28 * 0.04,
    fontFeatures: _tabular,
  );

  static const TextStyle data = TextStyle(
    fontFamily: NdFonts.mono,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    fontFeatures: _tabular,
  );
}
