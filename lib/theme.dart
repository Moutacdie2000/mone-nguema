import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens — MONE Nguema
/// Issus du cahier des charges et de la charte graphique.
class MoneTokens {
  // Couleurs identité (couronne d'épines)
  static const blue       = Color(0xFF102A6F);
  static const blueDeep   = Color(0xFF0A1B4A);
  static const blueMid    = Color(0xFF1B3A8A);
  static const blueSoft   = Color(0xFF3B69B9);
  static const gold       = Color(0xFFC5A059);
  static const goldSoft   = Color(0xFFD9BE82);
  static const goldDark   = Color(0xFF8E6F33);
  static const light      = Color(0xFFE0E0E0);
  static const steel      = Color(0xFFA0A0A0);
  static const ink        = Color(0xFF0A1330);
  static const paper      = Color(0xFFF4F1EA);

  // Charte logique finance (impérative)
  static const profitHigh = Color(0xFF006D4E);   // > 4 000 €
  static const profitMid  = Color(0xFF3B69B9);   // 2 000 – 4 000 €
  static const loss       = Color(0xFF8B1F2D);   // < 2 000 €

  // Dérivés UI
  static const greenSoft  = Color(0xFF5CD9A0);
  static const redSoft    = Color(0xFFEF7A86);
  static const blueLight  = Color(0xFF9BB6E8);

  // Surfaces
  static const surfaceDark = Color(0xFF1D1B20);
  static const cardOverlay = Color(0x14FFFFFF);     // 8%
  static const cardBorder  = Color(0x1FFFFFFF);     // 12%
  static const goldEdgeBg  = Color(0x14C5A059);     // 8% gold

  /// Couleur logique pour un solde (€).
  static Color soldeColor(double solde) {
    if (solde > 4000) return profitHigh;
    if (solde >= 2000) return profitMid;
    return loss;
  }

  static String soldeLabel(double solde) {
    if (solde > 4000) return 'Vert · Profit Élevé';
    if (solde >= 2000) return 'Bleu · Gestion Stable';
    return 'Rouge · Alerte Perte';
  }
}

/// Polices — Cormorant Garamond (titres), Inter Tight (UI), JetBrains Mono (chiffres).
class MoneFonts {
  static TextStyle serif({
    double size = 18,
    FontWeight weight = FontWeight.w600,
    Color color = MoneTokens.light,
    double letterSpacing = 0.3,
    FontStyle style = FontStyle.normal,
    double? height,
  }) =>
      GoogleFonts.cormorantGaramond(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        fontStyle: style,
        height: height,
      );

  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    Color color = MoneTokens.light,
    double letterSpacing = 0.2,
    double? height,
  }) =>
      GoogleFonts.interTight(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle mono({
    double size = 11,
    FontWeight weight = FontWeight.w400,
    Color color = MoneTokens.light,
    double letterSpacing = 0.5,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
      );

  static TextStyle eyebrow({Color color = MoneTokens.gold}) => sans(
        size: 10,
        weight: FontWeight.w600,
        color: color,
        letterSpacing: 3,
      ).copyWith(
        // Always uppercase rendered by widget callers.
      );

  static TextStyle label({Color color = MoneTokens.steel}) => sans(
        size: 10,
        weight: FontWeight.w500,
        color: color,
        letterSpacing: 1.5,
      );
}

/// Theme global de l'app.
ThemeData buildMoneTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: MoneTokens.ink,
    colorScheme: const ColorScheme.dark(
      primary: MoneTokens.gold,
      onPrimary: Color(0xFF1A1305),
      secondary: MoneTokens.blueSoft,
      surface: MoneTokens.surfaceDark,
      onSurface: MoneTokens.light,
      error: MoneTokens.loss,
    ),
    textTheme: GoogleFonts.interTightTextTheme(base.textTheme).apply(
      bodyColor: MoneTokens.light,
      displayColor: Colors.white,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: MoneFonts.serif(size: 18, color: Colors.white),
      iconTheme: const IconThemeData(color: MoneTokens.light),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0x1FFFFFFF),
      thickness: 1,
      space: 1,
    ),
  );
}
