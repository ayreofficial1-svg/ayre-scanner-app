import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

// ─── Status chips ──────────────────────────────────────────────────────────

enum ChipTone {
  neutral,
  attention,
  brand,

  /// Positive / verified: success fill, positive text.
  success,

  /// Negative outcome: tinted red fill, negative text.
  negative,

  /// New items use saffron text on a soft saffron fill.
  badge,
}

/// Small, flat, caps chip for states like NEW or a verification status.
/// Neutral/attention (muted gold) carries warnings; the brand accent carries
/// identity tags (tiers, badges).
class AyreChip extends StatelessWidget {
  const AyreChip({
    super.key,
    required this.label,
    this.tone = ChipTone.neutral,
    this.glyph,
    this.dot = false,
  });

  final String label;
  final ChipTone tone;
  final AyreGlyph? glyph;
  final bool dot;

  static const double _horizontalPadding = 10;
  static const double _dotSize = 6;
  static const double _glyphSize = 12;

  double singleLineWidth(BuildContext context) =>
      2 * _horizontalPadding +
      (dot
          ? _dotSize + AppSpace.xs
          : (glyph != null ? _glyphSize + AppSpace.xs : 0)) +
      singleLineTextWidth(
        context,
        label.toUpperCase(),
        AppTypo.chip(context.tokens),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (Color fg, Color bg) = switch (tone) {
      ChipTone.neutral => (t.foregroundMuted, t.optionTrack),
      ChipTone.attention => (t.neutralText, t.neutralSoft),
      ChipTone.brand => (t.accentInk, t.accentSoft),
      ChipTone.success => (t.positiveText, t.positiveSoft),
      ChipTone.negative => (t.negativeText, t.negativeSoft),
      ChipTone.badge => (t.highlightText, t.highlightSoft),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: _horizontalPadding,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            DecoratedBox(
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: _dotSize),
            ),
            const SizedBox(width: AppSpace.xs),
          ] else if (glyph != null) ...[
            AyreIcon(glyph!, size: _glyphSize, color: fg),
            const SizedBox(width: AppSpace.xs),
          ],
          // Status words wrap, never truncate (D-1 floor: chips are 11 sp).
          Flexible(
            child: AyreText(label.toUpperCase(), style: AppTypo.chip(t, color: fg)),
          ),
        ],
      ),
    );
  }
}

// ─── Tag pill ──────────────────────────────────────────────────────────────

/// A small, neutral, non-market informational tag — the category label on an
/// Insights note, a topic marker. Distinct from [AyreChip]: chips carry a
/// state (LIVE, CLOSED, a tier), tags label a piece of content and never
/// pulse, animate, or carry a glyph. Extracted in Phase 1 per plan §6 as a
/// **new** shared component: the insight notes' `note.category` label was
/// previously rendered as a bare uppercase [Text] with no pill/fill at all,
/// not an inlined variant of this widget — nothing is retired by adding this.
/// Rewiring that call site onto [TagPill] was left for a later phase.
class TagPill extends StatelessWidget {
  const TagPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: t.optionTrack,
        borderRadius: AppShape.field,
      ),
      child: AyreText(
        label.toUpperCase(),
        style: AppTypo.chip(t, color: t.foregroundMuted),
      ),
    );
  }
}
