import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Branding & theme knobs — the things you'd change first when forking this
/// portfolio template for yourself. Unlike lib/legal_info.dart, none of this
/// is sensitive, so it's committed normally rather than gitignored.
class SiteConfig {
  static const String displayName = 'Pedro Sanchez';
  static const String siteTitle = '$displayName — Portfolio';

  static const String githubUrl = 'https://github.com/pedroaasanchez';
  static const String linkedinUrl =
      'https://www.linkedin.com/in/pedroaasanchez';

  static const double mobileBreakpoint = 785.0;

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
