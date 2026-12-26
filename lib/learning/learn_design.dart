import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart' show ContentWidth;
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_page_header.dart';
import '../widgets/responsive.dart';
import 'lab_memory.dart';
import 'lesson_stage.dart' show AyreSlider, LessonStage;

/// Use the same typography, surfaces and mast colours as the product tabs.
@immutable
class LearnColors {
  LearnColors.of(BuildContext context)
    : dark = Theme.of(context).brightness == Brightness.dark,
      _tokens = context.tokens;

  final bool dark;
  final AppThemeTokens _tokens;

  // Painters can share cached drawing commands until the theme actually
  // changes, including each interpolated palette during a theme transition.
  @override
  bool operator ==(Object other) =>
      other is LearnColors && other._tokens == _tokens && other.dark == dark;

  @override
  int get hashCode => Object.hash(_tokens, dark);

  Color get gain => _tokens.positiveText;
  Color get loss => _tokens.negativeText;
  Color get lossSoft => _tokens.negativeSoft;
  Color get paper => _tokens.background;
  Color get surface => _tokens.surface;
  Color get ink => _tokens.textPrimary;
  Color get muted => _tokens.foregroundMuted;
  Color get line => _tokens.hairline;
  Color get fieldBorder => _tokens.fieldBorder;
  Color get focusRing => _tokens.focusRing;
  Color get raised => _tokens.surfaceRaised;
  Color get sunken => _tokens.surfaceSunken;
  Color get track => _tokens.optionTrack;
  Color get sheetOption => _tokens.sheetOption;
  Color get sage => _tokens.accentSoft;
  Color get forest => _tokens.accentInk;
  Color get accent => _tokens.accent;
  Color get onAccent => _tokens.onAccent;
  Color get progress => _tokens.progress;
  Color get link => _tokens.link;
  Color get gold => dark ? _tokens.highlight : _tokens.highlightText;

  WidgetStateProperty<BorderSide> optionFocus({bool selected = false}) =>
      _tokens.optionFocus(selected: selected);

  // Let small accents in the artwork carry colour on dark chapter tiles.
  Color chapterInk(String subject) => switch (subject) {
    _ when dark => ink,
    'risk' || 'safety' => _tokens.neutralText,
    'analysis' || 'derivatives' => _tokens.highlightText,
    _ => _tokens.accentInk,
  };

  Color tint(String subject) => switch (subject) {
    _ when dark => sage,
    'risk' || 'safety' => _tokens.neutralSoft,
    'analysis' || 'derivatives' => _tokens.highlightSoft,
    _ => _tokens.accentSoft,
  };

  TextStyle get pageTitle => AppTypo.pageTitle(_tokens);
  TextStyle get sectionTitle => AppTypo.sectionTitle(_tokens);
  TextStyle get reading => AppTypo.reading(_tokens);
  TextStyle get label => AppTypo.rowLabel(_tokens);
  TextStyle get linkLabel => label.copyWith(
    color: link,
    decoration: dark ? TextDecoration.underline : null,
    decorationColor: link,
  );
  TextStyle get meta => AppTypo.caption(_tokens);
  TextStyle get kicker => meta.copyWith(
    fontWeight: FontWeight.w700,
    letterSpacing: .65,
    color: forest,
  );
}

void showLearnPage(BuildContext context, Widget page) {
  Navigator.of(context).push(terminalRoute<void>(builder: (_) => page));
}

/// The fill changes on save. Only the glyph moves, keeping its tap target
/// fixed. An already bookmarked item opens at rest.
class LearnBookmarkIcon extends StatelessWidget {
  const LearnBookmarkIcon({
    super.key,
    required this.saved,
    required this.color,
  });

  final bool saved;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final icon = AyreIcon(AyreGlyph.bookmark, filled: saved, color: color);
    if (MediaQuery.disableAnimationsOf(context)) return icon;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: saved ? 1 : 0),
      duration: AppMotion.buttonPress,
      curve: AppMotion.easeInOut,
      builder: (_, t, child) =>
          Transform.scale(scale: 1 + .4 * t * (1 - t), child: child),
      child: icon,
    );
  }
}

