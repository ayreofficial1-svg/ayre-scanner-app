import 'dart:async';

import 'package:flutter/material.dart';

import '../legal/legal_content.dart' show kResearchNotice;
import '../theme/app_theme.dart';
import 'app_haptics.dart';
import 'ayre_icons.dart';
import 'busy_indicator.dart';
import 'finance_icons.dart';
import 'ayre_sheet.dart';
import 'figure.dart';
import 'pressable_scale.dart';
import 'responsive.dart';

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

/// One compact disclosure per research screen.
class ResearchDisclosure extends StatelessWidget {
  const ResearchDisclosure({super.key});

  @override
  Widget build(BuildContext context) =>
      Text(kResearchNotice, style: AppTypo.meta(context.tokens));
}

/// A section header (D-2): sentence-case, 17 sp, primary text — the real third
/// level between the page title and content. Has room for a trailing control
/// (a freshness stamp, a sort affordance).
///
/// [subtitle] is an optional one-line description shown directly under the
/// heading. Left null, the header looks exactly as it always has.
///
/// [info] is an optional plain-language explanation of what the section shows.
/// When given, a small, quiet "i" icon sits right after the heading text and
/// opens the explanation in a sheet when tapped. Left null, no icon is drawn.
class SectionLabel extends StatelessWidget {
  const SectionLabel({
    super.key,
    required this.label,
    this.trailing,
    this.subtitle,
    this.info,
    this.eyebrow = false,
    this.padding = const EdgeInsets.only(bottom: AppSpace.sectionLabelBelow),
  });

  final String label;
  final Widget? trailing;
  final String? subtitle;
  final String? info;

  /// The 12/800 tracked uppercase group label instead of the 21/800 section
  /// title.
  final bool eyebrow;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    final heading = Semantics(
      header: true,
      child: AyreText(
        eyebrow ? label.toUpperCase() : label,
        style: eyebrow ? AppTypo.label(t) : AppTypo.sectionTitle(t),
      ),
    );

    // The heading and (when present) its description share one left column,
    // so a tall trailing control such as a "See all" link sits beside the pair
    // instead of pushing the description away from its heading.
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (info == null)
          heading
        else
          // The "i" icon rides on the heading's right-hand side. It lives with
          // the heading rather than in the trailing slot so it can never crowd
          // a "See all" link that sits at the far edge of the row.
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(child: heading),
              SectionInfoButton(title: label, message: info!),
            ],
          ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpace.xxs),
          AyreText(subtitle!, style: AppTypo.subtitle(t).copyWith(fontSize: 14)),
        ],
      ],
    );

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 3, child: titleBlock),
          if (trailing != null) ...[
            const SizedBox(width: AppSpace.sm),
            // Flex rather than a bare child: a non-flex Row child gets
            // unbounded width, which breaks any trailing widget that lays out
            // its own flexible children (the segmented control, for one).
            Flexible(
              flex: 2,
              child: Align(alignment: Alignment.centerRight, child: trailing!),
            ),
          ],
        ],
      ),
    );
  }
}

/// The small "i in a circle" beside a section heading.
///
/// Deliberately quiet: a 16pt outline in the muted foreground tone, no fill,
/// no shadow. The visual stays small but the hit area is the full 48×48
/// minimum target. Tapping it opens a bottom sheet with [message] — a short,
/// everyday-language explanation of what the section shows.
class SectionInfoButton extends StatelessWidget {
  const SectionInfoButton({
    super.key,
    required this.title,
    required this.message,
    this.strongTerms = const [],
    this.onLearnMore,
  });

  /// The section's name, used as the sheet's heading and the screen-reader
  /// label.
  final String title;

  /// The explanation shown in the sheet.
  final String message;
  final List<String> strongTerms;
  final VoidCallback? onLearnMore;

  static const double _glyphSize = 20;

