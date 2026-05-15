import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Colour palette ────────────────────────────────────────────────────────
class AppColors {
  AppColors._();

  static const bg          = Color(0xFF0D0C14);
  static const surface     = Color(0xFF161523);
  static const surfaceUp   = Color(0xFF1E1C2E);
  static const border      = Color(0xFF2A2840);
  static const borderSoft  = Color(0xFF211F33);

  static const textPrimary   = Color(0xFFF0EEFF);
  static const textSecondary = Color(0xFF7571A0);
  static const textMuted     = Color(0xFF3E3C5A);

  static const accent      = Color(0xFF7B6EF6);
  static const accentSoft  = Color(0xFF2D2850);
  static const green       = Color(0xFF3DD68C);

  // Mood colours
  static const mAwful   = Color(0xFFE05555);
  static const mSad     = Color(0xFF5B8FE8);
  static const mNeutral = Color(0xFF9B93D4);
  static const mContent = Color(0xFF3DC4A0);
  static const mHappy   = Color(0xFFF5BE2E);
}

// ─── Typography ───────────────────────────────────────────────────────────
class AppText {
  AppText._();

  /// Plus Jakarta Sans — headings / display
  static TextStyle display(double size, FontWeight w, Color c,
          {double ls = -0.4}) =>
      GoogleFonts.plusJakartaSans(
          fontSize: size, fontWeight: w, color: c, letterSpacing: ls);

  /// DM Sans — body / UI labels
  static TextStyle body(double size, FontWeight w, Color c,
          {double ls = 0.0}) =>
      GoogleFonts.dmSans(
          fontSize: size, fontWeight: w, color: c, letterSpacing: ls);

  /// IBM Plex Mono — data / timestamps / badges
  static TextStyle mono(double size, FontWeight w, Color c,
          {double ls = 0.3}) =>
      GoogleFonts.ibmPlexMono(
          fontSize: size, fontWeight: w, color: c, letterSpacing: ls);
}

// ─── Responsive breakpoints ───────────────────────────────────────────────
class Responsive {
  Responsive._();

  static bool isMobile(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width < 600;
  static bool isTablet(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width >= 600 &&
      MediaQuery.of(ctx).size.width < 1024;
  static bool isDesktop(BuildContext ctx) =>
      MediaQuery.of(ctx).size.width >= 1024;

  /// Horizontal page padding that scales with screen width
  static double hPad(BuildContext ctx) {
    final w = MediaQuery.of(ctx).size.width;
    if (w >= 1024) return 0; // centred by maxWidth constraint
    if (w >= 600)  return 32;
    return 20;
  }

  /// Max content width
  static double maxWidth(BuildContext ctx) {
    final w = MediaQuery.of(ctx).size.width;
    if (w >= 1024) return 700;
    if (w >= 600)  return 560;
    return double.infinity;
  }

  /// Face size in mood picker, clamped per screen
  static double faceSize(BuildContext ctx) {
    final w = MediaQuery.of(ctx).size.width;
    if (w >= 1024) return 52;
    if (w >= 600)  return 46;
    return 38;
  }
}

// ─── Shared decoration helpers ────────────────────────────────────────────
BoxDecoration surfaceCard({
  Color? color,
  double radius = 20,
  Color? borderColor,
  List<BoxShadow>? shadows,
}) =>
    BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? AppColors.border, width: 1.5),
      boxShadow: shadows,
    );