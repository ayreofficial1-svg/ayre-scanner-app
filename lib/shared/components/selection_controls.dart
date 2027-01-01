import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

// ─── Switch ────────────────────────────────────────────────────────────────

/// The reference switch: 44×26 track (radius 13), 20 thumb, 3 inset. "On" is
/// the brand accent, deliberately never [positive]. The thumb glides on the
/// shared control easing; the visual track stays 44×26
/// while the interactive area is the full 48 minimum target.
class AyreSwitch extends StatefulWidget {
  const AyreSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  State<AyreSwitch> createState() => _AyreSwitchState();
}

class _AyreSwitchState extends State<AyreSwitch> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = widget.onChanged != null;
    final value = widget.value;
    final reduced = MediaQuery.disableAnimationsOf(context);
    const travel =
        AppShape.switchWidth - 2 * AppShape.switchInset - AppShape.switchThumb;
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final on = enabled && value;

    return Semantics(
      label: widget.semanticLabel,
      toggled: value,
      enabled: enabled,
      onTap: enabled ? () => widget.onChanged!(!value) : null,
      child: FocusableActionDetector(
        enabled: enabled,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onChanged?.call(!value);
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: enabled ? () => widget.onChanged!(!value) : null,
          child: SizedBox(
            width: AppShape.switchWidth + 8,
            height: AppSpace.minTarget,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(AppShape.switchInset),
                foregroundDecoration: _focused
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.chip + 3),
                        border: Border.all(color: t.focusRing, width: 2),
                      )
                    : null,
                // Resolve the contrasting pair immediately. Translate the
                // thumb in paint without laying out the track every frame.
                child: Container(
                  width: AppShape.switchWidth,
                  height: AppShape.switchHeight,
                  padding: const EdgeInsets.all(AppShape.switchInset),
                  alignment: AlignmentDirectional.centerStart,
                  decoration: BoxDecoration(
                    color: on ? t.switchTrack : t.switchOffTrack,
                    border: Border.all(
                      color: on ? t.switchTrack : t.fieldBorder,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: AnimatedSlide(
                    key: ValueKey((direction, reduced)),
                    offset: Offset(
                      value ? direction * travel / AppShape.switchThumb : 0,
                      0,
                    ),
                    duration: reduced ? Duration.zero : AppMotion.buttonPress,
                    curve: AppMotion.ease,
                    child: Container(
                      width: AppShape.switchThumb,
                      height: AppShape.switchThumb,
                      decoration: BoxDecoration(
                        color: !enabled
                            ? t.textDisabled
                            : (on ? t.switchThumb : t.foregroundMuted),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Segmented control ─────────────────────────────────────────────────────

FontWeight _choiceWeight(BuildContext context, {required bool selected}) =>
    selected && Theme.of(context).brightness == Brightness.dark
    ? FontWeight.w800
    : FontWeight.w700;

class AyreSegment<T> {
  const AyreSegment({
    required this.value,
    required this.label,
    this.glyph,
    this.preview,
  }) : assert(glyph == null || preview == null);

  final T value;
  final String label;
  final AyreGlyph? glyph;

  /// An optional visual example. The label remains the accessible name.
  final Widget? preview;
}

/// One shared segmented control, used for the appearance selector and similar
/// choices — not a bespoke control per screen.
class AyreSegmented<T> extends StatelessWidget {
  const AyreSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.compact = false,
  });

  final List<AyreSegment<T>> segments;
  final T value;
  final ValueChanged<T>? onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Reserve the selected weight for every option so changing the choice
    // cannot change whether the labels fit in a row.
    final labelStyle = _Segment.labelStyle(context, selected: true);
    final change = onChanged;
    final options = [
      for (final segment in segments)
        _Segment(
          segment: segment,
          selected: segment.value == value,
          compact: compact,
          onTap: change == null
              ? null
              : () {
                  if (segment.value == value) return;
                  AppHaptics.selection(context);
                  change(segment.value);
                },
        ),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpace.xxs),
      decoration: BoxDecoration(
        color: t.accentSoft,
        borderRadius: AppShape.field,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth = constraints.maxWidth / options.length;
          final fitsInRow = segments.every(
            (segment) =>
                singleLineTextWidth(context, segment.label, labelStyle) +
                    (compact && segment.glyph != null
                        ? 2 * AppSpace.xs + 18 + AppSpace.xxs
                        : 2 * AppSpace.sm) <=
                slotWidth,
          );
          if (!fitsInRow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: options,
            );
          }
          return Row(
            children: [for (final option in options) Expanded(child: option)],
          );
        },
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final AyreSegment<T> segment;
  final bool selected;
  final bool compact;
  final VoidCallback? onTap;

  static TextStyle labelStyle(
    BuildContext context, {
    required bool selected,
    Color? color,
  }) => AppTypo.ui(
    fontSize: AppTextScale.hint,
    fontWeight: _choiceWeight(context, selected: selected),
    color: color,
    height: 1.2,
  );

  // Keep the label and fill paired as the active choice settles.
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = selected ? t.onAccent : t.foregroundMuted;
    final inlineIcon = compact && segment.glyph != null;
    final label = AyreText(
      segment.label,
      style: labelStyle(context, selected: selected, color: fg),
      textAlign: TextAlign.center,
    );

    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: segment.label,
      onTap: onTap,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      child: PressableScale(
        onTap: onTap,
        shape: AppShape.segmentSelected,
        focusColor: selected ? fg : null,
        child: Container(
          // 48 pt hit height in both sizes (Spec §9.5); the label wraps
          // rather than shrinking (D-9).
          constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            vertical: compact ? AppSpace.xs : 10,
            horizontal: inlineIcon ? AppSpace.xs : AppSpace.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? t.accent : AppTheme.transparent,
            borderRadius: AppShape.segmentSelected,
          ),
          child: AnimatedScale(
            scale: selected ? 1 : 0.98,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.controlChange,
            curve: AppMotion.ease,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!compact && segment.preview != null) ...[
                  DefaultTextStyle.merge(
                    style: TextStyle(color: fg),
                    child: segment.preview!,
                  ),
                  const SizedBox(height: AppSpace.xxs),
                ] else if (segment.glyph != null && !compact) ...[
                  AyreIcon(segment.glyph!, size: 18, color: fg),
                  const SizedBox(height: AppSpace.xxs),
                ],
                if (inlineIcon)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AyreIcon(segment.glyph!, size: 18, color: fg),
                      const SizedBox(width: AppSpace.xxs),
                      Flexible(child: label),
                    ],
                  )
                else
                  label,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Filter chip ───────────────────────────────────────────────────────────

/// A selectable filter chip with a 44pt touch target.
/// A check mark identifies the selected filter even in grayscale.
class AyreFilterChip extends StatelessWidget {
  const AyreFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// An optional match count. Rendered through [Figure] like every other
  /// number in the app rather than interpolated into the label string.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = selected ? t.onAccent : t.foregroundMuted;
    void choose() {
      if (!selected) AppHaptics.selection(context);
      onTap();
    }

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      value: count?.toString(),
      onTap: choose,
      excludeSemantics: true,
      child: PressableScale(
        onTap: choose,
        shape: AppShape.field,
        focusColor: selected ? fg : null,
        child: Container(
          // 48 pt minimum hit height (Phase 3); grows with text scale.
          constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.sm,
            vertical: AppSpace.xxs,
          ),
          decoration: BoxDecoration(
            color: selected ? t.accent : t.optionTrack,
            borderRadius: AppShape.field,
          ),
          // Keep the chip's footprint fixed. A Wrap must not move another
          // option under the finger. Centre the label until the check enters.
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: selected ? 1 : 0),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.buttonPress,
            curve: AppMotion.ease,
            builder: (context, amount, label) {
              final rtl = Directionality.of(context) == TextDirection.rtl;
              return Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [
                  Transform.translate(
                    offset: Offset((rtl ? -10 : 10) * amount, 0),
                    child: label,
                  ),
                  if (amount > 0)
                    Transform.scale(
                      scale: amount,
                      child: AyreIcon(AyreGlyph.check, size: 14, color: fg),
                    ),
                ],
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: AyreText(
                      label,
                      style: AppTypo.ui(
                        fontSize: AppTextScale.body,
                        fontWeight: _choiceWeight(context, selected: true),
                        color: fg,
                      ),
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: AppSpace.xs),
                    Figure.static(
                      '$count',
                      fontSize: AppTextScale.hint,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