  void _open(BuildContext context) {
    showSectionInfo(
      context: context,
      title: title,
      message: message,
      strongTerms: strongTerms,
      onLearnMore: onLearnMore,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: 'About $title',
      onTap: () => _open(context),
      excludeSemantics: true,
      child: PressableScale(
        onTap: () => _open(context),
        borderRadius: AppRadius.control,
        scale: 0.92,
        child: SizedBox(
          width: AppSpace.minTarget,
          height: AppSpace.minTarget,
          child: Center(
            child: FinanceIcon(
              FinanceGlyph.info,
              size: _glyphSize,
              color: t.foregroundMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Dismiss before navigating, including when the lesson is on another tab.
Future<void> showSectionInfo({
  required BuildContext context,
  required String title,
  required String message,
  List<String> strongTerms = const [],
  VoidCallback? onLearnMore,
  String actionLabel = 'Learn more',
}) async {
  final follow = await showAyreSheet<bool>(
    context: context,
    builder: (_) => _SectionInfoSheet(
      title: title,
      message: message,
      strongTerms: strongTerms,
      actionLabel: onLearnMore == null ? null : actionLabel,
    ),
  );
  if (follow == true && context.mounted) onLearnMore?.call();
}

class _SectionInfoSheet extends StatelessWidget {
  const _SectionInfoSheet({
    required this.title,
    required this.message,
    required this.strongTerms,
    this.actionLabel,
  });

  final String title;
  final String message;
  final List<String> strongTerms;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final linked = actionLabel != null;
    final paragraphs = message.split('\n\n');

    Widget paragraph(int index, String text) {
      final term = index < strongTerms.length ? strongTerms[index] : '';
      final start = text.indexOf(term);
      if (term.isEmpty || start < 0) {
        return AyreText(text, style: AppTypo.reading(t));
      }
      return Text.rich(
        TextSpan(
          style: AppTypo.reading(t),
          children: [
            TextSpan(text: text.substring(0, start)),
            TextSpan(
              text: term,
              style: AppTypo.reading(t).copyWith(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: text.substring(start + term.length)),
          ],
        ),
      );
    }

    return AyreSheet(
      title: linked ? null : title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (linked) ...[
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: AyreText(title, style: AppTypo.sectionTitle(t)),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: AyreIcon(AyreGlyph.close, color: t.foregroundMuted),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xs),
          ],
          if (paragraphs.length == 1)
            AyreText(message, style: AppTypo.reading(t))
          else
            for (final (index, text) in paragraphs.indexed) ...[
              if (index > 0) const SizedBox(height: AppSpace.sm),
              paragraph(index, text),
            ],
          SizedBox(height: linked ? AppSpace.md : AppSpace.xl),
          AyreButton(
            label: actionLabel ?? 'Got it',
            glyph: linked ? AyreGlyph.forward : null,
            onPressed: () => Navigator.of(context).pop(linked),
          ),
        ],
      ),
    );
  }
}

/// Wraps a trailing widget so it shrinks instead of overflowing.
///
/// A non-flexible child of a [Row] is laid out with unbounded width, so a chip
/// or stamp on the end of a header row will happily report a width larger than
/// the row and push the row into overflow. Giving it a flex slot bounds it, and
/// the [FittedBox] scales it down rather than clipping — which matters at large
/// accessibility text scales, where a caps chip label is wider than it looks.
class ShrinkTrailing extends StatelessWidget {
  const ShrinkTrailing({super.key, required this.child, this.flex = 2});

  final Widget child;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      flex: flex,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: child,
      ),
    );
  }
}

class HairlineDivider extends StatelessWidget {
  const HairlineDivider({super.key, this.indent = 0, this.endIndent = 0});

  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: indent,
      endIndent: endIndent,
      color: context.tokens.hairline,
    );
  }
}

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
    const travel = AppShape.switchWidth -
        2 * AppShape.switchInset -
        AppShape.switchThumb;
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
                        borderRadius: BorderRadius.circular(
                          AppRadius.chip + 3,
                        ),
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
  const AyreSegment({required this.value, required this.label, this.glyph});

  final T value;
  final String label;
  final AyreGlyph? glyph;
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
        color: t.optionTrack,
        borderRadius: AppShape.field,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth = constraints.maxWidth / options.length;
          final fitsInRow = segments.every(
            (segment) =>
                singleLineTextWidth(context, segment.label, labelStyle) +
                    2 * AppSpace.sm <=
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
            horizontal: AppSpace.sm,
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
                if (segment.glyph != null && !compact) ...[
                  AyreIcon(segment.glyph!, size: 16, color: fg),
                  const SizedBox(height: AppSpace.xs),
                ],
                AyreText(
                  segment.label,
                  style: labelStyle(context, selected: selected, color: fg),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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

/// A grouped-list row shared by Profile, Settings and Support, so every list in
/// the app uses one row grammar and one disclosure convention: a chevron where
/// the row navigates, a switch where it toggles.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.glyph,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.danger = false,
    this.enabled = true,
    this.toggled,
    this.status,
    this.titleColor,
    this.externalLink = false,
    this.error,
  });

  final AyreGlyph glyph;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool danger;
  final bool enabled;
  final bool? toggled;
  final String? status;
  final Color? titleColor;
  final bool externalLink;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tone = !enabled
        ? t.textDisabled
        : danger
        ? t.negativeText
        : t.textPrimary;
    final titleStyle = externalLink
        ? AppTypo.rowLabel(t, color: enabled ? t.link : t.textDisabled)
              .copyWith(decoration: TextDecoration.underline)
        : AppTypo.rowLabel(t, color: titleColor ?? tone);
    final accessory =
        trailing ??
        (externalLink
            ? AyreIcon(
                AyreGlyph.external,
                color: enabled ? t.link : t.textDisabled,
              )
            : null);
    final description = error ?? subtitle;
    final accessoryWidth = switch (accessory) {
      AyreChip chip => chip.singleLineWidth(context),
      Text(data: final text?, :final style) ||
      AyreText(data: final text, :final style) => singleLineTextWidth(
        context,
        text,
        style ?? const TextStyle(),
      ),
      _ => null,
    };
    final showChevron = onTap != null && (accessory == null || status != null);

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpace.gutterOf(context),
          vertical: AppSpace.hairlineRowPadding,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tight = constraints.maxWidth < 320 &&
                MediaQuery.textScalerOf(context).scale(15) > 22;
            final iconGap = tight ? AppSpace.s8 : AppSpace.s13;
            final chevronGap = tight ? AppSpace.xxs : AppSpace.s8;
            final available =
                constraints.maxWidth -
                AppShape.iconTileSize -
                iconGap -
                (showChevron ? chevronGap + 18 : 0);
            final stackAccessory =
                accessoryWidth != null &&
                singleLineTextWidth(context, title, titleStyle) +
                        AppSpace.s8 +
                        accessoryWidth >
                    available;
            return Row(
              children: [
                Container(
                  width: AppShape.iconTileSize,
                  height: AppShape.iconTileSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: danger ? t.negativeSoft : t.surfaceRaised,
                    borderRadius: AppShape.field,
                  ),
                  child: AyreIcon(glyph, size: 22, color: tone),
                ),
                SizedBox(width: iconGap),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AyreText(title, style: titleStyle),
                      if (description != null) ...[
                        const SizedBox(height: AppSpace.xxs),
                        AyreText(
                          description,
                          style: AppTypo.body(
                            t,
                            color: error == null
                                ? t.foregroundMuted
                                : t.negativeText,
                          ),
                        ),
                      ],
                      if (stackAccessory && accessory != null) ...[
                        const SizedBox(height: AppSpace.xxs),
                        accessory,
                      ],
                    ],
                  ),
                ),
                if (accessory != null && !stackAccessory) ...[
                  const SizedBox(width: AppSpace.s8),
                  if (toggled != null || accessory is AyreIcon)
                    accessory
                  else if (accessoryWidth != null)
                    SizedBox(width: accessoryWidth, child: accessory)
                  else
                    Flexible(child: accessory),
                ],
                if (showChevron) ...[
                  SizedBox(width: chevronGap),
                  AyreIcon(
                    AyreGlyph.forward,
                    size: 18,
                    color: t.foregroundMuted,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );

    if (onTap == null && enabled && toggled == null) return row;

    final action = enabled ? onTap : null;

    return Semantics(
      button: toggled == null && !externalLink,
      link: externalLink,
      liveRegion: error != null,
      enabled: enabled,
      toggled: toggled,
      onTap: action,
      label: [title, ?description, ?status].join(', '),
      excludeSemantics: true,
      child: action == null
          ? row
          : PressableScaleRow(onTap: action, child: row),
    );
  }
}