/// A compact forward action shared by lessons and flashcards. Keep the
/// painted button small while retaining the full Material touch target.
class LearnNextButton extends StatelessWidget {
  const LearnNextButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(88, 38),
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        textStyle: c.label.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

class LearnPage extends StatelessWidget {
  const LearnPage({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
  });

  final String title;
  final Widget child;
  final List<Widget> actions;

  bool _needsActionRow(BuildContext context, double width) {
    if (actions.isEmpty) return false;
    final enlarged = MediaQuery.textScalerOf(context).scale(15) > 20;
    if (actions.length > 1) return width < 480 || enlarged;
    if (!enlarged) {
      return false;
    }
    final style = AppTypo.sectionTitle(context.tokens);
    return widestWordWidth(context, title, style) >
        AyrePageHeader.compactTitleWidth(context, width);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.tokens.background,
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: LayoutBuilder(
            builder: (context, bounds) {
              final separateActions = _needsActionRow(context, bounds.maxWidth);
              return Column(
                children: [
                  // Allow long titles and enlarged actions to scroll while
                  // keeping the lesson body reachable.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: bounds.maxHeight * .4,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AyrePageHeader(
                            title: title,
                            trailing: switch (actions) {
                              [] => null,
                              _ when separateActions => null,
                              [final action] => action,
                              _ => Wrap(
                                alignment: WrapAlignment.end,
                                children: actions,
                              ),
                            },
                          ),
                          if (separateActions)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpace.gutterOf(context),
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.end,
                                children: actions,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: context.tokens.hairline,
                  ),
                  Expanded(child: child),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class LearnFieldError extends StatelessWidget {
  const LearnFieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 18, color: t.negativeText),
          const SizedBox(width: AppSpace.s8),
          Expanded(
            child: AyreText(
              message,
              style: AppTypo.body(t, color: t.negativeText),
            ),
          ),
        ],
      ),
    );
  }
}

class LearnList extends StatelessWidget {
  const LearnList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpace.gutterOf(context);
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        gutter,
        children.firstOrNull is LearnHeading ? 0 : 16,
        gutter,
        36,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
}

class LearnHeading extends StatelessWidget {
  const LearnHeading(this.text, {super.key, this.action, this.onTap});

  final String text;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: AyreText(text, style: LearnColors.of(context).sectionTitle),
          ),
          if (action != null)
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: LearnColors.of(context).link,
              ),
              child: Text(action!, style: LearnColors.of(context).linkLabel),
            ),
        ],
      ),
    );
  }
}

