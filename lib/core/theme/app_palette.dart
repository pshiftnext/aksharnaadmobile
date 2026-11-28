import 'package:flutter/material.dart';

/// Palette drawn from the physical world the app lives in:
/// saffron robes, sandalwood paste, gold kalash, tulsi leaf, aarti flame,
/// and the pre-dawn dark of a mandir at mangla aarti.
///
/// Every colour here is used somewhere in [AppTheme]. Nothing decorative.
class AppPalette {
  AppPalette._();

  // --- Brand ---------------------------------------------------------------

  /// Kesari. Saffron of the robes. Primary action colour.
  static const kesari = Color(0xFFF08A24);
  static const kesariDeep = Color(0xFFC96A10);
  static const kesariSoft = Color(0xFFFFD9A8);

  /// Suvarna. Kalash gold. Reserved for the logo, dividers and "now playing".
  static const suvarna = Color(0xFFC9A227);
  static const suvarnaLight = Color(0xFFEFD27A);

  /// Tulsi. Used only for state that means "safe / saved offline".
  static const tulsi = Color(0xFF4E7A5B);

  /// Sindoor. Destructive and error state.
  static const sindoor = Color(0xFFB03A2E);

  // --- Light surfaces (chandan / sandalwood) -------------------------------

  static const chandan = Color(0xFFF8F1E4); // page background
  static const chandanRaised = Color(0xFFFFFBF4); // cards, sheets
  static const chandanLine = Color(0xFFE5D7C0); // hairlines

  static const inkDark = Color(0xFF241B12); // body text on light
  static const inkMuted = Color(0xFF6E5F4E); // captions on light

  // --- Dark surfaces (raat / temple night) ---------------------------------

  static const raat = Color(0xFF151019); // page background
  static const raatRaised = Color(0xFF211A26); // cards, sheets
  static const raatHigh = Color(0xFF2D2433); // player bar, dialogs
  static const raatLine = Color(0xFF3A3040); // hairlines

  static const inkLight = Color(0xFFF3E9DC); // body text on dark
  static const inkDim = Color(0xFFB0A195); // captions on dark

  // --- Gradients -----------------------------------------------------------

  /// The flame. Used in the logo and the now-playing bar only.
  static const flame = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [kesariDeep, kesari, suvarnaLight],
    stops: [0.0, 0.55, 1.0],
  );

  /// Splash backdrop. A slow lift from night to ember.
  static const splashNight = RadialGradient(
    center: Alignment(0, -0.12),
    radius: 1.05,
    colors: [Color(0xFF3A2317), Color(0xFF1C1219), raat],
    stops: [0.0, 0.5, 1.0],
  );
}