/// A borderless group of options shared by Profile and Settings.
class RowGroup extends StatelessWidget {
  const RowGroup({
    super.key,
    required this.children,
    this.color,
    this.indent,
    this.notch = false,
  });

  final List<Widget> children;
  final Color? color;
  final bool notch;

  /// Long-form content such as FAQ answers can opt into inset dividers.
  final double? indent;

  @override
  Widget build(BuildContext context) {
    return AyreCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      radius: AppRadius.control,
      borderColor: AppTheme.transparent,
      notch: notch,
      clip: true,
      color: color,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0 && indent != null) HairlineDivider(indent: indent!),
            children[i],
          ],
        ],
      ),
    );
  }
}

// ─── Signal strength ───────────────────────────────────────────────────────

/// Filled/unfilled bars — deliberately not a dial. Heights step at the Spec's
/// own 40/55/70/85/100% band (§11.6) rather than the previous formula-derived
/// curve — with the default `of: 4` this plan inherited from v3, the last
/// four of those five steps are used (55/70/85/100%) so the tallest bar still
/// reads as "full". Retinted to the caller's direction color (gain/loss) by
/// default via [color]; falls back to the brand accent only when no direction
/// applies.
class SignalStrength extends StatelessWidget {
  const SignalStrength({
    super.key,
    required this.level,
    this.of = 4,
    this.color,
    this.height = 14,
  });

