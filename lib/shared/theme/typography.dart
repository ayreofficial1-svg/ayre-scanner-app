part of 'app_theme.dart';

/// The type scale (logical px at the 390 reference).
abstract final class AppTextScale {
  /// Dock label.
  static const double navLabel = 12;
  static const double navLabelApple = 12;

  /// Eyebrow / section label / chip.
  static const double eyebrow = 12;
  static const double chip = 12;

  /// Field label, date/detail, notice, secondary caption.
  static const double fieldLabel = 13;
  static const double notice = 13;

  /// Hint / body copy.
  static const double hint = 13;
  static const double body = 15;

  /// Subtitle, greeting.
  static const double subtitle = 15;

  /// Row label, button, auth field content.
  static const double rowLabel = 15;
  static const double button = 15;

  /// Small heading, profit/share.
  static const double sectionHeading = 17;

  /// Signal level price.
  static const double levelPrice = 20;

  /// Section title / card ticker.
  static const double cardTitle = 21;
  static const double featuredHeadline = 21;

  /// Main title / stat count / report percentage.
  static const double page = 34;
  static const double stat = 34;

  /// Home greeting and account name.
  static const double homeGreeting = 15;
  static const double homeName = 34;

  /// Legacy salutation sizes, retained unchanged for the current Home and
  /// onboarding call sites until their phases migrate them.
  static const double greeting = 34;
  static const double greetingName = 24;

  /// Sign-in title.
  static const double signInTitle = 44;

  /// Display financial hero.
  static const double hero = 55;
  static const double heroXL = 55;
}

// ─── Typography: Manrope everywhere ────────────────────────────────────────
// Bundled static weights 500/600/700/800 (assets/fonts, SIL OFL). No network
// at first launch. Glyphs Manrope lacks (e.g. Devanagari) fall back to the
// platform font via Flutter's normal fallback.
abstract final class AppTypo {
  static const String family = 'Manrope';

  /// Converts a CSS `em` tracking value into Flutter's absolute px.
  static double tracking(double fontSize, double em) => em * fontSize;

