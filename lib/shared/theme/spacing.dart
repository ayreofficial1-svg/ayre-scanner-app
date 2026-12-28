part of 'app_theme.dart';

/// Spacing: golden-ratio-inspired sequence (8, 13, 21, 34, 55, 89) for named
/// roles, with the 4px ladder retained for micro-spacing and existing call
/// sites.
abstract final class AppSpace {
  // The reference sequence.
  static const double s8 = 8;
  static const double s13 = 13;
  static const double s21 = 21;
  static const double s26 = 26;
  static const double s34 = 34;
  static const double s55 = 55;
  static const double s89 = 89;

  // Micro / generic ladder.
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  /// Page horizontal padding / gutter at the reference width.
  static const double pageHorizontal = 21;

  /// Page top padding for headerless pages.
  static const double pageTop = 13;

  /// Interpolate from 13 at 320 logical pixels to 21 at 390.
  static double gutterOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return 13.0 + 8.0 * ((width - 320) / 70).clamp(0.0, 1.0).toDouble();
  }

  /// Gap above a section label / between major sections.
  static const double sectionGap = lg;

  /// Gap between sibling cards and rows.
  static const double cardGap = 13;

  /// Card internal padding.
  static const double cardPadding = 21;
  static const double cardVerticalPadding = s13;

  /// Gap between elements inside a card.
  static const double inCardGap = 13;

  /// Vertical padding of a hairline-divided row.
  static const double hairlineRowPadding = s8;
  static const double row = hairlineRowPadding;

  /// Section label gap below.
  static const double sectionLabelBelow = 6;

  /// Minimum tappable dimension.
  static const double minTarget = 48;
}
