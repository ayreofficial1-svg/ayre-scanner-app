import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Only Home's recommendation board installs these colours. The Learn
/// walkthrough deliberately uses the original app tokens.
class RecommendationTheme extends StatelessWidget {
  const RecommendationTheme({super.key, required this.child});

  final Widget child;

  static bool isNight(BuildContext context) {
    final theme = Theme.of(context);
    return theme.brightness == Brightness.dark &&
        theme.extension<RecommendationInk>() != null;
  }

  // The surrounding Home canvas stays deep green. Use graphite inside
  // the board, with blue for interaction and mint/coral for price outcomes.
  static AppThemeTokens nightTokens(AppThemeTokens base) => base.copyWith(
    surface: const Color(0xFF181F27),
    surfaceRaised: const Color(0xFF222D39),
    surfaceSunken: const Color(0xFF101720),
    hairline: const Color(0xFF354353),
    skeleton: const Color(0xFF2C3B4C),
    textPrimary: const Color(0xFFF1F5F9),
    foregroundMuted: const Color(0xFFAFBECE),
    foregroundSubtle: const Color(0xFF9DADBF),
    accent: const Color(0xFFA4CCFC),
    accentInk: const Color(0xFFB2D7FF),
    accentSoft: const Color(0xFF283B51),
    onAccent: const Color(0xFF0C2037),
    focusRing: const Color(0xFFB2D7FF),
    positive: const Color(0xFF83E0C2),
    positiveText: const Color(0xFF99E0C8),
    positiveSoft: const Color(0xFF193A34),
    negative: const Color(0xFFF3978B),
    negativeText: const Color(0xFFFFA99C),
    negativeSoft: const Color(0xFF27242C),
  );

  static AppThemeTokens _day(AppThemeTokens base) => base.copyWith(
    surface: const Color(0xFFFFFFFF),
    surfaceRaised: const Color(0xFFF2F6F3),
    surfaceSunken: const Color(0xFFEDF4EF),
    hairline: const Color(0xFFD3DFD8),
    skeleton: const Color(0xFFE1EBE5),
    textPrimary: const Color(0xFF172E26),
    foregroundMuted: const Color(0xFF50645B),
    foregroundSubtle: const Color(0xFF50645B),
    accent: const Color(0xFF124536),
    accentInk: const Color(0xFF164D3A),
    accentSoft: const Color(0xFFDFEEE6),
    onAccent: const Color(0xFFF8FBF7),
    focusRing: const Color(0xFF124536),
    positive: const Color(0xFF136844),
    positiveText: const Color(0xFF136844),
    positiveSoft: const Color(0xFFDFEEE6),
    negative: const Color(0xFFA3323E),
    negativeText: const Color(0xFFA3323E),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final palette = dark ? RecommendationInk.night : RecommendationInk.day;
    final tokens = dark ? nightTokens(context.tokens) : _day(context.tokens);
    return Theme(
      data: theme.copyWith(
        splashColor: dark ? const Color(0x1AA4CCFC) : theme.splashColor,
        highlightColor: dark ? const Color(0x12A4CCFC) : theme.highlightColor,
        hoverColor: dark ? const Color(0x0FA4CCFC) : theme.hoverColor,
        focusColor: dark ? const Color(0x26A4CCFC) : theme.focusColor,
        extensions: [
          for (final extension in theme.extensions.values)
            if (extension is! AppThemeTokens && extension is! RecommendationInk)
              extension,
          tokens,
          palette,
        ],
      ),
      child: child,
    );
  }
}

class RecommendationInk extends ThemeExtension<RecommendationInk> {
  const RecommendationInk({
    required this.targetSurface,
    required this.price,
    required this.connector,
    required this.target,
    required this.risk,
  });

  static const day = RecommendationInk(
    targetSurface: Color(0xFF124536),
    price: Color(0xFFF8FBF7),
    connector: Color(0xFFCEE2D8),
    target: Color(0xFFBDE7D1),
    risk: Color(0xFFFFC3C3),
  );
  static const night = RecommendationInk(
    targetSurface: Color(0xFF101D29),
    price: Color(0xFF94EACF),
    connector: Color(0xFFAFC7CE),
    target: Color(0xFF80CFB7),
    risk: Color(0xFFFFA99C),
  );

  static const nightEntry = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF304760), Color(0xFF23364D), Color(0xFF1D3044)],
    stops: [0, .57, 1],
  );
  static const nightCandles = Color(0xFF83B5E7);
  static const nightRim = Color(0xFF42617F);
  static const nightBody = Color(0xFFD2DCE6);

  final Color targetSurface;
  final Color price;
  final Color connector;
  final Color target;
  final Color risk;

  @override
  RecommendationInk copyWith({
    Color? targetSurface,
    Color? price,
    Color? connector,
    Color? target,
    Color? risk,
  }) => RecommendationInk(
    targetSurface: targetSurface ?? this.targetSurface,
    price: price ?? this.price,
    connector: connector ?? this.connector,
    target: target ?? this.target,
    risk: risk ?? this.risk,
  );

  @override
  RecommendationInk lerp(RecommendationInk? other, double t) {
    if (other == null) return this;
    return RecommendationInk(
      targetSurface: Color.lerp(targetSurface, other.targetSurface, t)!,
      price: Color.lerp(price, other.price, t)!,
      connector: Color.lerp(connector, other.connector, t)!,
      target: Color.lerp(target, other.target, t)!,
      risk: Color.lerp(risk, other.risk, t)!,
    );
  }
}
