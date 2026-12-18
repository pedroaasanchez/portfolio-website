import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Generic template knobs — theme and layout, with nothing identifying in
/// it. Committed normally, unlike lib/personal_info.dart.
class SiteConfig {
  /// One-line role shown under your name in the hero header.
  static const String heroTagline =
      'Computer Science Graduate & Software Developer';

  static const double mobileBreakpoint = 785.0;

  /// Below this width the desktop layout uses a tighter hero.
  static const double compactBreakpoint = 1100.0;

  /// Widest the timeline and project grid get, so they don't stretch on
  /// large monitors.
  static const double maxContentWidth = 1100.0;

  /// Intro line of the Get in touch section.
  static const String contactIntro =
      'Have a role, a project or a question in mind? Get in touch.';

  /// Swap for a different Google Font to re-theme the whole site's type.
  static TextTheme buildTextTheme(TextTheme base) =>
      GoogleFonts.poppinsTextTheme(base);

  // Warm amber — distinctive without being the overused teal/cyan.
  static const Color accentColor = Color(0xFFD97706);

  // Dark theme surfaces — near-black, no purple tint from Material defaults.
  static const Color darkSurface = Color(0xFF0D0D0D);
  static const Color darkOnSurface = Color(0xFFF0F0F0);
  static const Color darkSurfaceContainerLow = Color(0xFF141414);
  static const Color darkSurfaceContainer = Color(0xFF1C1C1C);
  static const Color darkSurfaceContainerHigh = Color(0xFF242424);
  static const Color darkPrimaryContainer = Color(0xFF1C1C1C);
  static const Color darkOnPrimaryContainer = Color(0xFFF0F0F0);

  // Light theme surfaces — crisp off-white.
  static const Color lightSurface = Color(0xFFFAFAFA);
  static const Color lightOnSurface = Color(0xFF111111);
  static const Color lightSurfaceContainerLow = Color(0xFFF5F5F5);
  static const Color lightSurfaceContainer = Color(0xFFEFEFEF);
  static const Color lightSurfaceContainerHigh = Color(0xFFE8E8E8);
  static const Color lightPrimaryContainer = Color(0xFFFFF8EC);
  static const Color lightOnPrimaryContainer = Color(0xFF111111);
}