/// Let previews wrap when readers enlarge the app's type.
class LearnRow extends StatelessWidget {
  const LearnRow({
    super.key,
    required this.title,
    required this.onTap,
    this.leading,
    this.subtitle,
    this.trailing,
    this.external = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final bool external;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        focusColor: c.sage,
        highlightColor: c.raised,
        borderRadius: AppShape.field,
        child: Builder(
          builder: (context) {
            final focused =
                Focus.maybeOf(context)?.hasFocus == true &&
                FocusManager.instance.highlightMode ==
                    FocusHighlightMode.traditional;
            return Container(
              foregroundDecoration: focused
                  ? BoxDecoration(
                      border: Border.all(color: c.focusRing, width: 2),
                      borderRadius: AppShape.field,
                    )
                  : null,
              constraints: const BoxConstraints(minHeight: 56),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: c.line)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 13)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AyreText(
                          title,
                          style: external ? c.linkLabel : c.label,
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          AyreText(subtitle!, style: c.meta),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  trailing ??
                      AyreIcon(AyreGlyph.forward, color: c.muted, size: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A single disclosure pattern for controls, notes and privacy details.
/// Hidden controls keep their values without receiving focus or touch events.
class LearnDisclosure extends StatefulWidget {
  const LearnDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  State<LearnDisclosure> createState() => _LearnDisclosureState();
}

class _LearnDisclosureState extends State<LearnDisclosure> {
  bool _expanded = false;
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.controlChange;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _expanded,
          child: LearnRow(
            title: widget.title,
            subtitle: widget.subtitle,
            trailing: AnimatedRotation(
              duration: duration,
              curve: AppMotion.easeInOut,
              turns: _expanded ? .5 : 0,
              child: AyreIcon(AyreGlyph.down, color: c.forest),
            ),
            onTap: () => setState(() {
              _opened = true;
              _expanded = !_expanded;
            }),
          ),
        ),
        if (_opened)
          ExcludeSemantics(
            excluding: !_expanded,
            child: ExcludeFocus(
              excluding: !_expanded,
              child: IgnorePointer(
                ignoring: !_expanded,
                child: ClipRect(
                  child: AnimatedAlign(
                    alignment: Alignment.topCenter,
                    heightFactor: _expanded ? 1 : 0,
                    curve: AppMotion.ease,
                    duration: duration,
                    child: TickerMode(
                      enabled: _expanded,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: SizedBox(
                          width: double.infinity,
                          child: widget.child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class LearnCanvas extends StatelessWidget {
  const LearnCanvas({super.key, required this.child, this.caption});

  final Widget child;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final contents = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(child: child),
        if (caption != null) ...[
          const SizedBox(height: 8),
          AyreText(caption!, style: c.meta),
        ],
      ],
    );
    // The activity already groups its prompt, diagram and controls.
    if (context.findAncestorWidgetOfExactType<LessonStage>() != null) {
      return contents;
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line),
        borderRadius: AppShape.card,
      ),
      child: Padding(padding: const EdgeInsets.all(14), child: contents),
    );
  }
}

typedef LearnBar = ({String label, double value, String display, Color color});

class LearnBars extends StatelessWidget {
  const LearnBars({
    super.key,
    required this.items,
    this.scale,
    this.signed = false,
  });

  final List<LearnBar> items;
  final double? scale;
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final maximum = items.fold<double>(
      scale ?? 0,
      (high, item) => math.max(high, item.value.abs()),
    );
    final centred = signed || items.any((item) => item.value < 0);
    final rtl = Directionality.of(context) == TextDirection.rtl;

    Widget bar(LearnBar item) {
      final fill = FractionallySizedBox(
        widthFactor: maximum > 0 ? item.value.abs() / maximum : 0,
        alignment: item.value < 0
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: ColoredBox(color: item.color),
      );
      if (!centred) return fill;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: item.value < 0 ? fill : const SizedBox.shrink()),
          ColoredBox(color: c.muted, child: const SizedBox(width: 2)),
          Expanded(child: item.value > 0 ? fill : const SizedBox.shrink()),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (centred)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              rtl ? 'Gain  ←  0  →  Loss' : 'Loss  ←  0  →  Gain',
              style: c.meta,
              textAlign: TextAlign.center,
            ),
          ),
        for (final (index, item) in items.indexed) ...[
          if (index > 0) const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              AyreText(
                item.label,
                style: c.meta.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              AyreText(
                item.display,
                style: c.label.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: ColoredBox(
              color: c.sunken,
              child: SizedBox(height: 14, child: bar(item)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Automatically draw a new example when requested. Reduced motion always
/// starts with the completed diagram and leaves manual scrubbing available.
class LearnPlayback extends StatefulWidget {
  const LearnPlayback({
    super.key,
    required this.builder,
    this.duration = const Duration(seconds: 4),
    this.autoPlay = false,
    this.steps,
    this.onComplete,
  }) : assert(steps == null || steps > 0);

  final Widget Function(BuildContext, double) builder;
  final Duration duration;
  final bool autoPlay;

  /// For charts that advance in whole trades, days, or flips. Continuous
  /// illustrations leave this unset and still draw every frame.
  final int? steps;
  final VoidCallback? onComplete;

  @override
  State<LearnPlayback> createState() => _LearnPlaybackState();
}

class _LearnPlaybackState extends State<LearnPlayback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  final _frame = ValueNotifier(1.0);
  final _controls = ValueNotifier((
    playing: false,
    complete: true,
    percent: 100,
  ));
  bool _playWhenVisible = false;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    final saved = LabMemory.read(context, LabMemory.playback, -1.0);
    _playWhenVisible = saved < 0 && widget.autoPlay;
    _clock =
        AnimationController(
            vsync: this,
            value: saved < 0 ? 1 : saved.clamp(0.0, 1.0),
            duration: widget.duration,
          )
          ..addListener(_syncProgress)
          ..addStatusListener(_onStatus);
    _syncProgress();
  }

  void _syncProgress() {
    final t = _clock.value;
    final steps = widget.steps;
    // Redraw a discrete diagram only when its visible data changes. The
    // scrubber paints from the clock directly, independent of these steps.
    _frame.value = steps == null ? t : (t * steps).round() / steps;
    _controls.value = (
      playing: _playing && !_clock.isCompleted,
      complete: _clock.isCompleted,
      percent: (100 * t).round(),
    );
  }

  void _remember() => LabMemory.save(context, LabMemory.playback, _clock.value);

  void _onStatus(AnimationStatus status) {
    if (!_playing || status != AnimationStatus.completed) return;
    _playing = false;
    _remember();
    if (widget.onComplete == null ||
        !TickerMode.valuesOf(context).enabled ||
        ModalRoute.isCurrentOf(context) == false ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    final box = context.findRenderObject();
    if (box is RenderBox && box.attached && box.hasSize) {
      final bounds = box.localToGlobal(Offset.zero) & box.size;
      if (bounds.overlaps(Offset.zero & MediaQuery.sizeOf(context))) {
        widget.onComplete?.call();
      }
    }
  }

  void _seek(double position) {
    _playing = _playWhenVisible = false;
    _clock.value = position.clamp(0.0, 1.0).toDouble();
    _remember();
  }

  void _play() {
    _playWhenVisible = false;
    _playing = true;
    _clock.forward(from: _clock.isCompleted ? 0 : _clock.value);
    _syncProgress();
  }

  void _pause({bool resume = false}) {
    _playing = false;
    _playWhenVisible = resume;
    _clock.stop();
    _syncProgress();
    _remember();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible =
        LabFields.isActive(context) &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_playing || _playWhenVisible) {
        _playing = _playWhenVisible = false;
        _clock.value = 1;
      }
    } else if (!visible && _playing) {
      _pause(resume: true);
    } else if (visible && _playWhenVisible) {
      _play();
    }
  }

  @override
  void didUpdateWidget(LearnPlayback oldWidget) {
    super.didUpdateWidget(oldWidget);
    _clock.duration = widget.duration;
    if (oldWidget.steps != widget.steps) _syncProgress();
  }

  @override
  void dispose() {
    _clock.dispose();
    _frame.dispose();
    _controls.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder(
          valueListenable: _controls,
          builder: (context, controls, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!reduceMotion)
                    TextButton.icon(
                      onPressed: controls.complete
                          ? null
                          : () => _playing ? _pause() : _play(),
                      icon: AyreIcon(
                        controls.playing ? AyreGlyph.pause : AyreGlyph.play,
                      ),
                      label: Text(controls.playing ? 'Pause' : 'Play'),
                    )
                  else
                    TextButton(
                      onPressed: controls.complete
                          ? null
                          : () =>
                                _seek(_clock.value + 1 / (widget.steps ?? 10)),
                      child: const Text('Next frame'),
                    ),
                  TextButton.icon(
                    onPressed: () {
                      _seek(0);
                      if (!reduceMotion) _play();
                    },
                    icon: const AyreIcon(AyreGlyph.refresh),
                    label: const Text('Replay'),
                  ),
                  AyreText(
                    '${controls.percent}%',
                    style: LearnColors.of(context).meta,
                  ),
                ],
              ),
              AyreSlider(
                title: 'Illustration playback',
                compact: true,
                min: 0,
                max: 1,
                step: .01,
                value: controls.percent / 100,
                playback: _clock.view,
                format: (v) => '${(v * 100).round()}%',
                onChanged: _seek,
              ),
            ],
          ),
        ),
        ValueListenableBuilder(
          valueListenable: _frame,
          builder: (context, t, _) => widget.builder(context, t),
        ),
      ],
    );
  }
}
