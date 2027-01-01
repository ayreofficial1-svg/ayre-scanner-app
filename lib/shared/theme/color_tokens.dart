part of 'app_theme.dart';

// Use the same interaction and mast colours on every tab. Reserve gain and
// loss colours for outcomes, and saffron for notches and unread markers.

/// One mast variant: fill plus the ink, muted ink, translucent glass plate and
/// watermark-motif colours that sit on it.
@immutable
class MastPalette {
  const MastPalette({
    required this.fill,
    required this.ink,
    required this.muted,
    required this.glass,
    required this.motif,
  });

  const MastPalette._lightTab(this.fill)
    : ink = const Color(0xFFF7F5EF),
      muted = const Color(0xFFDEE8E1),
      glass = const Color(0x1AF7F5EF),
      motif = const Color(0x0DF7F5EF);

  const MastPalette._darkTab(this.fill, this.muted)
    : ink = const Color(0xFFF4F0E6),
      glass = const Color(0x1AF4F0E6),
      motif = const Color(0x0DF4F0E6);

  /// `--mb` — the mast backdrop.
  final Color fill;

  /// `--mi` — title ink.
  final Color ink;

  /// `--mm` — secondary text on the mast.
  final Color muted;

  /// `--gb` — header icon plates and pills.
  final Color glass;

  /// `--gh` — the decorative block watermark.
  final Color motif;

  MastPalette copyWith({
    Color? fill,
    Color? ink,
    Color? muted,
    Color? glass,
    Color? motif,
  }) => MastPalette(
    fill: fill ?? this.fill,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    glass: glass ?? this.glass,
    motif: motif ?? this.motif,
  );

  static MastPalette lerp(MastPalette a, MastPalette b, double t) =>
      MastPalette(
        fill: Color.lerp(a.fill, b.fill, t)!,
        ink: Color.lerp(a.ink, b.ink, t)!,
        muted: Color.lerp(a.muted, b.muted, t)!,
        glass: Color.lerp(a.glass, b.glass, t)!,
        motif: Color.lerp(a.motif, b.motif, t)!,
      );

  /// Whether text/icons drawn *over* [fill] should be light (the fill is dark).
  bool get isDark => fill.computeLuminance() < 0.4;
}

