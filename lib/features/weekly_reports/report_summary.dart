part of 'ayre_weekly_report.dart';

class WeeklyReportMast extends StatelessWidget {
  const WeeklyReportMast({
    super.key,
    this.report,
    this.index = 0,
    this.total = 0,
    this.hasSummary = false,
    this.onOlder,
    this.onNewer,
    this.onPick,
  });

  final WeeklyReport? report;
  final int index;
  final int total;
  final bool hasSummary;
  final VoidCallback? onOlder;
  final VoidCallback? onNewer;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = t.mastReports;
    final week = report;
    final titleStyle = AppTypo.pageTitle(t, color: p.ink);
    final title = Text('Reports', style: titleStyle);

    return AyreMasthead.tab(
      tone: AyreMastTone.reports,
      overlap: hasSummary ? AppShape.mastOverlap : 0,
      contentBottomClearance: hasSummary ? AppSpace.s13 : null,
      child: week == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: title),
                if (hasSummary) ...[
                  const SizedBox(height: 6),
                  SizedBox(
                    height: MediaQuery.textScalerOf(context).scale(15) * 1.3,
                  ),
                ],
              ],
            )
          : LayoutBuilder(
              builder: (context, bounds) {
                // The week buttons stay put when the date changes length.
                final titleWidth = singleLineTextWidth(
                  context,
                  'Reports',
                  titleStyle,
                );
                final shortcuts =
                    total > 1 &&
                    bounds.maxWidth >=
                        titleWidth + AppSpace.sm + _WeekStepper.width;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _WeekSelector(
                          title: title,
                          week: week,
                          index: index,
                          total: total,
                          onPick: onPick,
                        ),
                      ),
                    ),
                    if (shortcuts) ...[
                      const SizedBox(width: AppSpace.sm),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: _WeekStepper(onOlder: onOlder, onNewer: onNewer),
                      ),
                    ],
                  ],
                );
              },
            ),
    );
  }
}

/// One visual control with two independent, full-size touch targets.
class _WeekStepper extends StatelessWidget {
  const _WeekStepper({required this.onOlder, required this.onNewer});

  static const width = 2 * AppSpace.minTarget;
  final VoidCallback? onOlder;
  final VoidCallback? onNewer;

  @override
  Widget build(BuildContext context) {
    final p = context.tokens.mastReports;
    final edge = p.ink.withValues(alpha: .16);

    Widget arrow({required bool older, required VoidCallback? action}) {
      final label = older ? 'Older week' : 'Newer week';
      return IconButton(
        tooltip: label,
        onPressed: action,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(AppSpace.minTarget),
          padding: EdgeInsets.zero,
          foregroundColor: p.ink,
          disabledForegroundColor: p.ink.withValues(alpha: .34),
          shape: const RoundedRectangleBorder(borderRadius: AppShape.field),
        ),
        icon: FinanceIcon(
          FinanceGlyph.chevron,
          quarterTurns: older ? 2 : 0,
          size: 20,
        ),
      );
    }

    return Container(
      width: width,
      decoration: BoxDecoration(color: p.glass, borderRadius: AppShape.field),
      foregroundDecoration: BoxDecoration(
        borderRadius: AppShape.field,
        border: Border.all(color: edge),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              arrow(older: true, action: onOlder),
              arrow(older: false, action: onNewer),
            ],
          ),
          IgnorePointer(
            child: SizedBox(
              height: AppSpace.lg,
              child: VerticalDivider(width: 1, thickness: 1, color: edge),
            ),
          ),
        ],
      ),
    );
  }
}

/// The heading and its subtitle share a tap target. Only the dates change
/// during navigation, leaving the calendar and surrounding controls steady.
class _WeekSelector extends StatelessWidget {
  const _WeekSelector({
    required this.title,
    required this.week,
    required this.index,
    required this.total,
    required this.onPick,
  });

