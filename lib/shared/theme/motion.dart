part of 'app_theme.dart';

// ─── Motion ────────────────────────────────────────────────────────────────
abstract final class AppMotion {
  /// A gentle deceleration for entrances and one-way reveals.
  static const Curve ease = Cubic(0.22, 0.61, 0.36, 1);

  /// A soft start and finish for changes between two visible states.
  static const Curve easeInOut = Curves.easeInOutSine;

  // Small changes finish before a page change. Dismissal is faster than
  // entry so returning to an already familiar screen never waits on it.
  static const Duration pressIn = Duration(milliseconds: 72);
  static const Duration buttonPress = Duration(milliseconds: 140);
  static const Duration controlChange = Duration(milliseconds: 170);
  static const Duration pageTransition = Duration(milliseconds: 280);
  static const Duration pageDismiss = Duration(milliseconds: 230);

  /// Tab-to-tab content fade in the shell.
  static const Duration tabFade = Duration(milliseconds: 160);

  /// Opening a sheet or modal.
  static const Duration overlaySlide = Duration(milliseconds: 260);

  /// Card entrance: [entranceRise] px up + fade.
  static const Duration cardEntrance = Duration(milliseconds: 220);
  static const double entranceRise = 5;
  static const Duration entranceStagger = Duration(milliseconds: 24);

  /// Count-up on first real data only.
  static const Duration countUp = Duration(milliseconds: 400);

  /// The wave settles at 700ms. The last icon stroke finishes at 950ms.
  static const Duration dockSelection = Duration(milliseconds: 950);

  /// Sliding selection mark on the navigation rail.
  static const Duration navMarker = Duration(milliseconds: 190);

  /// Switch all theme-dependent surfaces together without interpolating frames.
  static const Duration themeSwitch = Duration.zero;

  /// Recommendation range reveal, once per new valid content.
  static const Duration rangeDraw = Duration(milliseconds: 380);

  /// Chart draw-on; shares the range timing.
  static const Duration chartDraw = rangeDraw;

  /// Expand, collapse, and filter size changes.
  static const Duration expand = Duration(milliseconds: 210);

  /// Generic fallback for call sites not yet reconciled.
  static const Duration slow = Duration(milliseconds: 400);

  /// Retained for the one existing digit-settle call site.
  static const Duration digitRoll = Duration(milliseconds: 260);

  // Retained aliases for components not yet migrated.
  static const Duration fast = buttonPress;
  static const Duration medium = pageTransition;
  static const Duration entrance = cardEntrance;
  static const Duration stagger = entranceStagger;

  // A zero-duration AnimatedSize can request another layout during its own
  // layout pass. Show the final child directly when motion is disabled.
  static Widget resize(
    BuildContext context, {
    required Duration duration,
    required Curve curve,
    required AlignmentGeometry alignment,
    required Widget child,
  }) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedSize(
      duration: duration,
      curve: curve,
      alignment: alignment,
      child: child,
    );
  }

  static AnimationStyle snackBarStyleOf(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: pageDismiss,
          reverseDuration: controlChange,
        );
}
