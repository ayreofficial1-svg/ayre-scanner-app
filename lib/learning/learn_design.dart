import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_icons.dart';
import 'lab_memory.dart';
import 'lesson_stage.dart' show AyreSlider;

/// Use the same typography, surfaces and mast colours as the product tabs.
class LearnColors {
  LearnColors.of(BuildContext context)
    : dark = Theme.of(context).brightness == Brightness.dark,
      _tokens = context.tokens;

  final bool dark;
  final AppThemeTokens _tokens;
  Color get gain => _tokens.positiveText;
  Color get loss => _tokens.negativeText;
  Color get paper => _tokens.background;
  Color get surface => _tokens.surface;
  Color get ink => _tokens.textPrimary;
  Color get muted => Color.lerp(_tokens.foregroundMuted, ink, dark ? .17 : .13)!;
  Color get line => Color.lerp(_tokens.hairline, muted, dark ? .21 : .14)!;
  Color get rule => _tokens.hairline;
  Color get sage => _tokens.accentSoft;
  Color get forest => dark ? _tokens.positiveText : _tokens.accentInk;
  Color get gold => _tokens.highlightText;

  // Chapter colours are for paper, ink and illustrations. Reserve the
  // financial gain/loss pair for diagrams that actually compare outcomes.
  Color chapterInk(String subject) {
    final (day, night) = switch (subject) {
      'risk' => (0xFF804613, 0xFFF6BC79),
      'app' => (0xFF285976, 0xFF92CCEA),
      'analysis' => (0xFF6A5324, 0xFFE7C781),
      'psychology' => (0xFF674B79, 0xFFD4B1E8),
      'derivatives' => (0xFF434F8A, 0xFFACBDFF),
      'safety' => (0xFF155F5E, 0xFF87D6D2),
      _ => (0xFF18563F, 0xFF87DBAE),
    };
    return Color(dark ? night : day);
  }

  Color tint(String subject) =>
      Color.lerp(surface, chapterInk(subject), dark ? .105 : .095)!;

  TextStyle title([double size = 32]) =>
      AppTypo.display(fontSize: size, height: 1.17, color: ink);

  TextStyle get reading => AppTypo.ui(fontSize: 17, height: 1.55, color: ink);
  TextStyle get label => AppTypo.ui(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.35,
    color: ink,
  );
  TextStyle get meta => AppTypo.ui(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.45,
    color: muted,
  );
  TextStyle get kicker => meta.copyWith(
    fontWeight: FontWeight.w700,
    letterSpacing: .65,
    color: forest,
  );
}

void showLearnPage(BuildContext context, Widget page) {
  Navigator.of(context).push(terminalRoute<void>(builder: (_) => page));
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

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      BackButton(color: c.forest),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight:
                                  (MediaQuery.sizeOf(context).height * 0.20)
                                      .clamp(48.0, 128.0)
                                      .toDouble(),
                            ),
                            child: SingleChildScrollView(
                              primary: false,
                              child: Text(title, style: c.label),
                            ),
                          ),
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                ),
                Divider(height: 1, thickness: 1, color: c.rule),
                Expanded(child: child),
              ],
            ),
          ),
        ),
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
      padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 36),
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
      padding: const EdgeInsets.only(top: 26, bottom: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(text, style: LearnColors.of(context).title(23)),
          ),
          if (action != null)
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: LearnColors.of(context).forest,
              ),
              child: Text(action!),
            ),
        ],
      ),
    );
  }
}

/// Flexible editorial row with no fixed height or truncation.
class LearnRow extends StatelessWidget {
  const LearnRow({
    super.key,
    required this.title,
    required this.onTap,
    this.leading,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        focusColor: c.sage,
        highlightColor: c.forest.withValues(alpha: .09),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.rule)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 13)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: c.label),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(subtitle!, style: c.meta),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              trailing ?? AyreIcon(AyreGlyph.forward, color: c.muted, size: 20),
            ],
          ),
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
        : const Duration(milliseconds: 210);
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
                    curve: Curves.easeOutCubic,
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.rule),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RepaintBoundary(child: child),
            if (caption != null) ...[
              const SizedBox(height: 12),
              Text(caption!, style: c.meta),
            ],
          ],
        ),
      ),
    );
  }
}

typedef LearnBar = ({String label, double value, String display, Color color});

class LearnBars extends StatelessWidget {
  const LearnBars({super.key, required this.items, this.scale});

  final List<LearnBar> items;
  final double? scale;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final maximum = items.fold<double>(
      scale ?? 0,
      (high, item) => math.max(high, item.value.abs()),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index > 0) const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(item.label, style: c.meta),
              Text(item.display, style: c.label),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: ColoredBox(
              color: c.line.withValues(alpha: 0.45),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: maximum > 0 ? item.value.abs() / maximum : 0,
                ),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                builder: (_, fraction, bar) => FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: fraction,
                  child: bar,
                ),
                child: ColoredBox(
                  color: item.color,
                  child: const SizedBox(height: 12),
                ),
              ),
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
    this.onComplete,
  });

  final Widget Function(BuildContext, double) builder;
  final Duration duration;
  final bool autoPlay;
  final VoidCallback? onComplete;

  @override
  State<LearnPlayback> createState() => _LearnPlaybackState();
}

class _LearnPlaybackState extends State<LearnPlayback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  bool _playWhenVisible = false;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    final saved = LabMemory.read(context, LabMemory.playback, -1.0);
    _playWhenVisible = saved < 0 && widget.autoPlay;
    _clock = AnimationController(
      vsync: this,
      value: saved < 0 ? 1 : saved.clamp(0.0, 1.0),
      duration: widget.duration,
    )..addStatusListener(_onStatus);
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

  void _play() {
    _playWhenVisible = false;
    _playing = true;
    _clock.forward(from: _clock.isCompleted ? 0 : _clock.value);
  }

  void _pause({bool resume = false}) {
    _playing = false;
    _playWhenVisible = resume;
    _clock.stop();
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
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, _) {
        final playing = _clock.isAnimating;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            widget.builder(context, _clock.value),
            const SizedBox(height: 8),
            Row(
              children: [
                if (!reduceMotion)
                  IconButton(
                    tooltip: playing
                        ? 'Pause'
                        : _clock.isCompleted
                        ? 'Replay'
                        : 'Play',
                    onPressed: () => setState(() {
                      if (playing) {
                        _pause();
                      } else {
                        _play();
                      }
                    }),
                    icon: AyreIcon(
                      playing
                          ? AyreGlyph.pause
                          : _clock.isCompleted
                          ? AyreGlyph.refresh
                          : AyreGlyph.play,
                    ),
                  ),
                Expanded(
                  child: AyreSlider(
                    title: 'Illustration playback',
                    compact: true,
                    min: 0,
                    max: 1,
                    step: .01,
                    value: _clock.value,
                    format: (v) => '${(v * 100).round()}%',
                    onChanged: (value) {
                      _playing = _playWhenVisible = false;
                      _clock.value = value;
                      _remember();
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