  final Widget title;
  final WeeklyReport week;
  final int index;
  final int total;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = t.mastReports;
    final spokenRange = formatWeekRange(
      week.weekStart,
      week.weekEnd,
      separator: ' to ',
    );
    final subtitle = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.date_range_rounded, size: 18, color: t.highlight),
        const SizedBox(width: 6),
        Flexible(
          child: _WeekDates(
            week: week,
            style: AppTypo.ticker(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: p.ink,
            ),
          ),
        ),
        if (onPick != null) ...[
          const SizedBox(width: 6),
          AyreIcon(AyreGlyph.down, size: 16, color: p.muted),
        ],
      ],
    );
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [title, const SizedBox(height: 6), subtitle],
    );

    return Semantics(
      header: true,
      button: onPick != null,
      liveRegion: true,
      excludeSemantics: true,
      label: 'Reports',
      value: total > 1
          ? '$spokenRange. ${index == 0 ? 'Latest week. ' : ''}Report ${index + 1} of $total'
          : spokenRange,
      hint: onPick == null ? null : 'Choose a week',
      onTap: onPick,
      child: onPick == null
          ? heading
          : Tooltip(
              message: 'Choose a week',
              child: PressableScale(
                onTap: onPick,
                focusColor: p.ink,
                borderRadius: AppRadius.small,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSpace.minTarget,
                  ),
                  child: heading,
                ),
              ),
            ),
    );
  }
}

class _WeekDates extends StatelessWidget {
  const _WeekDates({
    required this.week,
    required this.style,
    this.inPicker = false,
  });

  final WeeklyReport week;
  final TextStyle style;
  final bool inPicker;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, bounds) {
        final (label, dateStyle) = _fit(context, bounds.maxWidth);
        final date = AyreText(label, key: ValueKey(label), style: dateStyle);
        if (inPicker ||
            MediaQuery.disableAnimationsOf(context) ||
            !TickerMode.valuesOf(context).enabled) {
          return date;
        }
        return AnimatedSwitcher(
          duration: AppMotion.buttonPress,
          // Keep one legible date even when weeks are changed in quick succession.
          layoutBuilder: (current, _) => current ?? const SizedBox.shrink(),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation.drive(Tween(begin: 0.65, end: 1.0)),
            child: child,
          ),
          child: date,
        );
      },
    );
  }

  // Prefer full months in the mast and weekdays in the month picker.
  // Keep both years visible across New Year, even on a narrow screen.
  (String, TextStyle) _fit(BuildContext context, double width) {
    final start = week.weekStart;
    final end = week.weekEnd;
    final monthKnown = inPicker && start.year == end.year;
    final preferred = monthKnown
        ? _weekdayRange(start, end)
        : formatWeekRange(start, end);
    if (singleLineTextWidth(context, preferred, style) <= width) {
      return (preferred, style);
    }

    final short = formatWeekRange(
      start,
      end,
      abbreviated: true,
      showYear: !monthKnown,
    );
    if (singleLineTextWidth(context, short, style) <= width) {
      return (short, style);
    }
    final compact = style.copyWith(fontSize: 14);
    if (singleLineTextWidth(context, short, compact) <= width) {
      return (short, compact);
    }

    final split = formatWeekRange(
      start,
      end,
      abbreviated: true,
      showYear: !monthKnown,
      multiline: true,
    );
    return (split, style);
  }
}

class _ReportSummary extends StatelessWidget {
  const _ReportSummary({required this.stocks});

