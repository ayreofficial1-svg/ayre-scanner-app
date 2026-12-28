import 'package:flutter/foundation.dart' show lerpDuration;
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_models.dart' show InsightNote;
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/finance_icons.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

class AyreInsightCarousel extends StatefulWidget {
  const AyreInsightCarousel({
    super.key,
    required this.notes,
    required this.onReadMore,
  });

  final List<InsightNote> notes;
  final ValueChanged<InsightNote> onReadMore;
  static const int maxNotes = 5;

  @override
  State<AyreInsightCarousel> createState() => _AyreInsightCarouselState();
}

class _AyreInsightCarouselState extends State<AyreInsightCarousel>
    with SingleTickerProviderStateMixin {
  // An unwrapped page number lets either edge lead directly to its neighbour.
  // The same timeline drives the text and the page indicators.
  late final _page = AnimationController.unbounded(vsync: this);
  int _target = 0;
  double? _dragPage;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced) _page.value = _target.toDouble();
  }

  @override
  void didUpdateWidget(AyreInsightCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.notes.length.clamp(1, AyreInsightCarousel.maxNotes).toInt();
    final after = widget.notes.length.clamp(1, AyreInsightCarousel.maxNotes).toInt();
    if (before == after) return;
    _dragPage = null;
    _target %= before;
    if (_target >= after) _target = 0;
    _page.value = _target.toDouble();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _settle(int target) {
    _dragPage = null;
    if (_target != target) {
      setState(() => _target = target);
      AppHaptics.selection(context);
    }
    final end = _target.toDouble();
    if (_reduced) {
      _page.value = end;
      return;
    }
    // A burst of arrow presses can get several notes ahead of the display.
    // Don't race through the entire backlog on the way to the latest note.
    final delta = end - _page.value;
    if (delta.abs() > 1.5) _page.value = end - delta.sign;
    final distance = (end - _page.value).abs().clamp(0.0, 1.0).toDouble();
    _page.animateTo(
      end,
      duration: lerpDuration(AppMotion.pressIn, AppMotion.expand, distance),
      curve: AppMotion.ease,
    );
  }

  void _finishDrag(double velocity) {
    final page = _dragPage;
    if (page == null) return;
    final delta = page - _target;
    // A slow, deliberate drag works too. Reversing a flick cancels the
    // change instead of jumping across the current note to an unseen one.
    final flick = velocity.abs() >= 300;
    final commit = flick ? delta * velocity > 0 : delta.abs() >= .25;
    _settle(_target + (commit ? delta.sign.toInt() : 0));
  }

  @override
  Widget build(BuildContext context) {
    final notes = widget.notes
        .where((note) => note.featured)
        .followedBy(widget.notes.where((note) => !note.featured))
        .take(AyreInsightCarousel.maxNotes)
        .toList(growable: false);
    if (notes.isEmpty) return const SizedBox.shrink();

    final t = context.tokens;
    // A card divider is too faint to serve as a small page indicator.
    final inactiveDot = t.fieldBorder;
    final count = notes.length;
    final index = _target % count;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final direction = rtl ? -1.0 : 1.0;
    final inset = AppBreakpoints.isCompact(context) ? AppSpace.s13 : AppSpace.s21;

    return AyreCard(
      padding: EdgeInsets.zero,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        excludeFromSemantics: true, // Both actions have labelled buttons.
        onHorizontalDragStart: count < 2
            ? null
            : (_) {
                _page.stop();
                _dragPage = _page.value;
              },
        onHorizontalDragUpdate: count < 2
            ? null
            : (details) {
                final start = _dragPage;
                if (start == null) return;
                final width = (context.size?.width ?? 0) - 2 * inset + AppSpace.sm;
                if (width <= 0) return;
                final next = start - direction * details.delta.dx / width;
                _dragPage = next.clamp(_target - 1.0, _target + 1.0).toDouble();
                if (!_reduced) _page.value = _dragPage!;
              },
        onHorizontalDragEnd: count < 2
            ? null
            : (details) => _finishDrag(-direction * (details.primaryVelocity ?? 0)),
        onHorizontalDragCancel: count < 2
            ? null
            : () {
                if (_dragPage != null) _settle(_target);
              },
        child: Stack(
          children: [
            PositionedDirectional(
              end: -12,
              bottom: 0,
              child: IgnorePointer(
                child: CustomPaint(
                  size: const Size(105, 74),
                  painter: _DeskMotif(t.accent.withValues(alpha: 0.08)),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: inset,
                vertical: AppSpace.s21,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Size once to the tallest note, even at large text sizes.
                  // During a drag only the transforms change, never the type.
                  ClipRect(
                    child: LayoutBuilder(
                      builder: (context, bounds) => Stack(
                        fit: StackFit.passthrough,
                        children: [
                          for (var i = 0; i < count; i++)
                            AnimatedBuilder(
                              animation: _page,
                              builder: (_, child) {
                                final dx = _distance(i, count, _page.value);
                                final width = bounds.maxWidth + AppSpace.sm;
                                return Opacity(
                                  opacity: dx.abs() < 1 ? 1 : 0,
                                  child: Transform.translate(
                                    offset: Offset(dx * direction * width, 0),
                                    child: child,
                                  ),
                                );
                              },
                              child: ExcludeFocus(
                                excluding: i != index,
                                child: ExcludeSemantics(
                                  excluding: i != index,
                                  child: IgnorePointer(
                                    ignoring: i != index,
                                    child: RepaintBoundary(
                                      child: _Page(
                                        note: notes[i],
                                        onReadMore: () => widget.onReadMore(notes[i]),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (count > 1) ...[
                    const SizedBox(height: AppSpace.s8),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runSpacing: AppSpace.s8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Semantics(
                          liveRegion: true,
                          label: 'Note ${index + 1} of $count',
                          excludeSemantics: true,
                          child: Wrap(
                            spacing: AppSpace.s8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              CustomPaint(
                                size: Size(count * 13.0 + 21, 8),
                                painter: _NoteDots(
                                  _page,
                                  count,
                                  rtl,
                                  inactiveDot,
                                  t.accent,
                                ),
                              ),
                              Text(
                                '${index + 1} of $count',
                                style: AppTypo.meta(t),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Previous note',
                              onPressed: () => _settle(_target - 1),
                              icon: FinanceIcon(
                                FinanceGlyph.chevron,
                                color: t.accentInk,
                                quarterTurns: rtl ? 0 : 2,
                                size: 20,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Next note',
                              onPressed: () => _settle(_target + 1),
                              icon: FinanceIcon(
                                FinanceGlyph.chevron,
                                color: t.accentInk,
                                quarterTurns: rtl ? 2 : 0,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Signed distance to the nearest copy of an item in the circular sequence.
double _distance(int index, int count, double page) =>
    (index - page + count / 2) % count - count / 2;

class _NoteDots extends CustomPainter {
  _NoteDots(this.page, this.count, this.rtl, this.idle, this.active)
      : super(repaint: page);

  final Animation<double> page;
  final int count;
  final bool rtl;
  final Color idle;
  final Color active;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    var x = 0.0;
    for (var i = 0; i < count; i++) {
      final selected = (1 - _distance(i, count, page.value).abs())
          .clamp(0.0, 1.0).toDouble();
      final width = 8 + 26 * selected;
      final rect = Rect.fromLTWH(rtl ? size.width - x - width : x, 0, width, 8);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        paint..color = Color.lerp(idle, active, selected)!,
      );
      x += width + 5;
    }
  }

  @override
  bool shouldRepaint(_NoteDots old) =>
      old.page != page || old.count != count || old.rtl != rtl ||
      old.idle != idle || old.active != active;
}

class _Page extends StatelessWidget {
  const _Page({required this.note, required this.onReadMore});

  final InsightNote note;
  final VoidCallback onReadMore;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final body = note.body.trim();
    final preview = textPreview(body, words: 26);
    final category = note.category?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (category.isNotEmpty) ...[
          TagPill(label: category),
          const SizedBox(height: AppSpace.s8),
        ],
        AyreText(note.title, style: AppTypo.sectionTitle(t)),
        if (body.isNotEmpty) ...[
          const SizedBox(height: AppSpace.s8),
          AyreText(preview, style: AppTypo.body(t)),
          const SizedBox(height: AppSpace.s13),
          if (preview != body)
            AyreButton(
              label: 'Read more',
              onPressed: onReadMore,
              expand: false,
              kind: AyreButtonKind.outline,
            )
          else
            TextButton(
              onPressed: onReadMore,
              child: Text(
                'Open note',
                style: AppTypo.bodyStrong(
                  t,
                  color: t.link,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ),
        ],
      ],
    );
  }
}

class _DeskMotif extends CustomPainter {
  const _DeskMotif(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.14)
        ..lineTo(w, 0)
        ..lineTo(w, h)
        ..lineTo(w * 0.66, h)
        ..lineTo(w * 0.66, h * 0.47)
        ..lineTo(w * 0.36, h * 0.47)
        ..lineTo(w * 0.36, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_DeskMotif oldDelegate) => color != oldDelegate.color;
}

class AyreInsightSkeleton extends StatelessWidget {
  const AyreInsightSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AyreCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBlock(width: 90, height: 22),
          SizedBox(height: AppSpace.s8),
          SkeletonBlock(width: 184, height: 21),
          SizedBox(height: AppSpace.s8),
          SkeletonBlock(height: 13),
          SizedBox(height: AppSpace.s13),
          SkeletonBlock(width: 120, height: AppShape.controlHeight),
        ],
      ),
    );
  }
}