@immutable
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  const AppThemeTokens({
    this.isDark = false,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.surfaceOverlay,
    required this.accent,
    required this.accentInk,
    required this.accentSoft,
    required this.onAccent,
    required this.positive,
    required this.positiveSoft,
    required this.negative,
    required this.negativeSoft,
    required this.neutral,
    required this.neutralSoft,
    required this.textPrimary,
    required this.foregroundMuted,
    required this.foregroundSubtle,
    required this.textDisabled,
    required this.hairline,
    required this.featuredBorder,
    required this.fieldBorder,
    required this.navHairline,
    required this.shadowColor,
    required this.navBg,
    required this.skeleton,
    required this.avatarFill,
    required this.avatarInk,
    required this.positiveText,
    required this.negativeText,
    required this.neutralText,
    required this.highlight,
    required this.onHighlight,
    required this.highlightSoft,
    required this.highlightText,
    required this.mast,
    required this.mastChampagne,
    required this.mastHome,
    required this.mastReports,
    required this.mastLearn,
    required this.mastProfile,
    required this.notch,
    required this.homeAvatarFill,
    required this.homeAvatarInk,
    required this.focusRing,
    required this.scrim,
    required this.splashTrack,
  });

  final bool isDark;

  // Links and learning progress use brand ink. Gains have their own green.
  Color get link => accentInk;

  /// Shared across all four destinations and both forest mast palettes.
  static const dockSelection = Color(0xFFF7F5EF);

  /// Selection background on the large-window rail.
  Color get navSelection => isDark ? mast.fill : accentSoft;

  /// Forest section labels on the page background.
  Color get sectionInk => isDark
      ? const Color(0xFFA5D9BD)
      : const Color(0xFF23634C);
  Color get progress => accent;
  Color get switchTrack => isDark ? const Color(0xFF358360) : accent;
  Color get switchOffTrack =>
      isDark ? Color.lerp(optionTrack, foregroundMuted, .17)! : optionTrack;
  Color get switchThumb => isDark ? textPrimary : onAccent;
  Color get optionTrack => isDark ? surfaceOverlay : surfaceRaised;
  Color get sheetOption => isDark ? surface : optionTrack;

  /// Selected and idle options share the same borderless treatment.
  /// Keyboard users still get a contrasting ring on the focused option.
  WidgetStateProperty<BorderSide> optionFocus({bool selected = false}) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? BorderSide(color: selected ? onAccent : focusRing, width: 2)
            : BorderSide.none,
      );

  Color get warningInk => isDark ? highlightText : neutralText;
  Color get warningSoft => isDark ? highlightSoft : neutralSoft;
  Color get warningEdge => isDark ? highlight : neutral;

  /// `--bg` — page canvas / scaffold.
  final Color background;

  /// Cards and input fields.
  final Color surface;

  /// `--soft` — icon tiles, insets, segmented tracks, subordinate data.
  final Color surfaceRaised;

  /// A tonal fill recessed into its parent (progress tracks, skeletons).
  final Color surfaceSunken;
  final Color surfaceOverlay;

  /// Primary buttons and selected segments.
  final Color accent;

  /// Brand colour for small text and glyphs (links, selected labels).
  final Color accentInk;

  /// Low-emphasis brand wash.
  final Color accentSoft;

  /// Content on an [accent] fill (ivory on forest, dark ink on ivory).
  final Color onAccent;

  /// `--up` — gain fills, bars and glyphs.
  final Color positive;

  /// `--gs` — success chip / verification background.
  final Color positiveSoft;

  /// `--dn` — loss and destructive actions only.
  final Color negative;

  /// Outcome / destructive tint (12% negative over the card in light).
  final Color negativeSoft;

  /// Stale / attention foreground: subdued amber-brown. Never market red.
  final Color neutral;

  /// Champagne fill behind [neutral] text (stale plate, offline banner).
  final Color neutralSoft;

  /// `--ink` — primary text and default icon colour.
  final Color textPrimary;

  /// `--mut` — captions and secondary copy.
  final Color foregroundMuted;

  /// Timestamps and placeholders only.
  final Color foregroundSubtle;

  /// Disabled text only.
  final Color textDisabled;

  /// `--line` — opaque 1px card/divider border.
  final Color hairline;
  final Color featuredBorder;
  final Color fieldBorder;

  /// Navigation rail edge.
  final Color navHairline;

  /// Base colour for the reference shadows (alpha applied at use).
  final Color shadowColor;

  /// Rail fill and default system bar surface. The dock uses the mast fill.
  final Color navBg;

  /// Skeleton base fill (`--soft`).
  final Color skeleton;

  /// Profile identity tile fill (`--soft`).
  final Color avatarFill;

  /// Initials on [avatarFill].
  final Color avatarInk;

  /// Gain text and glyphs (`--up`).
  final Color positiveText;

  /// Loss text and glyphs (`--dn`).
  final Color negativeText;

  /// Stale / attention text on [neutralSoft].
  final Color neutralText;

  /// Saffron for the notch, unread dot and active-tab cue.
  final Color highlight;

  /// Content on a [highlight] fill (the reference NEW badge `#2B1600`).
  final Color onHighlight;

  /// Low-emphasis saffron tint.
  final Color highlightSoft;

  /// Saffron-family text that clears 4.5:1 on its theme's surfaces.
  final Color highlightText;

  /// Shared mast for tabs, onboarding and sign in.
  final MastPalette mast;

  /// Champagne mast for Create account.
  final MastPalette mastChampagne;

  /// Home mast in the two app themes.
  final MastPalette mastHome;

  /// Tab aliases use the standard mast in both themes.
  final MastPalette mastReports;
  final MastPalette mastLearn;
  final MastPalette mastProfile;

  /// The saffron card notch / dock marker (same as [highlight], kept as its
  /// own role so it can diverge from text uses of saffron).
  final Color notch;

  /// Home account-initials circle fill.
  final Color homeAvatarFill;

  /// Initials on [homeAvatarFill].
  final Color homeAvatarInk;

  /// Focus outline for keyboard / pointer focus.
  final Color focusRing;

  /// Modal barrier (ink / black at 50–60%).
  final Color scrim;

  /// Splash indicator track.
  final Color splashTrack;

  @override
  AppThemeTokens copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceSunken,
    Color? surfaceOverlay,
    Color? accent,
    Color? accentInk,
    Color? accentSoft,
    Color? onAccent,
    Color? positive,
    Color? positiveSoft,
    Color? negative,
    Color? negativeSoft,
    Color? neutral,
    Color? neutralSoft,
    Color? textPrimary,
    Color? foregroundMuted,
    Color? foregroundSubtle,
    Color? textDisabled,
    Color? hairline,
    Color? featuredBorder,
    Color? fieldBorder,
    Color? navHairline,
    Color? shadowColor,
    Color? navBg,
    Color? skeleton,
    Color? avatarFill,
    Color? avatarInk,
    Color? positiveText,
    Color? negativeText,
    Color? neutralText,
    Color? highlight,
    Color? onHighlight,
    Color? highlightSoft,
    Color? highlightText,
    MastPalette? mast,
    MastPalette? mastChampagne,
    MastPalette? mastHome,
    MastPalette? mastReports,
    MastPalette? mastLearn,
    MastPalette? mastProfile,
    Color? notch,
    Color? homeAvatarFill,
    Color? homeAvatarInk,
    Color? focusRing,
    Color? scrim,
    Color? splashTrack,
  }) {
    return AppThemeTokens(
      isDark: isDark,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      surfaceOverlay: surfaceOverlay ?? this.surfaceOverlay,
      accent: accent ?? this.accent,
      accentInk: accentInk ?? this.accentInk,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
      positive: positive ?? this.positive,
      positiveSoft: positiveSoft ?? this.positiveSoft,
      negative: negative ?? this.negative,
      negativeSoft: negativeSoft ?? this.negativeSoft,
      neutral: neutral ?? this.neutral,
      neutralSoft: neutralSoft ?? this.neutralSoft,
      textPrimary: textPrimary ?? this.textPrimary,
      foregroundMuted: foregroundMuted ?? this.foregroundMuted,
      foregroundSubtle: foregroundSubtle ?? this.foregroundSubtle,
      textDisabled: textDisabled ?? this.textDisabled,
      hairline: hairline ?? this.hairline,
      featuredBorder: featuredBorder ?? this.featuredBorder,
      fieldBorder: fieldBorder ?? this.fieldBorder,
      navHairline: navHairline ?? this.navHairline,
      shadowColor: shadowColor ?? this.shadowColor,
      navBg: navBg ?? this.navBg,
      skeleton: skeleton ?? this.skeleton,
      avatarFill: avatarFill ?? this.avatarFill,
      avatarInk: avatarInk ?? this.avatarInk,
      positiveText: positiveText ?? this.positiveText,
      negativeText: negativeText ?? this.negativeText,
      neutralText: neutralText ?? this.neutralText,
      highlight: highlight ?? this.highlight,
      onHighlight: onHighlight ?? this.onHighlight,
      highlightSoft: highlightSoft ?? this.highlightSoft,
      highlightText: highlightText ?? this.highlightText,
      mast: mast ?? this.mast,
      mastChampagne: mastChampagne ?? this.mastChampagne,
      mastHome: mastHome ?? this.mastHome,
      mastReports: mastReports ?? this.mastReports,
      mastLearn: mastLearn ?? this.mastLearn,
      mastProfile: mastProfile ?? this.mastProfile,
      notch: notch ?? this.notch,
      homeAvatarFill: homeAvatarFill ?? this.homeAvatarFill,
      homeAvatarInk: homeAvatarInk ?? this.homeAvatarInk,
      focusRing: focusRing ?? this.focusRing,
      scrim: scrim ?? this.scrim,
      splashTrack: splashTrack ?? this.splashTrack,
    );
  }

  @override
  AppThemeTokens lerp(ThemeExtension<AppThemeTokens>? other, double t) {
    if (other is! AppThemeTokens) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppThemeTokens(
      isDark: t < 0.5 ? isDark : other.isDark,
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceRaised: c(surfaceRaised, other.surfaceRaised),
      surfaceSunken: c(surfaceSunken, other.surfaceSunken),
      surfaceOverlay: c(surfaceOverlay, other.surfaceOverlay),
      accent: c(accent, other.accent),
      accentInk: c(accentInk, other.accentInk),
      accentSoft: c(accentSoft, other.accentSoft),
      onAccent: c(onAccent, other.onAccent),
      positive: c(positive, other.positive),
      positiveSoft: c(positiveSoft, other.positiveSoft),
      negative: c(negative, other.negative),
      negativeSoft: c(negativeSoft, other.negativeSoft),
      neutral: c(neutral, other.neutral),
      neutralSoft: c(neutralSoft, other.neutralSoft),
      textPrimary: c(textPrimary, other.textPrimary),
      foregroundMuted: c(foregroundMuted, other.foregroundMuted),
      foregroundSubtle: c(foregroundSubtle, other.foregroundSubtle),
      textDisabled: c(textDisabled, other.textDisabled),
      hairline: c(hairline, other.hairline),
      featuredBorder: c(featuredBorder, other.featuredBorder),
      fieldBorder: c(fieldBorder, other.fieldBorder),
      navHairline: c(navHairline, other.navHairline),
      shadowColor: c(shadowColor, other.shadowColor),
      navBg: c(navBg, other.navBg),
      skeleton: c(skeleton, other.skeleton),
      avatarFill: c(avatarFill, other.avatarFill),
      avatarInk: c(avatarInk, other.avatarInk),
      positiveText: c(positiveText, other.positiveText),
      negativeText: c(negativeText, other.negativeText),
      neutralText: c(neutralText, other.neutralText),
      highlight: c(highlight, other.highlight),
      onHighlight: c(onHighlight, other.onHighlight),
      highlightSoft: c(highlightSoft, other.highlightSoft),
      highlightText: c(highlightText, other.highlightText),
      mast: MastPalette.lerp(mast, other.mast, t),
      mastChampagne: MastPalette.lerp(mastChampagne, other.mastChampagne, t),
      mastHome: MastPalette.lerp(mastHome, other.mastHome, t),
      mastReports: MastPalette.lerp(mastReports, other.mastReports, t),
      mastLearn: MastPalette.lerp(mastLearn, other.mastLearn, t),
      mastProfile: MastPalette.lerp(mastProfile, other.mastProfile, t),
      notch: c(notch, other.notch),
      homeAvatarFill: c(homeAvatarFill, other.homeAvatarFill),
      homeAvatarInk: c(homeAvatarInk, other.homeAvatarInk),
      focusRing: c(focusRing, other.focusRing),
      scrim: c(scrim, other.scrim),
      splashTrack: c(splashTrack, other.splashTrack),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppThemeTokens get tokens => Theme.of(this).extension<AppThemeTokens>()!;
}