  final List<WeeklyReportStock> stocks;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final counts = <_Outcome, int>{};
    for (final stock in stocks) {
      counts.update(stock.classification, (v) => v + 1, ifAbsent: () => 1);
    }
    final missing = counts[_Outcome.unavailable] ?? 0;
    final unclassified = counts[_Outcome.unclassified] ?? 0;
    final other = missing > 0 && unclassified > 0;
    final cells = [
      (stocks.length, 'Total picks'),
      (counts[_Outcome.target] ?? 0, _Outcome.target.label),
      (counts[_Outcome.stop] ?? 0, _Outcome.stop.label),
      if (other)
        (missing + unclassified, 'Other')
      else if (missing > 0)
        (missing, _Outcome.unavailable.label)
      else if (unclassified > 0)
        (unclassified, _Outcome.unclassified.label),
    ];
    const valueSize = 21.0;
    const valueWeight = FontWeight.w800;
    const sidePadding = 6.0;
    final valueStyle = AppTypo.num(
      fontSize: valueSize,
      fontWeight: valueWeight,
    );
    final labelStyle = AppTypo.meta(t);

    Widget metric(int value, String label, {required bool stacked}) {
      final figure = Figure.static(
        value.toString(),
        fontSize: valueSize,
        fontWeight: valueWeight,
        color: label == _Outcome.target.label
            ? t.positiveText
            : label == _Outcome.stop.label
            ? t.negativeText
            : t.textPrimary,
        textAlign: stacked ? TextAlign.end : TextAlign.center,
      );
      final caption = Text(
        label,
        textAlign: stacked ? TextAlign.start : TextAlign.center,
        style: labelStyle,
      );
      return Semantics(
        label: switch (label) {
          'Total picks' => '$value recommendations',
          'Other' =>
            '$value other, $missing unavailable, $unclassified unclassified',
          _ => '$value $label',
        },
        excludeSemantics: true,
        child: stacked
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.s8,
                ),
                child: Row(
                  children: [
                    Expanded(child: caption),
                    const SizedBox(width: AppSpace.s8),
                    figure,
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: sidePadding),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    caption,
                    const SizedBox(height: AppSpace.xxs),
                    figure,
                  ],
                ),
              ),
      );
    }

    return AyreCard(
      strongShadow: true,
      notch: true,
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // A long caption may borrow space from its shorter neighbours
          // before the summary needs to stack for accessibility text.
          final available = constraints.maxWidth - (cells.length - 1);
          final minimums = [
            for (final (value, label) in cells)
              2 * sidePadding +
                  math.max(
                    singleLineTextWidth(context, value.toString(), valueStyle),
                    singleLineTextWidth(context, label, labelStyle),
                  ),
          ];
          final required = minimums.reduce((a, b) => a + b);
          if (required > available && cells.length == 4) {
            final half = (constraints.maxWidth - 1) / 2;
            final inline = cells.every(
              (cell) =>
                  singleLineTextWidth(context, cell.$1.toString(), valueStyle) +
                      singleLineTextWidth(context, cell.$2, labelStyle) +
                      AppSpace.s8 +
                      2 * AppSpace.md <=
                  half,
            );
            if (inline || minimums.every((width) => width <= half)) {
              return Column(
                children: [
                  for (final start in [0, 2]) ...[
                    if (start > 0) const HairlineDivider(),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final i in [start, start + 1]) ...[
                            if (i != start)
                              VerticalDivider(
                                width: 1,
                                thickness: 1,
                                color: t.hairline,
                              ),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: inline ? 0 : AppSpace.xs,
                                ),
                                child: metric(
                                  cells[i].$1,
                                  cells[i].$2,
                                  stacked: inline,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              );
            }
          }
          if (required > available) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (value, label)) in cells.indexed) ...[
                  if (i > 0)
                    const HairlineDivider(
                      indent: AppSpace.md,
                      endIndent: AppSpace.md,
                    ),
                  metric(value, label, stacked: true),
                ],
              ],
            );
          }
          final equalWidth = available / cells.length;
          final equal = minimums.every((width) => width <= equalWidth);
          final spare = (available - required) / cells.length;
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (value, label)) in cells.indexed) ...[
                  if (i > 0)
                    VerticalDivider(width: 1, thickness: 1, color: t.hairline),
                  SizedBox(
                    width: equal ? equalWidth : minimums[i] + spare,
                    child: metric(value, label, stacked: false),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
