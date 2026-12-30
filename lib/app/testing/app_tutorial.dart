import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ayre_scanner/app/navigation/ayre_bottom_nav.dart'
    show navDestinationKey;
import 'package:ayre_scanner/features/onboarding/onboarding_progress.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_sample_data.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Launched from Help and support. Only tab selection reaches the live app.
/// In particular, trying the bell never opens or marks real alerts as read.
Future<bool> showAppTutorial(
  BuildContext context, {
  required ValueChanged<int> showTab,
}) async {
  showTab(0);
  final finished = await showGeneralDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierColor: AppTheme.transparent,
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.controlChange,
    pageBuilder: (_, _, _) => _Tutorial(shell: context, showTab: showTab),
  );
  return finished ?? false;
}

const _bell = ValueKey<String>('tutorial-home-alerts');

enum _Chapter {
  home(
    0, 'Home', 'Start with the research',
    'On Home, subscribers can see which stocks the analyst recommends '
    'and why. Try the bell to see a sample update.',
    'Try the bell', AyreGlyph.bell,
  ),
  alerts(
    0, 'Alerts', 'What changed?',
    'The target is the price the analyst thinks the stock could reach. '
    'The bell on Home shows you when a recommendation changes.',
    'Open Reports', AyreGlyph.report,
  ),
  reports(
    1, 'Reports', 'How did it turn out?',
    'Choose a week to see how earlier recommendations ended. '
    'Reports show losses alongside gains.',
    'Open Learn', AyreGlyph.learn,
  ),
  learn(
    2, 'Learn', 'Need a word explained?',
    'Look it up in the glossary. For a little practice, try a calculator '
    'or work through a lesson at your own pace.',
    'Open Profile', AyreGlyph.profile,
  ),
  profile(
    3, 'Profile', 'Make it yours',
    'Open Settings to choose your theme and manage alerts. '
    'You can take this tour again from Help and support.',
    'Finish tour', AyreGlyph.check,
  );

  const _Chapter(
    this.tab, this.name, this.title, this.body, this.action, this.icon,
  );

  final int tab;
  final String name;
  final String title;
  final String body;
  final String action;
  final AyreGlyph icon;

  // Point to what to do next. Finishing leaves Profile open.
  Key? get target => switch (this) {
    _Chapter.home => _bell,
    _Chapter.alerts => navDestinationKey('Reports'),
    _Chapter.reports => navDestinationKey('Learn'),
    _Chapter.learn => navDestinationKey('Profile'),
    _Chapter.profile => null,
  };
}

class _Tutorial extends StatefulWidget {
  const _Tutorial({required this.shell, required this.showTab});

  final BuildContext shell;
  final ValueChanged<int> showTab;

  @override
  State<_Tutorial> createState() => _TutorialState();
}

