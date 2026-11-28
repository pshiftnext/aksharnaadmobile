import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_palette.dart';

/// Typography: two families, clearly distinct, both with full Gujarati coverage
/// so titles like "જય સ્વામિનારાયણ" set correctly next to Latin text.
///
///  * Baloo Bhai 2  - display. Warm, high x-height, slightly rounded. Used for
///                    the wordmark, screen titles and the now-playing track name.
///  * Mukta Vaani   - body and UI. Quiet, open counters, very legible in low
///                    light at 5am, which is when this app actually gets used.
class AppTheme {
  AppTheme._();

  static const base = Color(0xFF0B0B14);
  static const baseElevated = Color(0xFF121220);
  static const glassFill = Color(0x12FFFFFF); // ~7% white
  static const glassFillStrong = Color(0x1FFFFFFF); // ~12% white
  static const glassBorder = Color(0x24FFFFFF); // ~14% white
  static const textPrimary = Color(0xFFF5F4F8);
  static const textSecondary = Color(0xB3F5F4F8); // 70%
  static const textTertiary = Color(0x73F5F4F8); // 45%
  static const danger = Color(0xFFEF5A6F);

  static TextTheme _text(Color ink, Color muted) {
    final display = GoogleFonts.balooBhai2TextTheme();
    final body = GoogleFonts.muktaVaaniTextTheme();

    return TextTheme(
      // Wordmark / hero
      displaySmall: display.displaySmall!.copyWith(
        fontSize: 34,
        height: 1.18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: ink,
      ),
      // Screen titles: "Aarti", "Kirtan", "Katha"
      headlineMedium: display.headlineMedium!.copyWith(
        fontSize: 26,
        height: 1.22,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      headlineSmall: display.headlineSmall!.copyWith(
        fontSize: 21,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      // Track and video titles in lists
      titleMedium: display.titleMedium!.copyWith(
        fontSize: 16.5,
        height: 1.3,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
      titleSmall: body.titleSmall!.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: body.bodyLarge!.copyWith(
        fontSize: 16,
        height: 1.55,
        color: ink,
      ),
      bodyMedium: body.bodyMedium!.copyWith(
        fontSize: 14.5,
        height: 1.55,
        color: ink,
      ),
      // Singer, duration, "Downloaded"
      bodySmall: body.bodySmall!.copyWith(
        fontSize: 13,
        height: 1.4,
        color: muted,
      ),
      labelLarge: body.labelLarge!.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelMedium: body.labelMedium!.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
    );
  }

  // ---------------------------------------------------------------- light --

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppPalette.kesariDeep,
      onPrimary: Colors.white,
      primaryContainer: AppPalette.kesariSoft,
      onPrimaryContainer: Color(0xFF4A2703),
      secondary: AppPalette.suvarna,
      onSecondary: Color(0xFF2A2004),
      secondaryContainer: Color(0xFFF6E7B8),
      onSecondaryContainer: Color(0xFF3A2D05),
      tertiary: AppPalette.tulsi,
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFD5E6D9),
      onTertiaryContainer: Color(0xFF15301D),
      error: AppPalette.sindoor,
      onError: Colors.white,
      errorContainer: Color(0xFFF6DAD5),
      onErrorContainer: Color(0xFF41110A),
      surface: AppPalette.chandan,
      onSurface: AppPalette.inkDark,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: AppPalette.chandanRaised,
      surfaceContainer: Color(0xFFF2E9D9),
      surfaceContainerHigh: Color(0xFFEDE2CE),
      surfaceContainerHighest: Color(0xFFE7DAC3),
      onSurfaceVariant: AppPalette.inkMuted,
      outline: AppPalette.chandanLine,
      outlineVariant: Color(0xFFEFE4D2),
      inverseSurface: AppPalette.raat,
      onInverseSurface: AppPalette.inkLight,
      inversePrimary: AppPalette.kesari,
      shadow: Color(0x22241B12),
      scrim: Color(0x99000000),
    );

    return _build(scheme, AppPalette.inkDark, AppPalette.inkMuted,
        SystemUiOverlayStyle.dark);
  }

  // ----------------------------------------------------------------- dark --

