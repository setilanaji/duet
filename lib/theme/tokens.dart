import 'package:flutter/material.dart';

/// Mirrors packages/shared/src/tokens.ts. Color values are duplicated as
/// const hex strings so the Dart code is identifiable next to the existing
/// web/mobile palette; the [Color] constants are derived from the same values.
class DuetTokens {
  DuetTokens._();

  static const String duetPink = '#FF4FA3';
  static const String bubblePink = '#FFC1DA';
  static const String blush = '#FFE6F0';
  static const String cream = '#FFF7F2';
  static const String sunnyYellow = '#FFA726';
  static const String mint = '#7DE4D1';
  static const String lilac = '#C7B0FF';
  static const String sky = '#8ED6FF';
  static const String lime = '#B7F56A';
  static const String coral = '#FF7D66';
  static const String charcoal = '#111111';
  static const String stone = '#8E8E93';
  static const String mist = '#F2F3F5';
  static const String white = '#FFFFFF';

  static const Color cDuetPink = Color(0xFFFF4FA3);
  static const Color cBubblePink = Color(0xFFFFC1DA);
  static const Color cBlush = Color(0xFFFFE6F0);
  static const Color cCream = Color(0xFFFFF7F2);
  static const Color cSunny = Color(0xFFFFA726);
  static const Color cMint = Color(0xFF7DE4D1);
  static const Color cLilac = Color(0xFFC7B0FF);
  static const Color cSky = Color(0xFF8ED6FF);
  static const Color cLime = Color(0xFFB7F56A);
  static const Color cCoral = Color(0xFFFF7D66);
  static const Color cCharcoal = Color(0xFF111111);
  static const Color cStone = Color(0xFF8E8E93);
  static const Color cMist = Color(0xFFF2F3F5);
  static const Color cInk = Color(0xFF18203D);
  static const Color cSubtle = Color(0xFF626776);
  static const Color cBgWeb = Color(0xFFFFF1F6);
  static const Color cBgMobile = Color(0xFFFFFDFC);
  static const Color cBorder = Color(0xFFECE7EA);

  static Color fromHex(String hex) {
    final cleaned = hex.replaceFirst('#', '');
    final value = int.parse(cleaned.length == 6 ? 'FF$cleaned' : cleaned, radix: 16);
    return Color(value);
  }

  static const double radiusSm = 12;
  static const double radiusMd = 18;
  static const double radiusLg = 28;
  static const double radiusXl = 36;
  static const double radiusPill = 999;

  static List<BoxShadow> get cardShadow => const [
        BoxShadow(
          color: Color(0x14111111),
          blurRadius: 42,
          offset: Offset(0, 14),
        ),
      ];

  static List<BoxShadow> get softShadow => const [
        BoxShadow(
          color: Color(0x24FF4FA3),
          blurRadius: 60,
          offset: Offset(0, 18),
        ),
      ];

  static List<BoxShadow> get buttonShadow => const [
        BoxShadow(
          color: Color(0x3DFF4FA3),
          blurRadius: 24,
          offset: Offset(0, 12),
        ),
      ];
}

/// Per-theme accent palette keyed by [ThemeName] id.
class DuetThemePalette {
  final Color primary;
  final Color primaryContainer;
  final Color secondary;
  final Color background;

  const DuetThemePalette({
    required this.primary,
    required this.primaryContainer,
    required this.secondary,
    required this.background,
  });

  static const Map<String, DuetThemePalette> byId = {
    'duet-pink': DuetThemePalette(
      primary: DuetTokens.cDuetPink,
      primaryContainer: DuetTokens.cBlush,
      secondary: DuetTokens.cSunny,
      background: Color(0xFFFFF7FB),
    ),
    'bubble': DuetThemePalette(
      primary: DuetTokens.cBubblePink,
      primaryContainer: DuetTokens.cBlush,
      secondary: DuetTokens.cLilac,
      background: Color(0xFFFFF6FC),
    ),
    'mint': DuetThemePalette(
      primary: DuetTokens.cMint,
      primaryContainer: Color(0xFFE5F8F4),
      secondary: DuetTokens.cSky,
      background: Color(0xFFF1FBF8),
    ),
    'lilac': DuetThemePalette(
      primary: DuetTokens.cLilac,
      primaryContainer: Color(0xFFEFE6FF),
      secondary: DuetTokens.cSky,
      background: Color(0xFFF7F2FF),
    ),
    'sunny': DuetThemePalette(
      primary: DuetTokens.cSunny,
      primaryContainer: Color(0xFFFFEFD2),
      secondary: DuetTokens.cCoral,
      background: Color(0xFFFFF8EE),
    ),
  };
}
