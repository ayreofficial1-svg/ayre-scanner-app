import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/feedback/busy_indicator.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

// ─── Buttons ───────────────────────────────────────────────────────────────

enum AyreButtonKind { primary, outline, danger, destructive }

/// The shared button: 55 minimum height, 13px control corners,
/// 15/800 label. Primary is a solid brand fill with `onAccent` content;
/// outline uses a 1.5px edge with ink content; danger is a transparent
/// button with `negativeText` content and a negative edge. Never saffron.
class AyreButton extends StatelessWidget {
  const AyreButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AyreButtonKind.primary,
    this.glyph,
    this.busy = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AyreButtonKind kind;
  final AyreGlyph? glyph;
  final bool busy;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = onPressed != null && !busy;
    final outlined = kind == AyreButtonKind.outline || kind == AyreButtonKind.danger;
    final darkOutline = kind == AyreButtonKind.outline &&
        Theme.of(context).brightness == Brightness.dark;

    final (Color bg, Color fg, Color edge) = !enabled
        ? (t.surfaceRaised, t.textDisabled, t.surfaceRaised)
        : switch (kind) {
            AyreButtonKind.primary => (t.accent, t.onAccent, t.accent),
            AyreButtonKind.outline => (
              AppTheme.transparent,
              t.textPrimary,
              darkOutline ? t.fieldBorder : t.textPrimary,
            ),
            AyreButtonKind.danger => (
              AppTheme.transparent,
              t.negativeText,
              t.negative.withValues(alpha: 0.6),
            ),
            AyreButtonKind.destructive =>
              t.isDark
                  ? (t.negativeSoft, t.negativeText, t.negativeText)
                  : (t.negative, t.onAccent, t.negative),
          };

    return Semantics(
      label: busy ? '$label, in progress' : label,
      liveRegion: busy,
      enabled: enabled,
      button: true,
      onTap: enabled ? onPressed : null,
      excludeSemantics: true,
      child: PressableScale(
        onTap: enabled ? onPressed : null,
        shape: AppShape.button,
        scale: 0.985,
        focusColor: !enabled
            ? null
            : outlined || (kind == AyreButtonKind.destructive && t.isDark)
            ? t.focusRing
            : fg,
        child: Container(
          width: expand ? double.infinity : null,
          constraints: const BoxConstraints(
            minHeight: AppShape.controlHeight,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpace.gutterOf(context),
            vertical: AppSpace.s13,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppShape.button,
            border: Border.all(color: edge, width: outlined ? 1.5 : 1),
          ),
          child: AyreActionContent(
            busy: busy,
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (glyph != null) ...[
                  AyreIcon(glyph!, size: 18, color: fg),
                  const SizedBox(width: AppSpace.sm),
                ],
                Flexible(
                  child: AyreText(
                    label,
                    style: AppTypo.button(t, color: fg),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A one-time cue for a new result. Its label is readable on the first frame.
class AyreFeedbackIcon extends StatelessWidget {
  const AyreFeedbackIcon({super.key, required this.child, this.animate = true});

  final Widget child;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    if (!animate || MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: .78, end: 1),
      curve: AppMotion.ease,
      duration: AppMotion.controlChange,
      builder: (_, scale, icon) => Transform.scale(scale: scale, child: icon),
      child: child,
    );
  }
}

/// The same selection cue on both plan pickers. The outer ring stays put
/// while the check and its contrasting fill arrive together.
class AyreSelectionMark extends StatelessWidget {
  const AyreSelectionMark({
    super.key,
    required this.selected,
    this.inactiveBorder,
  });

  final bool selected;
  final Color? inactiveBorder;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizedBox.square(
      dimension: 22,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? t.accent : inactiveBorder ?? t.foregroundMuted,
            width: 1.5,
          ),
        ),
        child: AnimatedScale(
          scale: selected ? 1 : 0,
          curve: AppMotion.ease,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.buttonPress,
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: t.accent),
            child: Center(
              child: AyreIcon(AyreGlyph.check, size: 14, color: t.onAccent),
            ),
          ),
        ),
      ),
    );
  }
}