  /// The default. Mangla aarti is at five in the morning; a bright screen in a
  /// dark mandir is the fastest way to get an app deleted.
  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppPalette.kesari,
      onPrimary: Color(0xFF3A1D00),
      primaryContainer: Color(0xFF5A3210),
      onPrimaryContainer: AppPalette.kesariSoft,
      secondary: AppPalette.suvarnaLight,
      onSecondary: Color(0xFF32270A),
      secondaryContainer: Color(0xFF4C3C10),
      onSecondaryContainer: Color(0xFFF6E7B8),
      tertiary: Color(0xFF8FBE9D),
      onTertiary: Color(0xFF10301C),
      tertiaryContainer: Color(0xFF2E4A38),
      onTertiaryContainer: Color(0xFFD5E6D9),
      error: Color(0xFFE79086),
      onError: Color(0xFF4A150C),
      errorContainer: Color(0xFF6E2419),
      onErrorContainer: Color(0xFFF6DAD5),
      surface: AppPalette.raat,
      onSurface: AppPalette.inkLight,
      surfaceContainerLowest: Color(0xFF100C13),
      surfaceContainerLow: Color(0xFF1B1520),
      surfaceContainer: AppPalette.raatRaised,
      surfaceContainerHigh: AppPalette.raatHigh,
      surfaceContainerHighest: Color(0xFF382E3F),
      onSurfaceVariant: AppPalette.inkDim,
      outline: AppPalette.raatLine,
      outlineVariant: Color(0xFF2B2331),
      inverseSurface: AppPalette.chandan,
      onInverseSurface: AppPalette.inkDark,
      inversePrimary: AppPalette.kesariDeep,
      shadow: Color(0x66000000),
      scrim: Color(0xB3000000),
    );

    return _build(
        scheme, AppPalette.inkLight, AppPalette.inkDim, SystemUiOverlayStyle.light);
  }

  // ---------------------------------------------------------------- shared --

  static ThemeData _build(
      ColorScheme scheme,
      Color ink,
      Color muted,
      SystemUiOverlayStyle overlay,
      ) {
    final text = _text(ink, muted);
    final isDark = scheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,

      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlay,
        titleTextStyle: text.headlineSmall,
      ),

      // Cards carry a hairline instead of a shadow. Shadows on a warm cream
      // surface go muddy, and on the dark theme they read as nothing at all.
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),

      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        iconColor: muted,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodySmall,
        selectedColor: scheme.primary,
        selectedTileColor: scheme.primary.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),

      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      // Audio scrubber. Thin track, generous thumb — these are hands that may
      // be holding a book at the same time.
      sliderTheme: SliderThemeData(
        trackHeight: 3,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.outlineVariant,
        thumbColor: isDark ? AppPalette.suvarnaLight : AppPalette.suvarna,
        overlayColor: scheme.primary.withValues(alpha: 0.14),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
        trackShape: const RoundedRectSliderTrackShape(),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.outlineVariant,
        circularTrackColor: scheme.outlineVariant,
      ),

      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: isDark ? AppPalette.raatRaised : AppPalette.chandanRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.primary.withValues(alpha: 0.16),
        indicatorShape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
              (s) => text.labelMedium!.copyWith(
            color: s.contains(WidgetState.selected) ? scheme.primary : muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
              (s) => IconThemeData(
            size: 24,
            color: s.contains(WidgetState.selected) ? scheme.primary : muted,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          textStyle: text.labelLarge,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 50),
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          textStyle: text.labelLarge,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge,
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: scheme.onSurface),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primary.withValues(alpha: 0.18),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: text.labelMedium!.copyWith(color: ink),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        hintStyle: text.bodyMedium!.copyWith(color: muted),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? AppPalette.raatHigh : AppPalette.chandanRaised,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? AppPalette.raatHigh : AppPalette.chandanRaised,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium!.copyWith(color: scheme.onInverseSurface),
        actionTextColor: AppPalette.suvarnaLight,
        behavior: SnackBarBehavior.floating,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: muted,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: scheme.outlineVariant,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: scheme.primary, width: 2.5),
          insets: const EdgeInsets.symmetric(horizontal: 6),
        ),
      ),
    );
  }
}
