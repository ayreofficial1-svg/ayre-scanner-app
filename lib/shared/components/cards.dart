import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// The app's card material: `surface` fill, 1px opaque line and the
/// asymmetric silhouette (TL 8, TR/BR/BL 26).
///
/// Cards are **flat** by default. A shadow is reserved for the explicitly
/// raised hero surfaces ([featured]; [strongShadow] for the report summary /
/// profile identity). The saffron [notch] is opt-in. Never nested — a card
/// inside a card is a borderless row group ([RowGroup]) or a soft inset
/// ([InkPanel]).
class AyreCard extends StatelessWidget {
  static const _defaultPadding = EdgeInsets.symmetric(
    horizontal: AppSpace.cardPadding,
    vertical: AppSpace.cardVerticalPadding,
  );

  const AyreCard({
    super.key,
    required this.child,
    this.padding = _defaultPadding,
    this.color,
    this.borderColor,
    this.radius,
    this.onTap,
    this.accentEdge = false,
    this.accentColor,
    this.featured = false,
    this.strongShadow = false,
    this.insetFocusRing = false,
    this.notch = false,
    this.clip,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  /// Overrides the asymmetric [AppShape.card] with a uniform radius.
  final double? radius;
  final VoidCallback? onTap;

  /// An accent-tinted 1.5px border marking a featured card.
  final bool accentEdge;
  final Color? accentColor;

  /// Opts the card into the reference raised shadow.
  final bool featured;

  /// The slightly stronger raised shadow.
  final bool strongShadow;
  final bool insetFocusRing;

  /// Draws the saffron notch on the top edge (21 from the left, 21×5).
  final bool notch;

  /// Whether the content is clipped to the card's corners. Null (default)
  /// clips only when [padding] is zero.
  final bool? clip;

  static BorderRadius _inner(BorderRadius r) => BorderRadius.only(
    topLeft: Radius.circular((r.topLeft.x - 1).clamp(0, 999)),
    topRight: Radius.circular((r.topRight.x - 1).clamp(0, 999)),
    bottomRight: Radius.circular((r.bottomRight.x - 1).clamp(0, 999)),
    bottomLeft: Radius.circular((r.bottomLeft.x - 1).clamp(0, 999)),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final borderRadius = radius == null
        ? AppShape.card
        : BorderRadius.circular(radius!);
    final edgeColor = accentColor ?? t.accent;
    final brightness = Theme.of(context).brightness;
    final emphasized = featured || strongShadow;
    final shouldClip = clip ?? (padding == EdgeInsets.zero);

    final padded = Padding(
      padding: padding == _defaultPadding
          ? EdgeInsets.symmetric(
              horizontal: AppSpace.gutterOf(context),
              vertical: AppSpace.cardVerticalPadding,
            )
          : padding,
      child: child,
    );

    Widget card = DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? (emphasized && t.isDark ? t.surfaceRaised : t.surface),
        borderRadius: borderRadius,
        border: Border.all(
          color: accentEdge
              ? edgeColor.withValues(alpha: 0.55)
              : borderColor ?? (emphasized ? t.featuredBorder : t.hairline),
          width: accentEdge ? 1.5 : 1,
        ),
        boxShadow: strongShadow
            ? AppElevation.raisedStrong(t, brightness)
            : featured
            ? AppElevation.raised(t, brightness)
            : AppElevation.flat,
      ),
      child: shouldClip
          ? ClipRRect(borderRadius: _inner(borderRadius), child: padded)
          : padded,
    );

    if (notch) {
      card = Stack(
        clipBehavior: Clip.none,
        children: [
          card,
          Positioned(
            left: AppShape.notchInset,
            top: AppShape.notchOffsetY,
            width: AppShape.notchWidth,
            height: AppShape.notchHeight,
            child: ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.notch,
                  borderRadius: AppShape.notch,
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (onTap == null) return card;
    return PressableScale(
      onTap: onTap,
      shape: borderRadius,
      insetFocusRing: insetFocusRing,
      child: card,
    );
  }
}

/// A tonal fill nested inside a card (Spec §8.3, `.ayre-inset`) — either
/// recessed into the surface ([raised] false, the default: a track, an inset
/// readout region) or lifted slightly off it ([raised] true: a nested tonal
/// block, an icon tile backing). This is a repurposing of the previous
/// "terminal readout panel" concept, not a rename-only pass — there are no
/// "live feed" semantics for this component, just a plain sub-surface fill at
/// the Spec's 12px inset radius. The class name is kept as `InkPanel` (rather
/// than introducing e.g. `AyreInset`) so the existing call sites don't need
/// touching to keep compiling; consider a rename when one of those screens' own phase
/// (5/6) is in progress.
class InkPanel extends StatelessWidget {
  const InkPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpace.md,
      vertical: AppSpace.md,
    ),
    this.raised = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// False (default): recessed/sunken fill ([AppThemeTokens.surfaceSunken]).
  /// True: lifted/raised fill ([AppThemeTokens.surfaceRaised]).
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: raised ? t.surfaceRaised : t.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.inset),
      ),
      child: child,
    );
  }
}