  static TextStyle _m({
    required double fontSize,
    required FontWeight fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) => TextStyle(
    fontFamily: family,
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    // Keep inherited Material metrics out of bundled Manrope styles.
    height: height ?? 1.3,
    letterSpacing: letterSpacing ?? 0,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
  );

  /// Headings and display text (default 800, tight tracking).
  static TextStyle display({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => _m(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing ?? -0.3,
  );

  /// Body and UI text.
  static TextStyle ui({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => _m(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  /// Every financial figure, date and count: Manrope with tabular figures so
  /// values never reflow. Signed minus, ₹ and Indian grouping are formatting
  /// concerns of the callers and render from the bundled glyphs.
  static TextStyle num({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => _m(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    tabular: true,
  );

  /// Retained alias of [num] for existing call sites.
  static TextStyle ticker({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => num(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  // ── Display roles ────────────────────────────────────────────────────────

  /// Main title / stat count: 34 / 800 / 1.1 / −0.8.
  static TextStyle pageTitle(AppThemeTokens t, {Color? color}) => display(
    fontSize: AppTextScale.page,
    color: color ?? t.textPrimary,
    height: 1.1,
    letterSpacing: -0.8,
  );

  /// Sign-in title: 44 / 800 / 1.1 / −0.8.
  static TextStyle signInTitle(AppThemeTokens t, {Color? color}) => display(
    fontSize: AppTextScale.signInTitle,
    color: color ?? t.textPrimary,
    height: 1.1,
    letterSpacing: -0.8,
  );

  /// Home name: 40 / 800 / 1.1 / −0.8.
  static TextStyle homeName(AppThemeTokens t, {Color? color}) => display(
    fontSize: AppTextScale.homeName,
    color: color ?? t.textPrimary,
    height: 1.1,
    letterSpacing: -0.8,
  );

  /// Stat count: 34 / 800 / 1.1 / −0.8, tabular.
  static TextStyle stat(AppThemeTokens t, {Color? color}) => num(
    fontSize: AppTextScale.stat,
    fontWeight: FontWeight.w800,
    color: color ?? t.textPrimary,
    height: 1.1,
    letterSpacing: -0.8,
  );

  /// Report percentage: 34 / 800 / 1.0 / −0.8, tabular.
  static TextStyle reportPercent(AppThemeTokens t, {Color? color}) => num(
    fontSize: AppTextScale.stat,
    fontWeight: FontWeight.w800,
    color: color ?? t.textPrimary,
    height: 1.0,
    letterSpacing: -0.8,
  );

  /// Section title / card ticker: 21 / 800 / 1.2 / −0.3.
  static TextStyle featuredHeadline(AppThemeTokens t, {Color? color}) =>
      display(
        fontSize: AppTextScale.featuredHeadline,
        color: color ?? t.textPrimary,
        height: 1.2,
        letterSpacing: -0.3,
      );

  static TextStyle sectionTitle(AppThemeTokens t, {Color? color}) =>
      featuredHeadline(t, color: color);

  static TextStyle cardTitle(AppThemeTokens t, {Color? color}) =>
      featuredHeadline(t, color: color);

  // ── Numeric roles ────────────────────────────────────────────────────────

  /// Display financial hero: 55 / 800 / 1.0 / −1.5.
  static TextStyle heroValue(AppThemeTokens t, {Color? color}) => num(
    fontSize: AppTextScale.hero,
    fontWeight: FontWeight.w800,
    color: color ?? t.textPrimary,
    height: 1.0,
    letterSpacing: -1.5,
  );

  /// Signal level price: 20 / 800 / −0.4, tabular.
  static TextStyle levelPrice(AppThemeTokens t, {Color? color}) => num(
    fontSize: AppTextScale.levelPrice,
    fontWeight: FontWeight.w800,
    color: color ?? t.textPrimary,
    letterSpacing: -0.4,
  );

  static TextStyle value(
    AppThemeTokens t, {
    Color? color,
    double fontSize = 14,
  }) => num(
    fontSize: fontSize,
    fontWeight: FontWeight.w700,
    color: color ?? t.textPrimary,
  );

  static TextStyle valueSmall(AppThemeTokens t, {Color? color}) => num(
    fontSize: AppTextScale.hint,
    fontWeight: FontWeight.w500,
    color: color ?? t.foregroundMuted,
    letterSpacing: 0,
  );

  // ── UI roles ─────────────────────────────────────────────────────────────

  /// Body: 15 / 500 / 1.47.
  static TextStyle body(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.body,
    fontWeight: FontWeight.w500,
    color: color ?? t.textPrimary,
    height: 1.47,
  );

  /// Emphasised body / subtitle strong: 15 / 700.
  static TextStyle bodyStrong(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.body,
    fontWeight: FontWeight.w700,
    color: color ?? t.textPrimary,
    height: 1.4,
  );

  /// Subtitle / greeting: 15 / 500 / 1.4, muted.
  static TextStyle subtitle(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.subtitle,
    fontWeight: FontWeight.w500,
    color: color ?? t.foregroundMuted,
    height: 1.4,
  );

  /// Reading copy (legal, lessons, notes): 16 / 500 / 1.55.
  static TextStyle reading(AppThemeTokens t, {Color? color}) => ui(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: color ?? t.textPrimary,
    height: 1.55,
  );

  /// Row label: 15 / 700.
  static TextStyle rowLabel(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.rowLabel,
    fontWeight: FontWeight.w700,
    color: color ?? t.textPrimary,
    height: 1.35,
  );

  /// Hint / secondary line: 13 / 500 / 1.4, muted.
  static TextStyle hint(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.hint,
    fontWeight: FontWeight.w500,
    color: color ?? t.foregroundMuted,
    height: 1.4,
  );

  static TextStyle caption(AppThemeTokens t, {Color? color}) =>
      hint(t, color: color);

  /// Eyebrow / section label: 12 / 800 with optically spaced caps. Callers apply
  /// upper-casing.
  static TextStyle label(
    AppThemeTokens t, {
    Color? color,
    double fontSize = AppTextScale.eyebrow,
  }) => ui(
    fontSize: fontSize,
    fontWeight: FontWeight.w800,
    color: color ?? t.foregroundMuted,
    letterSpacing: 0.9,
    height: 1.35,
  );

  /// Field label: 13 / 700.
  static TextStyle fieldLabel(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.fieldLabel,
    fontWeight: FontWeight.w700,
    color: color ?? t.textPrimary,
  );

  /// Auth field content: 15 / 600.
  static TextStyle fieldValue(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.rowLabel,
    fontWeight: FontWeight.w600,
    color: color ?? t.textPrimary,
  );

  /// Chip: 12 / 800.
  static TextStyle chip(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.chip,
    fontWeight: FontWeight.w800,
    color: color ?? t.textPrimary,
  );

  /// Small heading / profit per share: 17 / 800.
  static TextStyle sectionHeading(AppThemeTokens t, {Color? color}) => display(
    fontSize: AppTextScale.sectionHeading,
    color: color ?? t.textPrimary,
    height: 1.25,
    letterSpacing: -0.2,
  );

  /// Supporting metadata / notice: 13 / 500 / 1.4, muted.
  static TextStyle meta(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.notice,
    fontWeight: FontWeight.w500,
    color: color ?? t.foregroundMuted,
    height: 1.4,
  );

  /// Dock label: 12 / 700 on every platform, constant weight so selection
  /// never changes the width.
  static TextStyle navLabel(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.navLabel,
    fontWeight: FontWeight.w700,
    color: color,
  );

  /// Button: 15 / 800.
  static TextStyle button(AppThemeTokens t, {Color? color}) => ui(
    fontSize: AppTextScale.button,
    fontWeight: FontWeight.w800,
    color: color,
    height: 1.3,
  );
}
