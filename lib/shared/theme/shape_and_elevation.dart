part of 'app_theme.dart';

// ─── Radii ─────────────────────────────────────────────────────────────────
// The scalar constants remain for existing consumers (and now carry the new
// values); the asymmetric card silhouette lives in [AppShape].
abstract final class AppRadius {
  /// Large corner of the card silhouette (the small TL corner is [small]).
  static const double card = 26;

  /// The small top-left corner of primary cards.
  static const double small = 8;

  /// Chips, fields, segments, tiles and compact icon controls.
  static const double chip = 13;
  static const double inset = 13;
  static const double control = 13;
  static const double iconTile = 13;

  /// Selected segment inside a segmented track.
  static const double segmentSelected = control;

  /// Sheet top corners.
  static const double sheet = 26;

  static const double pill = 999;
  static const double circle = 999;

  static const double button = control;
}

/// Asymmetric silhouettes and geometry from the reference. A single scalar
/// radius cannot express them, so shapes are encoded explicitly.
abstract final class AppShape {
  /// Card: TL 8, TR/BR/BL 26.
  static const BorderRadius card = BorderRadius.only(
    topLeft: Radius.circular(AppRadius.small),
    topRight: Radius.circular(AppRadius.card),
    bottomRight: Radius.circular(AppRadius.card),
    bottomLeft: Radius.circular(AppRadius.card),
  );

  static const BorderRadius button = field;

  /// Fields, segments, tiles, compact icon controls.
  static const BorderRadius field = BorderRadius.all(
    Radius.circular(AppRadius.control),
  );

  /// Selected segment inside the soft track.
  static const BorderRadius segmentSelected = BorderRadius.all(
    Radius.circular(AppRadius.segmentSelected),
  );

  /// Bottom sheet and dock top corners.
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(AppRadius.sheet),
  );

  /// Saffron notch: 21 from the card's left edge, y = −1, 21×5, bottom
  /// corners 2.
  static const double notchInset = 21;
  static const double notchWidth = 21;
  static const double notchHeight = 5;
  static const double notchOffsetY = -1;
  static const BorderRadius notch = BorderRadius.vertical(
    bottom: Radius.circular(2),
  );

  /// Minimum visual height of buttons and inputs.
  static const double controlHeight = 55;

  /// Standard icon tile edge (44) and prominent tile edge (55).
  static const double iconTileSize = 44;
  static const double prominentTileSize = 55;

  /// Switch track 44×26, thumb 20, inset 3.
  static const double switchWidth = 44;
  static const double switchHeight = 26;
  static const double switchThumb = 20;
  static const double switchInset = 3;

  /// Minimum mast heights and the rise at the right edge.
  static const double mastHome = 192;
  static const double mastTab = 120;
  static const double mastLogin = 322;
  static const double mastRegister = 233;
  static const double mastDiagonal = 55;
  static const double homeMastDiagonal = 34;
  static const double tabMastDiagonal = 21;

  /// Summary / identity cards overlap the mast bottom by this much.
  static const double mastOverlap = 21;

  /// A card surface: fill, opaque 1px line and the asymmetric radius.
  static BoxDecoration cardDecoration(
    AppThemeTokens t, {
    Color? color,
    List<BoxShadow>? shadows,
    BorderRadius radius = card,
  }) => BoxDecoration(
    color: color ?? t.surface,
    borderRadius: radius,
    border: Border.all(color: t.hairline),
    boxShadow: shadows,
  );

  /// The same silhouette as a [ShapeBorder] (Material `shape:` slots).
  static RoundedRectangleBorder cardBorder(
    AppThemeTokens t, {
    BorderRadius radius = card,
  }) => RoundedRectangleBorder(
    borderRadius: radius,
    side: BorderSide(color: t.hairline),
  );
}

// ─── Elevation ─────────────────────────────────────────────────────────────
/// Most cards are flat with a border. Shadows appear only on the explicitly
/// raised hero surfaces (Home card; report summary / profile identity at a
/// slightly stronger alpha).
abstract final class AppElevation {
  static const List<BoxShadow> flat = <BoxShadow>[];

  static List<BoxShadow> raised(AppThemeTokens t, Brightness brightness) =>
      _shadow(t, brightness, 0.07);

  static List<BoxShadow> raisedStrong(
    AppThemeTokens t,
    Brightness brightness,
  ) => _shadow(t, brightness, 0.09);

  static List<BoxShadow> overlay(AppThemeTokens t, Brightness brightness) =>
      _shadow(t, brightness, 0.18, blur: 20, offset: 6);

  static List<BoxShadow> _shadow(
    AppThemeTokens t,
    Brightness brightness,
    double alpha, {
    double blur = 18,
    double offset = 5,
  }) {
    if (brightness == Brightness.dark && t.shadowColor.a == 0) return flat;
    return [
      BoxShadow(
        color: t.shadowColor.withValues(alpha: alpha * t.shadowColor.a),
        blurRadius: blur,
        offset: Offset(0, offset),
      ),
    ];
  }
}