class _TutorialState extends State<_Tutorial>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: AppMotion.expand,
    value: 1,
  );
  late final _in = _motion.drive(CurveTween(curve: AppMotion.ease));
  _Chapter _chapter = _Chapter.home;
  _Chapter? _pending;
  Rect? _spot;
  Rect? _previous;
  (Size, MediaQueryData)? _viewport;
  int _generation = 0;
  bool _ready = false;
  bool _closing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.of(context);
    if (media.disableAnimations && _motion.isAnimating) _motion.value = 1;
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (_closing || !_ready || _pending != null || index < 0 || !widget.shell.mounted) {
      return;
    }
    if (index == _Chapter.values.length) {
      _close(finished: true);
      return;
    }
    final next = _Chapter.values[index];
    _pending = next;
    if (next.tab != _chapter.tab) widget.showTab(next.tab);
    if (next.target == null) {
      _commit(null);
      return;
    }
    // Keep the current card and spotlight in place while the next target
    // is measured. Moving within one tab might not schedule a frame itself.
    _measureAfterLayout();
    WidgetsBinding.instance.scheduleFrame();
  }

  void _commit(Rect? spot) {
    final next = _pending;
    final animate = next != null && !MediaQuery.disableAnimationsOf(context);
    final current = _spot;
    setState(() {
      _previous = animate && current != null
          ? _spotFrame(current, _previous, _in.value)
          : null;
      _spot = spot;
      if (next != null) _chapter = next;
      _pending = null;
      _ready = true;
    });
    if (animate) {
      _motion.forward(from: 0);
    } else if (_motion.isAnimating) {
      _motion.value = 1;
    }
  }

  void _close({bool finished = false}) {
    if (_closing || ModalRoute.of(context)?.isCurrent != true) return;
    _closing = true;
    _generation++;
    Navigator.of(context).pop(finished);
  }

  // Find the actual controls after a tab or geometry change, never per tick.
  // A mast used only to determine height can carry the same key as the bell.
  void _measureAfterLayout() {
    final generation = ++_generation;
    final key = (_pending ?? _chapter).target;
    if (key == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || generation != _generation) return;
      if (!widget.shell.mounted) {
        _close();
        return;
      }
      Element? found;
      void visit(Element element) {
        if (found != null) return;
        final child = element.widget;
        if (child is Offstage && child.offstage) return;
        if (child is ExcludeSemantics && child.excluding) return;
        if (key != _bell && child is Navigator) return;
        if (child.key == key) {
          found = element;
          return;
        }
        element.visitChildren(visit);
      }

      widget.shell.visitChildElements(visit);
      final target = found;
      if (target == null) {
        _commit(null);
        return;
      }
      // The side rail on short landscape windows can itself be scrolled.
      if (key != _bell && Scrollable.maybeOf(target) != null) {
        await Scrollable.ensureVisible(target, alignment: .5);
        await WidgetsBinding.instance.endOfFrame;
      }
      if (!mounted || generation != _generation) return;
      final box = target.mounted ? target.renderObject : null;
      final overlay = context.findRenderObject();
      Rect? spot;
      if (box is RenderBox && box.attached && box.hasSize &&
          overlay is RenderBox && overlay.hasSize) {
        final rect = Rect.fromPoints(
          overlay.globalToLocal(box.localToGlobal(Offset.zero)),
          overlay.globalToLocal(
            box.localToGlobal(box.size.bottomRight(Offset.zero)),
          ),
        );
        if (rect.isFinite && !rect.isEmpty) spot = rect.inflate(AppSpace.xxs);
      }
      _commit(spot);
    });
  }

  @override
  Widget build(BuildContext context) {
    final index = _chapter.index;
    final media = MediaQuery.of(context);
    final t = context.tokens;
    void next() => _go(index + 1);
    void back() => _go(index - 1);

    return BlockSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowRight): next,
            const SingleActivator(LogicalKeyboardKey.arrowLeft): back,
            const SingleActivator(LogicalKeyboardKey.escape): _close,
          },
          child: FocusScope(
            autofocus: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                if (_viewport != (size, media)) {
                  _viewport = (size, media);
                  _previous = _spot = null;
                  _ready = (_pending ?? _chapter).target == null;
                  _measureAfterLayout();
                }
                final safe = media.padding.deflateRect(
                  media.viewInsets.deflateRect(Offset.zero & size),
                );
                final bounds = EdgeInsets.symmetric(
                  horizontal: AppSpace.gutterOf(context),
                  vertical: AppSpace.s8,
                ).deflateRect(safe);
                final layout = _place(bounds, _spot?.intersect(safe));
                final spot = layout.spot;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(
                      painter: _Spotlight(t, layout, _previous, _in),
                    ),
                    // This proxy receives the tap inside the clear window.
                    // The equivalent named action in the panel is the single
                    // keyboard and screen-reader target.
                    if (spot != null)
                      Positioned.fromRect(
                        rect: spot,
                        child: ExcludeFocus(
                          child: ExcludeSemantics(
                            child: PressableScale(
                              onTap: next,
                              focusColor: t.highlight,
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                    if (_ready) Positioned.fromRect(
                      rect: layout.region,
                      child: Align(
                        alignment: layout.align,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 424),
                          child: FadeTransition(
                            opacity: _in,
                            child: SlideTransition(
                              position: Tween(
                                begin: layout.direction * -.025,
                                end: Offset.zero,
                              ).animate(_in),
                              child: _CoachCard(
                                chapter: _chapter,
                                showSpot: spot != null,
                                reveal: _in,
                                next: next,
                                back: index == 0 ? null : back,
                                close: _close,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

typedef _Placement = ({
  Rect region,
  Rect? spot,
  Alignment align,
  Offset direction,
});

// Reserve a clear gap for the pointer. Prefer the side of a rail or a
// landscape bell, otherwise sit directly above or below the control.
_Placement _place(Rect bounds, Rect? target) {
  const gap = AppSpace.s26;
  if (target != null &&
      target.shortestSide >= AppSpace.minTarget &&
      !bounds.isEmpty) {
    final x = ((target.center.dx - bounds.center.dx) * 2 / bounds.width)
        .clamp(-1.0, 1.0).toDouble();
    final y = ((target.center.dy - bounds.center.dy) * 2 / bounds.height)
        .clamp(-1.0, 1.0).toDouble();
    final left = target.left - gap - bounds.left;
    final right = bounds.right - target.right - gap;
    if (math.max(left, right) >= 342) {
      final side = right > left ? 1.0 : -1.0;
      return (
        region: Rect.fromLTRB(
          side > 0 ? target.right + gap : bounds.left, bounds.top,
          side > 0 ? bounds.right : target.left - gap, bounds.bottom,
        ),
        align: Alignment(-side, y),
        direction: Offset(side, 0),
        spot: target,
      );
    }
    final above = target.top - gap - bounds.top;
    final below = bounds.bottom - target.bottom - gap;
    if (math.max(above, below) >= 160) {
      final side = below > above ? 1.0 : -1.0;
      return (
        region: Rect.fromLTRB(
          bounds.left, side > 0 ? target.bottom + gap : bounds.top,
          bounds.right, side > 0 ? bounds.bottom : target.top - gap,
        ),
        align: Alignment(x, -side),
        direction: Offset(0, side),
        spot: target,
      );
    }
  }
  return (
    region: bounds.isEmpty ? Rect.zero : bounds,
    align: Alignment.center,
    direction: Offset.zero,
    spot: null,
  );
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    required this.chapter,
    required this.showSpot,
    required this.reveal,
    required this.next,
    required this.back,
    required this.close,
  });

  final _Chapter chapter;
  final bool showSpot;
  final Animation<double> reveal;
  final VoidCallback next;
  final VoidCallback? back;
  final VoidCallback close;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final count = _Chapter.values.length;
    final step = '${chapter.name} · ${chapter.index + 1} of $count';
    const sample = OnboardingSamples.recommendation;
    final example = '${sample.name}’s target changed from ₹115 '
        'to ₹${sample.exitPrice}.';
    final isAlert = chapter == _Chapter.alerts;
    final useSample = chapter == _Chapter.home && !showSpot;
    final wideText = MediaQuery.textScalerOf(context).scale(15) > 20;
    final compact = MediaQuery.sizeOf(context).height < 450;

    return AyreCard(
      color: t.surfaceOverlay,
      featured: true,
      notch: true,
      padding: EdgeInsets.zero,
      child: SingleChildScrollView(
        key: ValueKey(chapter),
        primary: false,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpace.md : AppSpace.s21,
          vertical: compact ? AppSpace.s8 : AppSpace.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: compact ? AppSpace.s8 : AppSpace.s13,
          children: [
            Row(
              children: [
                Flexible(
                  flex: 2,
                  child: AspectRatio(
                    aspectRatio: 1.5,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _Illustration(t, chapter, reveal),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.s13),
                Expanded(
                  flex: 4,
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpace.s8,
                      children: [
                        AyreText('${chapter.name.toUpperCase()} · ${chapter.index + 1}/$count',
                            style: AppTypo.label(t, color: t.accentInk)),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: OnboardingProgress(page: chapter.index, total: count),
                        ),
                      ],
                    ),
                  ),
                ),
                Flexible(
                  flex: 3,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size.square(AppSpace.minTarget),
                      foregroundColor: t.link,
                    ),
                    onPressed: close,
                    child: const Text('Skip'),
                  ),
                ),
              ],
            ),
            Semantics(
              container: true,
              liveRegion: true,
              header: true,
              label: 'App tutorial. $step. ${chapter.title}',
              excludeSemantics: true,
              child: Text(chapter.title, style: AppTypo.sectionTitle(t)),
            ),
            if (isAlert)
              InkPanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.s13,
                  vertical: AppSpace.s8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpace.xxs,
                  children: [
                    Text(
                      'Fictional alert',
                      style: AppTypo.fieldLabel(t, color: t.accentInk),
                    ),
                    AyreText(example, style: AppTypo.bodyStrong(t)),
                  ],
                ),
              ),
            AyreText(
              useSample
                  ? 'On Home, subscribers can see the analyst’s stock picks and reasons. '
                      'Open the sample below to see an update.'
                  : chapter.body,
              style: AppTypo.reading(t),
            ),
            Row(
              children: [
                if (back != null) ...[
                  IconButton(
                    tooltip: 'Back',
                    constraints: const BoxConstraints.tightFor(
                      width: AppSpace.minTarget,
                      height: AppSpace.minTarget,
                    ),
                    icon: AyreIcon(AyreGlyph.back, color: t.accentInk),
                    onPressed: back,
                  ),
                  const SizedBox(width: AppSpace.s8),
                ],
                Expanded(
                  child: AyreButton(
                    label: useSample ? 'Show sample alert' : chapter.action,
                    glyph: wideText ? null : chapter.icon,
                    onPressed: next,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Use the same position when redirecting a moving spotlight. Across the
// screen, reveal in place to avoid highlighting unrelated controls.
Rect _spotFrame(Rect target, Rect? old, double v) {
  if (old != null && (target.center - old.center).distance < 220) {
    return Rect.lerp(old, target, v)!;
  }
  return target.deflate(6 * (1 - v));
}

class _Spotlight extends CustomPainter {
  _Spotlight(this.t, this.layout, this.previous, this.motion)
      : super(repaint: motion);

  final AppThemeTokens t;
  final _Placement layout;
  final Rect? previous;
  final Animation<double> motion;

  @override
  void paint(Canvas canvas, Size size) {
    final shade = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    final target = layout.spot;
    if (target == null) {
      canvas.drawPath(shade, Paint()..color = t.scrim);
      return;
    }

    final rect = _spotFrame(target, previous, motion.value);
    final opening = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(AppRadius.control),
    );
    shade.addRRect(opening);
    canvas.drawPath(shade, Paint()..color = t.scrim);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.5
      ..color = t.highlight;
    canvas.drawRRect(opening, stroke);
    final dir = layout.direction;
    final normal = Offset(-dir.dy, dir.dx);
    final tip = rect.center + dir * (
      (dir.dx == 0 ? rect.height : rect.width) / 2 + 8
    );
    final tail = tip + dir * 6;
    canvas.drawLine(tail - normal * 6, tip, stroke);
    canvas.drawLine(tip, tail + normal * 6, stroke);
  }

  @override
  bool shouldRepaint(_Spotlight old) =>
      layout != old.layout || previous != old.previous || t != old.t;
}

/// Small stationery illustrations, drawn on the same 96 × 64 grid. The
/// whole scene settles once, with no timer or ticker running between steps.
class _Illustration extends CustomPainter {
  _Illustration(this.t, this.chapter, this.reveal) : super(repaint: reveal);

  final AppThemeTokens t;
  final _Chapter chapter;
  final Animation<double> reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final v = reveal.value;
    final scale = math.min(size.width / 96, size.height / 64);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-48, -32);
    final ink = t.accentInk;
    final paper = t.surfaceOverlay;
    final saffron = t.highlight;
    Paint fill(Color color) => Paint()..color = color;
    Paint pen(Color color) => Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    void line(double x, double y, double x2, double y2, Color color) {
      canvas.drawLine(Offset(x, y), Offset(x2, y2), pen(color));
    }

    void dot(double x, double y, double radius, Color color) {
      canvas.drawCircle(Offset(x, y), radius, fill(color));
    }

    void tile(Rect rect, Color color, {bool outline = false}) {
      final box = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(box, fill(color));
      if (outline) canvas.drawRRect(box, pen(ink));
    }

    canvas.drawOval(
      const Rect.fromLTWH(2, 7, 90, 53),
      fill(t.accentSoft),
    );
    canvas.translate(0, 5 * (1 - v));
    switch (chapter) {
      case _Chapter.home:
        // A research note with one detail under the magnifying glass.
        tile(const Rect.fromLTWH(22, 6, 38, 49), paper, outline: true);
        line(30, 16, 43, 16, ink);
        line(30, 24, 50, 24, ink);
        line(30, 31, 50, 31, ink);
        line(30, 38, 39, 38, ink);
        canvas.translate(8 * (1 - v), 0);
        line(63, 44, 77, 57, ink);
        dot(54, 35, 14, ink);
        dot(54, 35, 11, paper);
        dot(54, 35, 6, saffron);
      case _Chapter.alerts:
        // Ring once as the example arrives.
        canvas.translate(47, 29);
        canvas.rotate(.26 * (1 - v) * math.sin(v * math.pi * 3));
        canvas.translate(-47, -29);
        dot(47, 47, 7, ink);
        final bell = Path()
          ..moveTo(26, 44)
          ..cubicTo(38, 36, 23, 11, 47, 11)
          ..cubicTo(71, 11, 56, 36, 68, 44)
          ..lineTo(26, 44)
          ..close();
        canvas.drawPath(bell, fill(paper));
        canvas.drawPath(bell, pen(ink));
        line(47, 8, 47, 11, ink);
        line(39, 36, 55, 36, ink);
        line(22, 24, 16, 23, ink);
        line(25, 17, 20, 13, ink);
        dot(63, 17, 10 * v, paper);
        dot(63, 17, 7 * v, saffron);
      case _Chapter.reports:
        // Two-sided bars on a weekly calendar.
        tile(const Rect.fromLTWH(18, 11, 60, 44), paper, outline: true);
        line(18, 22, 78, 22, ink);
        for (final x in [28.0, 68.0]) {
          line(x, 6, x, 15, ink);
        }
        line(25, 38, 71, 38, ink);
        const bars = [-8.0, 7.0, -12.0, -5.0, 10.0];
        for (var i = 0; i < bars.length; i++) {
          final x = 30.0 + 9 * i;
          final amount = bars[i] * v;
          tile(
            Rect.fromPoints(Offset(x - 2.5, 38), Offset(x + 2.5, 38 + amount)),
            i == 2 ? saffron : ink,
          );
        }
      case _Chapter.learn:
        // A bookmarked lesson, open at the centre fold.
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.translate(48, 0);
          canvas.scale(side * (.75 + .25 * v), 1);
          final page = Path()
            ..moveTo(0, 19)
            ..quadraticBezierTo(11, 9, 30, 12)
            ..lineTo(30, 46)
            ..quadraticBezierTo(11, 43, 0, 53)
            ..close();
          canvas.drawPath(page, fill(paper));
          canvas.drawPath(page, pen(ink));
          for (final y in [26.0, 33.0, 40.0]) {
            line(8, y, 22, y - 4, ink);
          }
          canvas.restore();
        }
        canvas.drawPath(
          Path()
            ..moveTo(59, 12)
            ..lineTo(68, 10)
            ..lineTo(68, 30)
            ..lineTo(63, 26)
            ..lineTo(59, 31)
            ..close(),
          fill(saffron),
        );
      case _Chapter.profile:
        // The profile and its adjustable preferences.
        tile(const Rect.fromLTWH(13, 12, 70, 40), paper, outline: true);
        dot(32, 26, 7, ink);
        canvas.drawPath(
          Path()
            ..moveTo(21, 44)
            ..cubicTo(21, 32, 43, 32, 43, 44)
            ..close(),
          fill(ink),
        );
        for (final y in [25.0, 39.0]) {
          line(51, y, 75, y, ink);
          final x = 63 + (y == 25 ? 7 : -7) * v;
          dot(x, y, 5.5, ink);
          dot(x, y, 3.5, y == 25 ? saffron : paper);
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Illustration old) => t != old.t || chapter != old.chapter;
}
