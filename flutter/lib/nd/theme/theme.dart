import 'package:flutter/material.dart';

import '../../common.dart' show ColorThemeExtension;
import 'colors.dart';
import 'typography.dart';

export 'colors.dart';
export 'motion.dart';
export 'typography.dart';

/// Applies NeoDesk colours and fonts on top of RustDesk's ThemeData, so the
/// screens we have not redesigned yet still look like NeoDesk. Material 3 stays
/// off, as upstream has it.
class NdTheme {
  NdTheme._();

  static ThemeData light(ThemeData base) => _apply(base, NdColors.light);
  static ThemeData dark(ThemeData base) => _apply(base, NdColors.dark);

  static ThemeData _apply(ThemeData base, NdColors c) {
    final radius8 = BorderRadius.circular(8);
    final textTheme = _textTheme(base.textTheme, c);

    final elevated = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return c.line;
        if (s.contains(WidgetState.hovered) || s.contains(WidgetState.pressed)) {
          return c.brandHover;
        }
        return c.brand;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.disabled) ? c.muted : c.onBrand),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(0),
      padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 16)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: radius8)),
    );

    final outlined = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.hovered) ? c.select : c.surfaceRaised),
      foregroundColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.disabled) ? c.muted : c.ink),
      side: WidgetStatePropertyAll(BorderSide(color: c.line)),
      padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 16)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: radius8)),
    );

    final text = ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return c.muted;
        if (s.contains(WidgetState.hovered)) return c.brandHover;
        return c.brand;
      }),
      padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 12)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: radius8)),
    );

    final selected = WidgetStateProperty.resolveWith<Color?>((s) {
      if (s.contains(WidgetState.disabled)) return null;
      return s.contains(WidgetState.selected) ? c.brand : null;
    });

    var input = base.inputDecorationTheme;
    if (input.filled) {
      OutlineInputBorder border(Color color, [double width = 1]) =>
          OutlineInputBorder(
              borderRadius: radius8,
              borderSide: BorderSide(color: color, width: width));
      input = input.copyWith(
        fillColor: c.surfaceRaised,
        hoverColor: c.select,
        hintStyle: TextStyle(color: c.muted),
        border: border(c.line),
        enabledBorder: border(c.line),
        focusedBorder: border(c.brand, 1.5),
        errorBorder: border(c.danger),
        focusedErrorBorder: border(c.danger, 1.5),
      );
    }

    final rustdesk = base.extension<ColorThemeExtension>();
    final extensions = <ThemeExtension<dynamic>>[
      for (final e in base.extensions.values)
        if (e is! ColorThemeExtension) e as dynamic,
      if (rustdesk != null)
        rustdesk.copyWith(
          border: c.line,
          border3: c.lineSoft,
          highlight: c.brandTint,
          errorBannerBg: c.danger.withAlpha(0x1F),
          me: c.brand,
          divider: c.line,
        ),
      c,
    ];

    return base.copyWith(
      primaryColor: c.brand,
      indicatorColor: c.brand,
      scaffoldBackgroundColor: c.surface,
      canvasColor: c.surfaceRaised,
      cardColor: c.surfaceRaised,
      dialogBackgroundColor: c.surfaceRaised,
      dividerColor: c.line,
      hintColor: c.muted,
      hoverColor: c.select,
      colorScheme: base.colorScheme.copyWith(
        primary: c.brand,
        onPrimary: c.onBrand,
        secondary: c.brand,
        onSecondary: c.onBrand,
        error: c.danger,
        onError: c.onDanger,
        surface: c.surfaceRaised,
        onSurface: c.ink,
        // ignore: deprecated_member_use
        background: c.surface,
      ),
      textTheme: textTheme,
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: NdFonts.sans),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: elevated.merge(base.elevatedButtonTheme.style)),
      outlinedButtonTheme: OutlinedButtonThemeData(
          style: outlined.merge(base.outlinedButtonTheme.style)),
      textButtonTheme:
          TextButtonThemeData(style: text.merge(base.textButtonTheme.style)),
      inputDecorationTheme: input,
      dialogTheme: base.dialogTheme.copyWith(
        backgroundColor: c.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.line),
        ),
      ),
      popupMenuTheme: base.popupMenuTheme.copyWith(
        color: c.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: radius8,
          side: BorderSide(color: c.line),
        ),
      ),
      menuBarTheme: MenuBarThemeData(
        style: MenuStyle(backgroundColor: WidgetStatePropertyAll(c.surfaceRaised)),
      ),
      tabBarTheme: base.tabBarTheme.copyWith(
        labelColor: c.ink,
        unselectedLabelColor: c.muted,
      ),
      switchTheme: base.switchTheme.copyWith(
        thumbColor: selected,
        trackColor: WidgetStateProperty.resolveWith<Color?>((s) {
          if (s.contains(WidgetState.disabled)) return null;
          return s.contains(WidgetState.selected) ? c.brand.withAlpha(0x80) : null;
        }),
      ),
      checkboxTheme: base.checkboxTheme.copyWith(
        fillColor: selected,
        checkColor: WidgetStatePropertyAll(c.onBrand),
      ),
      radioTheme: base.radioTheme.copyWith(fillColor: selected),
      scrollbarTheme: base.scrollbarTheme.copyWith(
        thumbColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.dragged) || s.contains(WidgetState.hovered)) {
            return c.muted;
          }
          return c.line;
        }),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.brand,
        selectionColor: c.brand.withAlpha(0x47),
        selectionHandleColor: c.brand,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.brand),
      extensions: extensions,
    );
  }

  static TextTheme _textTheme(TextTheme base, NdColors c) {
    final t = base.apply(fontFamily: NdFonts.sans);
    TextStyle? ink(TextStyle? s) => s?.copyWith(color: c.ink);
    return t.copyWith(
      titleLarge: ink(t.titleLarge),
      titleMedium: ink(t.titleMedium),
      titleSmall: ink(t.titleSmall),
      bodyLarge: ink(t.bodyLarge),
      bodyMedium: ink(t.bodyMedium),
      bodySmall: ink(t.bodySmall),
      labelLarge: t.labelLarge?.copyWith(color: c.brand),
    );
  }
}