  /// 0..[of]
  final int level;
  final int of;
  final Color? color;
  final double height;

  /// The Spec's exact bar-height percentages (§11.6), tallest last.
  static const List<double> _heightSteps = [0.40, 0.55, 0.70, 0.85, 1.00];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tone = color ?? t.accentInk;
    // Sample the last `of` steps of the Spec's 5-step band so a smaller bar
    // count still ends on "full height" rather than re-deriving a new curve.
    final steps = _heightSteps.sublist(
      (_heightSteps.length - of).clamp(0, _heightSteps.length),
    );
    return Semantics(
      label: 'Recommendation strength $level of $of',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < of; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Container(
              width: 3,
              height: height * (i < steps.length ? steps[i] : 1.0),
              decoration: BoxDecoration(
                color: i < level ? tone : Color.lerp(t.hairline, t.fieldBorder, .42),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A thin progress rule using the same colour as the progress ring.
class ProgressRule extends StatelessWidget {
  const ProgressRule({
    super.key,
    required this.value,
    this.height = 3,
    this.color,
  });

  /// 0..1
  final double value;
  final double height;

  /// Optional custom progress ink.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: t.surfaceRaised,
        valueColor: AlwaysStoppedAnimation(color ?? t.progress),
      ),
    );
  }
}

// ─── Skeletons ─────────────────────────────────────────────────────────────

/// Show the layout immediately. Fast responses skip motion entirely, and a
/// slow connection gets two quiet pulses before settling back to static.
class SkeletonGroup extends StatefulWidget {
  const SkeletonGroup({super.key, required this.child});
  final Widget child;

  @override
  State<SkeletonGroup> createState() => _SkeletonGroupState();
}

class _SkeletonGroupState extends State<SkeletonGroup>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );
  Timer? _delay;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _delay?.cancel();
      _started = true;
      if (_motion.isAnimating) _motion.value = 0;
    } else if (!_started) {
      _started = true;
      _delay = Timer(const Duration(milliseconds: 320), () {
        _motion.repeat(reverse: true, count: 4);
      });
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: _SkeletonMotion(
      motion: _motion,
      child: widget.child,
    ),
  );
}

class _SkeletonMotion extends InheritedWidget {
  const _SkeletonMotion({required this.motion, required super.child});
  final Animation<double>? motion;

  @override
  bool updateShouldNotify(_SkeletonMotion oldWidget) => motion != oldWidget.motion;
}

/// Standalone placeholders stay still. Grouped bars share one timeline.
class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({
    super.key,
    this.width,
    this.height = 12,
    this.radius = AppRadius.chip,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return CustomPaint(
      painter: _SkeletonPainter(
        motion: context.dependOnInheritedWidgetOfExactType<_SkeletonMotion>()?.motion,
        base: t.skeleton,
        highlight: Color.lerp(t.skeleton, t.surfaceOverlay, 0.58)!,
        radius: radius,
      ),
      child: SizedBox(width: width ?? double.infinity, height: height),
    );
  }
}

