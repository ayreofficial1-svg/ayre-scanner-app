import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart'
    show ContentWidth;
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'responsive.dart';

/// Which [MastPalette] a masthead uses.
enum AyreMastTone {
  /// Shared mast.
  standard,

  /// Champagne variant for registration.
  champagne,

  /// All four tabs resolve to the same palette.
  home,
  reports,
  learn,
  profile,
}

extension AyreMastToneX on AyreMastTone {
  MastPalette paletteOf(AppThemeTokens t) => switch (this) {
    AyreMastTone.standard => t.mast,
    AyreMastTone.champagne => t.mastChampagne,
    AyreMastTone.home => t.mastHome,
    AyreMastTone.reports => t.mastReports,
    AyreMastTone.learn => t.mastLearn,
    AyreMastTone.profile => t.mastProfile,
  };
}

/// A diagonal masthead with a watermark and room for its content to grow.
///
/// Use [AyreMastScaffold] when the first card overlaps the mast.
class AyreMasthead extends StatelessWidget {
  const AyreMasthead({
    super.key,
    this.tone = AyreMastTone.standard,
    this.height = AppShape.mastRegister,
    this.child,
    this.palette,
    this.padding,
    this.overlap = 0,
    this.contentBottomClearance,
  }) : _tab = false;

  const AyreMasthead.tab({
    super.key,
    this.tone = AyreMastTone.standard,
    this.height = AppShape.mastTab,
    required this.child,
    this.overlap = 0,
    this.contentBottomClearance,
  }) : _tab = true,
       palette = null,
       padding = null;

  final AyreMastTone tone;

  /// How far the first card overlaps the mast bottom. The mast
  /// *paints* [overlap] below its layout box, so the card that follows
  /// occupies real layout space, stays hit-testable and paints over it.
  final double overlap;
  final double? contentBottomClearance;

  final bool _tab;

  /// Minimum height from the top of the window, including the safe inset.
  final double height;

  /// Overrides [tone] with an explicit palette.
  final MastPalette? palette;

  /// Content laid over the backdrop.
  final Widget? child;

  /// Optional padding inside the system insets.
  final EdgeInsetsGeometry? padding;

  /// Reference y of the first content line (inset included).
  static const double contentTop = 55;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = palette ?? tone.paletteOf(t);
    final safe = MediaQuery.paddingOf(context);
    final top = safe.top;
    final gutter = AppSpace.gutterOf(context);
    final home = _tab && tone == AyreMastTone.home;
    final (targetTop, minimumTopPad, diagonal) = switch ((_tab, home)) {
      (true, true) => (42.0, AppSpace.s8, AppShape.homeMastDiagonal),
      (true, false) => (34.0, AppSpace.xxs, AppShape.tabMastDiagonal),
      (false, _) => (contentTop, AppSpace.s13, AppShape.mastDiagonal),
    };
    final shortTab = _tab && MediaQuery.sizeOf(context).height < 480;
    final topPad = shortTab
        ? minimumTopPad
        : math.max(minimumTopPad, targetTop - top);
    final resolved =
        padding ?? EdgeInsetsDirectional.fromSTEB(gutter, topPad, gutter, 0);

    return DefaultTextStyle.merge(
      style: TextStyle(color: p.ink),
      child: IconTheme.merge(
        data: IconThemeData(color: p.ink),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.overlayStyleOver(
            p.fill,
            Theme.of(context).brightness,
          ),
          child: CustomPaint(
            painter: _MastPainter(
              palette: p,
              edge: t.isDark ? t.background : null,
              overlap: overlap,
              diagonal: diagonal,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: shortTab
                    ? top + kToolbarHeight + AppSpace.s8
                    : _tab && !home
                    ? math.max(
                        height - overlap,
                        top + kToolbarHeight + AppSpace.s8,
                      )
                    : height -
                          overlap +
                          math.max(0.0, top + topPad - targetTop),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: safe.left,
                  right: safe.right,
                  top: top,
                  bottom:
                      contentBottomClearance ?? math.max(_tab ? 8.0 : 0.0, diagonal - overlap),
                ).add(resolved),
                child: _tab
                    ? Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth:
                                AppBreakpoints.contentMaxWidth - 2 * gutter,
                          ),
                          child: SizedBox(width: double.infinity, child: child),
                        ),
                      )
                    : child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MastPainter extends CustomPainter {
  const _MastPainter({
    required this.palette,
    required this.edge,
    required this.overlap,
    required this.diagonal,
  });

  final MastPalette palette;
  final Color? edge;
  final double overlap;
  final double diagonal;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height + overlap;
    final shape = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h - diagonal)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(shape, Paint()..color = palette.fill);

