import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/theme/pb_radii.dart';
import 'package:probashi_bondu/widgets/motion/pb_page_transitions.dart';

/// প্রবাসী বন্ধু — হিন্দ সিলিগুড়ি + লোগো-অনুযায়ী কালার সিস্টেম
class AppTheme {
  AppTheme._();

  static ColorScheme _lightScheme() {
    return ColorScheme(
      brightness: Brightness.light,
      primary: PbColors.brandNavy,
      onPrimary: PbColors.onBrandLight,
      primaryContainer: PbColors.pastelBlue,
      onPrimaryContainer: PbColors.brandNavyDark,
      secondary: PbColors.brandGreen,
      onSecondary: PbColors.onBrandLight,
      secondaryContainer: PbColors.pastelGreen,
      onSecondaryContainer: PbColors.brandNavyDark,
      tertiary: PbColors.brandSun,
      onTertiary: PbColors.brandNavyDark,
      error: PbColors.badgeRed,
      onError: PbColors.onBrandLight,
      surface: PbColors.surface,
      onSurface: PbColors.textPrimary,
      onSurfaceVariant: PbColors.textSecondary,
      outline: PbColors.cardStroke,
      outlineVariant: PbColors.brandCreamDeep,
      shadow: Colors.black26,
      scrim: Colors.black54,
      inverseSurface: PbColors.brandNavyDark,
      onInverseSurface: PbColors.onBrandLight,
      inversePrimary: PbColors.brandSunSoft,
      surfaceContainerHighest: PbColors.brandCreamDeep,
      surfaceContainerHigh: PbColors.brandCream,
      surfaceContainer: PbColors.brandCream,
      surfaceContainerLow: PbColors.surface,
      surfaceContainerLowest: PbColors.surface,
      surfaceTint: Colors.transparent,
    );
  }

  static ThemeData light(ColorScheme? override) {
    final scheme = override ?? _lightScheme();
    return _build(scheme, Brightness.light);
  }

  static ThemeData dark(ColorScheme? override) {
    final scheme = override ??
        ColorScheme.fromSeed(
          seedColor: PbColors.brandNavy,
          brightness: Brightness.dark,
          surface: const Color(0xFF121820),
        );
    return _build(scheme, Brightness.dark);
  }

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final base = ThemeData(brightness: brightness, colorScheme: scheme);
    final textTheme = GoogleFonts.hindSiliguriTextTheme(base.textTheme).apply(
      bodyColor: brightness == Brightness.light ? PbColors.textPrimary : scheme.onSurface,
      displayColor: brightness == Brightness.light ? PbColors.textPrimary : scheme.onSurface,
    );

    final isLight = brightness == Brightness.light;

    const fadeSlide = PbFadeSlidePageTransitionsBuilder();
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      textTheme: textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: fadeSlide,
          TargetPlatform.iOS: fadeSlide,
          TargetPlatform.macOS: fadeSlide,
          TargetPlatform.linux: fadeSlide,
          TargetPlatform.windows: fadeSlide,
          TargetPlatform.fuchsia: fadeSlide,
        },
      ),
      splashFactory: InkSparkle.splashFactory,
      scaffoldBackgroundColor: isLight ? PbColors.pageBackground : scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: isLight ? PbColors.pageBackground : scheme.surface,
        foregroundColor: isLight ? PbColors.textPrimary : scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: isLight ? PbColors.textPrimary : scheme.onSurface,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: IconThemeData(color: isLight ? PbColors.brandNavy : scheme.onSurface),
      ),
      cardTheme: CardTheme(
        color: isLight ? PbColors.surface : scheme.surfaceContainerHighest,
        elevation: 0,
        shadowColor: PbColors.brandNavy.withValues(alpha: 0.08),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PbRadii.md),
          side: BorderSide(color: isLight ? PbColors.cardStroke : Colors.white10),
        ),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: isLight ? PbColors.surface : scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PbRadii.lg)),
        elevation: 8,
        shadowColor: Colors.black26,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? PbColors.brandCreamDeep.withValues(alpha: 0.65) : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(PbRadii.sm + 2)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PbRadii.sm + 2),
          borderSide: BorderSide(color: PbColors.cardStroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PbRadii.sm + 2),
          borderSide: BorderSide(color: PbColors.brandNavy.withValues(alpha: 0.85), width: 2),
        ),
        focusColor: PbColors.brandGreen.withValues(alpha: 0.06),
        hintStyle: TextStyle(color: PbColors.textMuted.withValues(alpha: 0.85)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PbColors.brandNavy,
          foregroundColor: PbColors.onBrandLight,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PbRadii.sm + 2)),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PbColors.brandNavy,
          side: BorderSide(color: PbColors.brandNavy.withValues(alpha: 0.35)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PbRadii.sm + 2)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: PbColors.brandGreenMuted),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: PbColors.pageBackground,
        elevation: 10,
        shadowColor: PbColors.brandNavy.withValues(alpha: 0.06),
        indicatorColor: PbColors.brandGreen.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((s) {
          final w = s.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500;
          final c = s.contains(WidgetState.selected) ? PbColors.brandNavy : PbColors.textMuted;
          return textTheme.labelMedium?.copyWith(fontWeight: w, color: c);
        }),
        iconTheme: WidgetStateProperty.resolveWith((s) {
          final c = s.contains(WidgetState.selected) ? PbColors.brandGreen : PbColors.textMuted;
          return IconThemeData(color: c, size: 24);
        }),
      ),
      dividerTheme: DividerThemeData(color: PbColors.cardStroke, thickness: 1),
    );
  }
}