/// A solid fill avoids allocating a gradient shader per bar on each frame.
class _SkeletonPainter extends CustomPainter {
  _SkeletonPainter({
    required this.motion,
    required this.base,
    required this.highlight,
    required this.radius,
  }) : super(repaint: motion);

  final Animation<double>? motion;
  final Color base;
  final Color highlight;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final progress = motion?.value ?? 0;
    final paint = Paint()
      ..color = progress == 0
          ? base
          : Color.lerp(base, highlight, AppMotion.easeInOut.transform(progress))!;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint);
  }

  @override
  bool shouldRepaint(_SkeletonPainter old) =>
      old.motion != motion ||
      old.base != base ||
      old.highlight != highlight ||
      old.radius != radius;
}

/// A skeleton list row. [tile] adds the leading
/// instrument-tile block for lists whose rows lead with an
/// `AyreInstrumentTile`, so the loaded list doesn't shift sideways.
class SkeletonTickerRow extends StatelessWidget {
  const SkeletonTickerRow({super.key, this.dense = false, this.tile = false});

  final bool dense;
  final bool tile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpace.s21,
        vertical: dense ? AppSpace.sm : AppSpace.row,
      ),
      child: Row(
        children: [
          if (tile) ...const [
            SkeletonBlock(width: 44, height: 44, radius: AppRadius.iconTile),
            SizedBox(width: AppSpace.s13),
          ],
          const Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBlock(width: 74, height: 11),
                SizedBox(height: 5),
                SkeletonBlock(width: 118, height: 9),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: const [
              SkeletonBlock(width: 66, height: 11),
              SizedBox(height: 5),
              SkeletonBlock(width: 44, height: 9),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Entrance ──────────────────────────────────────────────────────────────

/// A short rise and fade, staggered across the first few cards on a screen.
/// Plays once per screen visit.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.index = 0,
    this.animate = true,
    this.offset = const Offset(0, AppMotion.entranceRise),
  });

  final Widget child;
  final int index;
  final bool animate;
  final Offset offset;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  late final Animation<double> _progress;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.animate ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _finish();
    } else if (!_started) {
      _start();
    }
  }

  @override
  void didUpdateWidget(Entrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.animate && oldWidget.animate) _finish();
  }

  void _finish() {
    _started = true;
    if (_controller?.isAnimating == true) _controller!.value = 1;
  }

  void _start() {
    _started = true;
    // Keep the stagger inside the ticker so interruption and offstage
    // handling apply to the entire entrance, including its initial delay.
    final delay = AppMotion.entranceStagger * widget.index.clamp(0, 2);
    final total = AppMotion.cardEntrance + delay;
    final controller = AnimationController(vsync: this, duration: total);
    _progress = controller.drive(
      CurveTween(
        curve: Interval(
          delay.inMicroseconds / total.inMicroseconds,
          1,
          curve: AppMotion.ease,
        ),
      ),
    );
    _controller = controller..forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return widget.child;
    return FadeTransition(
      opacity: _progress,
      child: AnimatedBuilder(
        animation: _progress,
        child: widget.child,
        builder: (_, child) => Transform.translate(
          offset: widget.offset * (1 - _progress.value),
          child: child,
        ),
      ),
    );
  }
}

/// Constrains scrollable content to a centred column once the viewport is wider
/// than a comfortable reading measure.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth});

  final Widget child;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? AppBreakpoints.contentMaxWidth,
        ),
        child: child,
      ),
    );
  }
}

// ─── Filter chip ───────────────────────────────────────────────────────────

/// A selectable filter chip (Spec §11.2, used by §13.2's Signals board).
///
/// Added in Phase 5, and deliberately a **third** chip-family component rather
/// than a flag on an existing one. The three do genuinely different jobs and
/// conflating them produces nonsense:
///
/// * [AyreChip] reports a **state** the user cannot change — LIVE, CLOSED, a
///   tier. A "selected" LIVE chip means nothing.
/// * [TagPill] labels a **piece of content** — an article's category. It never
///   pulses, animates, or responds to touch.
/// * This carries a **choice the user makes**, so it is the only one of the
///   three that is tappable, has a selected state, and needs a 44pt target.
///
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