    // Scale the watermark down for shorter masts to keep it out of the header.
    canvas.save();
    canvas.clipPath(shape);
    final mh = math.min(178.0, h * 0.78);
    final mw = 233 * mh / 178;
    final ox = w - mw;
    final oy = h - mh;
    Offset pt(double fx, double fy) => Offset(ox + fx * mw, oy + fy * mh);
    final motif = Path()
      ..moveTo(pt(0, 0.13).dx, pt(0, 0.13).dy)
      ..lineTo(pt(1, 0).dx, pt(1, 0).dy)
      ..lineTo(pt(1, 1).dx, pt(1, 1).dy)
      ..lineTo(pt(0.66, 1).dx, pt(0.66, 1).dy)
      ..lineTo(pt(0.66, 0.46).dx, pt(0.66, 0.46).dy)
      ..lineTo(pt(0.36, 0.46).dx, pt(0.36, 0.46).dy)
      ..lineTo(pt(0.36, 1).dx, pt(0.36, 1).dy)
      ..lineTo(pt(0, 1).dx, pt(0, 1).dy)
      ..close();
    canvas.drawPath(motif, Paint()..color = palette.motif);

    // Shade only the last few pixels, parallel to the existing diagonal.
    if (edge case final color? when w > 0) {
      final end = Offset(w / 2, h - diagonal / 2);
      final start = end - Offset(diagonal / w, 1) * AppSpace.s26;
      final shade = ui.Gradient.linear(start, end, [
        color.withValues(alpha: 0),
        color.withValues(alpha: 0.30),
      ]);
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..shader = shade);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MastPainter old) =>
      old.palette != palette ||
      old.edge != edge ||
      old.overlap != overlap ||
      old.diagonal != diagonal;
}

/// A mast plus the card that overlaps it, as real scroll
/// content: build the [mast] with the same `overlap` so it paints that far
/// below its layout box; the card then occupies actual layout space (no
/// Stack-only height, nothing clipped or overflowing) and stays tappable.
/// Use as the first child of a scroll view with zero padding.
class AyreMastScaffold extends StatelessWidget {
  const AyreMastScaffold({
    super.key,
    required this.mast,
    this.overlapChild,
    this.maxWidth,
  });

  /// An [AyreMasthead] built with `overlap: AppShape.mastOverlap` when
  /// [overlapChild] is set.
  final Widget mast;

  /// First card, laid out directly after the mast and painted over it.
  final Widget? overlapChild;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    if (overlapChild == null) return mast;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [mast, buildOverlap(context)],
    );
  }

  /// The diagonal behind the first card scrolls with the card, so the mast
  /// never paints over the card's controls.
  Widget buildOverlap(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: AppShape.mastOverlap,
          child: CustomPaint(
            painter: _MastPainter(
              palette: context.tokens.mast,
              edge: context.tokens.isDark ? context.tokens.background : null,
              overlap: 0,
              diagonal: AppShape.tabMastDiagonal,
            ),
          ),
        ),
        SafeArea(
          top: false,
          bottom: false,
          child: ContentWidth(
            maxWidth: maxWidth,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpace.gutterOf(context)),
              child: overlapChild,
            ),
          ),
        ),
      ],
    );
  }
}

/// Header icon plate on a mast with a glass or solid fill and a ≥48 hit area.
class MastIconButton extends StatelessWidget {
  const MastIconButton({
    super.key,
    required this.child,
    required this.onTap,
    required this.semanticLabel,
    this.palette,
    this.tone = AyreMastTone.standard,
    this.filled = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String semanticLabel;
  final MastPalette? palette;
  final AyreMastTone tone;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = palette ?? tone.paletteOf(t);
    // Blend against the solid mast colour once. The watermark underneath
    // the Home bell must never show through the plate, even when disabled.
    final plateColor = filled
        ? Color.alphaBlend(p.ink.withValues(alpha: 0.16), p.fill.withAlpha(255))
        : p.glass;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: semanticLabel,
        child: PressableScale(
          shape: AppShape.field,
          focusColor: p.ink,
          onTap: onTap,
          child: SizedBox(
            width: AppSpace.minTarget,
            height: AppSpace.minTarget,
            child: Center(
              child: Container(
                width: AppShape.iconTileSize,
                height: AppShape.iconTileSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: plateColor,
                  borderRadius: AppShape.field,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: onTap == null
                        ? p.muted.withValues(alpha: 0.65)
                        : (filled ? p.muted : p.ink),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
