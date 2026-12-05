import 'package:flutter/material.dart';

/// NeoDesk colour tokens (brand/design-system/tokens.json). Widgets in lib/nd
/// take colours only from here: `NdColors.of(context).brand`.
@immutable
class NdColors extends ThemeExtension<NdColors> {
  const NdColors({
    required this.surface,
    required this.surfaceRaised,
    required this.line,
    required this.lineSoft,
    required this.ink,
    required this.muted,
    required this.brand,
    required this.brandHover,
    required this.onBrand,
    required this.brandTint,
    required this.select,
    required this.signal,
    required this.danger,
    required this.onDanger,
    required this.scrim,
  });

  /// The NeoDesk mark is exactly this blue in both themes; it is not a UI colour.
  static const Color mark = Color(0xFF0072CE);

  final Color surface;
  final Color surfaceRaised;
  final Color line;
  final Color lineSoft;
  final Color ink;
  final Color muted;
  final Color brand;
  final Color brandHover;
  final Color onBrand;
  final Color brandTint;
  final Color select;
  final Color signal;
  final Color danger;
  final Color onDanger;
  final Color scrim;

  static const light = NdColors(
    surface: Color(0xFFF5F8FC),
    surfaceRaised: Color(0xFFFFFFFF),
    line: Color(0xFFD6DEEA),
    lineSoft: Color(0xFFE6ECF4),
    ink: Color(0xFF0F1A2A),
    muted: Color(0xFF56657A),
    brand: Color(0xFF0068BD),
    brandHover: Color(0xFF00559C),
    onBrand: Color(0xFFFFFFFF),
    brandTint: Color(0xFFDCEBF9),
    select: Color(0xFFEEF5FC),
    signal: Color(0xFFF2A93B),
    danger: Color(0xFFB42318),
    onDanger: Color(0xFFFFFFFF),
    scrim: Color(0x660F1A2A),
  );

  static const dark = NdColors(
    surface: Color(0xFF0C121B),
    surfaceRaised: Color(0xFF151D29),
    line: Color(0xFF283445),
    lineSoft: Color(0xFF202B3A),
    ink: Color(0xFFE6ECF3),
    muted: Color(0xFF93A1B4),
    brand: Color(0xFF4DA3F0),
    brandHover: Color(0xFF7CBCF5),
    onBrand: Color(0xFF031A33),
    brandTint: Color(0xFF10263D),
    select: Color(0xFF1A2432),
    signal: Color(0xFFF5B754),
    danger: Color(0xFFF97066),
    onDanger: Color(0xFF2A0703),
    scrim: Color(0x99000000),
  );

  static NdColors of(BuildContext context) =>
      Theme.of(context).extension<NdColors>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  NdColors copyWith({
    Color? surface,
    Color? surfaceRaised,
    Color? line,
    Color? lineSoft,
    Color? ink,
    Color? muted,
    Color? brand,
    Color? brandHover,
    Color? onBrand,
    Color? brandTint,
    Color? select,
    Color? signal,
    Color? danger,
    Color? onDanger,
    Color? scrim,
  }) {
    return NdColors(
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      line: line ?? this.line,
      lineSoft: lineSoft ?? this.lineSoft,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      brand: brand ?? this.brand,
      brandHover: brandHover ?? this.brandHover,
      onBrand: onBrand ?? this.onBrand,
      brandTint: brandTint ?? this.brandTint,
      select: select ?? this.select,
      signal: signal ?? this.signal,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  NdColors lerp(ThemeExtension<NdColors>? other, double t) {
    if (other is! NdColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return NdColors(
      surface: l(surface, other.surface),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
      line: l(line, other.line),
      lineSoft: l(lineSoft, other.lineSoft),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      brand: l(brand, other.brand),
      brandHover: l(brandHover, other.brandHover),
      onBrand: l(onBrand, other.onBrand),
      brandTint: l(brandTint, other.brandTint),
      select: l(select, other.select),
      signal: l(signal, other.signal),
      danger: l(danger, other.danger),
      onDanger: l(onDanger, other.onDanger),
      scrim: l(scrim, other.scrim),
    );
  }
}
