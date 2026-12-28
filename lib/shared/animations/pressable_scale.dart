import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Press feedback for every tappable surface: a subtle scale with no overshoot
/// (suppressed under reduce-motion), a visible keyboard focus ring in
/// `accentInk`, and a hover tint that only a pointer device can produce.
///
/// Hover shifts the background tint only and never scales, because a cursor
/// passing over a card is not a press.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = AppRadius.control,
    this.shape,
    this.scale = 0.99,
    this.hoverTint = true,
    this.focusColor,
    this.insetFocusRing = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;

  /// An explicit (e.g. asymmetric) silhouette; overrides [borderRadius].
  final BorderRadius? shape;
  final double scale;
  final bool hoverTint;
  final Color? focusColor;

  /// Leave the selection border visible around the keyboard focus ring.
  final bool insetFocusRing;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale>
    with SingleTickerProviderStateMixin {
  late final _amount = AnimationController(vsync: this);
  bool _reduced = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced && _amount.isAnimating) _amount.value = _pressed ? 1 : 0;
  }

  @override
  void didUpdateWidget(PressableScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onTap == null && oldWidget.onTap != null) {
      _pressed = false;
      _amount.value = 0;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    _pressed = value;
    if (_reduced) {
      _amount.value = value ? 1 : 0;
      return;
    }
    _amount.animateTo(
      value ? 1 : 0,
      duration: value ? AppMotion.pressIn : AppMotion.buttonPress,
      curve: AppMotion.ease,
    );
  }

  void _activate() {
    // InkWell can resolve down and up in the same frame, particularly in
    // a scrollable. Give committed short taps a visible release as well.
    // Canceled drags never enter this path. Never delay the action.
    if (!_reduced && _amount.value < 0.55) {
      _amount.value = 0.55;
      _amount.animateTo(0, duration: AppMotion.buttonPress, curve: AppMotion.ease);
    }
    widget.onTap?.call();
  }

  void _setFocused(bool value) {
    if (_focused == value) return;
    setState(() => _focused = value);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final radius = widget.shape ?? BorderRadius.circular(widget.borderRadius);
    final enabled = widget.onTap != null;

    // The ring only shows for keyboard / switch-access focus, never after a
    // touch or mouse press.
    final showRing =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    final ink = widget.focusColor ?? t.accentInk;
    return AnimatedBuilder(
      animation: _amount,
      builder: (context, child) {
        final amount = _amount.value;
        // One timeline for tint and travel. The hit region stays full size.
        return Transform.scale(
          scale: _reduced ? 1 : 1 - (1 - widget.scale) * amount,
          transformHitTests: false,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: radius,
              color: amount > 0 ? ink.withValues(alpha: 0.10 * amount) : null,
              border: showRing
                  ? Border.all(
                      color: widget.focusColor ?? t.focusRing,
                      width: 2,
                      // With a 2px stroke, -4 places its outer edge 3px in.
                      strokeAlign: widget.insetFocusRing
                          ? -4
                          : BorderSide.strokeAlignInside,
                    )
                  : null,
            ),
            child: child,
          ),
        );
      },
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: enabled ? _activate : null,
          onHighlightChanged: enabled ? _setPressed : null,
          onFocusChange: _setFocused,
          borderRadius: radius,
          hoverColor: widget.hoverTint
              ? ink.withValues(alpha: 0.06)
              : AppTheme.transparent,
          focusColor: ink.withValues(alpha: 0.08),
          splashColor: AppTheme.transparent,
          highlightColor: AppTheme.transparent,
          child: widget.child,
        ),
      ),
    );
  }
}

/// A row-shaped tap target with press feedback and no rounded clip of its own,
/// so it sits flush inside a [RowGroup] or a card.
///
/// Moved here in Phase 5 from `learn_tab.dart`, where it was a public class
/// living inside a screen file. Signals' compact list needs the same
/// behaviour, and the alternative — importing a screen to reach a widget —
/// is the kind of dependency that turns a screen rebuild into a cascade.
/// Deliberately not [PressableScale]: that one scales and clips to a radius,
/// which pulls a row visibly away from the hairline dividers above and below
/// it. A row presses by tinting, not by shrinking.
class PressableScaleRow extends StatefulWidget {
  const PressableScaleRow({
    super.key,
    required this.child,
    required this.onTap,
  });

  final Widget child;
  final VoidCallback onTap;

  @override
  State<PressableScaleRow> createState() => _PressableScaleRowState();
}

class _PressableScaleRowState extends State<PressableScaleRow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final showRing =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: showRing ? Border.all(color: t.focusRing, width: 2) : null,
      ),
      child: Material(
        color: AppTheme.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (v) {
            if (_focused != v) setState(() => _focused = v);
          },
          focusColor: t.accent.withValues(alpha: 0.08),
          hoverColor: t.accent.withValues(alpha: 0.05),
          splashColor: t.accent.withValues(alpha: 0.06),
          highlightColor: t.accentInk.withValues(alpha: 0.09),
          child: widget.child,
        ),
      ),
    );
  }
}
