import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../learning/contextual_learning.dart';
import '../services/market_models.dart';
import '../theme/app_theme.dart';
import 'app_haptics.dart';
import 'ayre_components.dart';
import 'ayre_icons.dart';
import 'finance_icons.dart';
import 'ayre_instrument_tile.dart';
import 'ayre_masthead.dart';
import 'ayre_sheet.dart';
import 'ayre_tab_scroll.dart';
import 'figure.dart';
import 'first_use_tip.dart';
import 'pressable_scale.dart';
import 'responsive.dart';

// Keep one guide below the weekly summary, outside the repeating stock list.
const _reportGuide = Padding(
  padding: EdgeInsets.only(bottom: AppSpace.s8),
  child: CardLessonLink.report(),
);

/// The selected published week, its full summary and its result cards.
class WeeklyReportCard extends StatefulWidget {
  const WeeklyReportCard({
    super.key,
    required this.reports,
    this.collapsedCount = 3,
    this.controller,
    this.onRefresh,
    this.stale = false,
    this.checking = false,
  });

  final List<WeeklyReport> reports;
  final int collapsedCount;
  final ScrollController? controller;
  final Future<void> Function()? onRefresh;
  final bool stale;
  final bool checking;

  @override
  State<WeeklyReportCard> createState() => _WeeklyReportCardState();
}

class _WeeklyReportCardState extends State<WeeklyReportCard> {
  String? _selectedId;
  bool _showAll = false;
  int? _revealFrom;

  @override
  void initState() {
    super.initState();
    if (!widget.stale) _revealRows(0);
  }

  // Only rows laid out with the new content should enter. In particular,
  // don't replay the stagger when scrolling back to a recycled card.
  void _revealRows(int start) {
    _revealFrom = start;
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealFrom = null);
  }

  int get _index {
    final i = widget.reports.indexWhere((report) => report.id == _selectedId);
    return i < 0 ? 0 : i;
  }

  @override
  void didUpdateWidget(WeeklyReportCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldIndex = oldWidget.reports.indexWhere(
      (report) => report.id == _selectedId,
    );
    final previousId = oldWidget.reports.isEmpty
        ? null
        : oldWidget.reports[oldIndex < 0 ? 0 : oldIndex].id;
    final currentId = widget.reports.isEmpty ? null : widget.reports[_index].id;
    if (previousId != currentId) {
      _showAll = false;
      _revealFrom = null;
    }
  }

  void _select(int index) {
    if (index < 0 || index >= widget.reports.length || index == _index) return;
    setState(() {
      _selectedId = widget.reports[index].id;
      _showAll = false;
      _revealFrom = null;
    });
    AppHaptics.selection(context);
  }

  Future<void> _openPicker() async {
    final reports = widget.reports;
    final selectedIndex = _index;
    final id = await showAyreSheet<String>(
      context: context,
      builder: (_) => _WeekPickerSheet(reports: reports, selectedIndex: selectedIndex),
    );
    // A refresh can change the list behind the sheet.
    if (!mounted || id == null) return;
    _select(widget.reports.indexWhere((report) => report.id == id));
  }

  @override
  Widget build(BuildContext context) {
    final reports = widget.reports;
    if (reports.isEmpty) return const SizedBox.shrink();

    final index = _index;
    final report = reports[index];
    final stocks = report.stocks;
    // Include collapsed rows so expanding the list never moves the columns.
    final columns = _ReportColumns.measure(context, report, stocks);
    final canExpand = stocks.length > widget.collapsedCount;
    final visible = _showAll
        ? stocks.length
        : math.min(stocks.length, widget.collapsedCount);

    return AyreTabScroll(
      controller: widget.controller,
      onRefresh: widget.onRefresh,
      header: AyreMastScaffold(
        mast: WeeklyReportMast(
          report: report,
          index: index,
          total: reports.length,
          hasSummary: true,
          onOlder: index < reports.length - 1 ? () => _select(index + 1) : null,
          onNewer: index > 0 ? () => _select(index - 1) : null,
          onPick: reports.length > 1 ? _openPicker : null,
        ),
        overlapChild: _ReportSummary(stocks: stocks),
      ),
      leadingSlivers: (wrap) => [
        SliverToBoxAdapter(
          child: wrap(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpace.s13),
                if (stocks.isNotEmpty) _reportGuide,
                if (widget.stale && widget.checking) ...[
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AyreChip(label: 'Saved report', tone: ChipTone.neutral),
                  ),
                  const SizedBox(height: AppSpace.s8),
                ] else if (widget.stale) ...[
                  Semantics(
                    liveRegion: true,
                    child: AyreCard(
                      radius: AppRadius.control,
                      color: context.tokens.neutralSoft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.s13,
                        vertical: AppSpace.s8,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpace.s8,
                        children: [
                          Text(
                            'Saved report · couldn’t check for updates',
                            style: AppTypo.hint(
                              context.tokens,
                              color: context.tokens.neutralText,
                            ),
                          ),
                          if (widget.onRefresh != null)
                            TextButton(
                              onPressed: widget.onRefresh,
                              child: const Text('Retry'),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s13),
                ],
                if (reports.length > 1) const FirstUseTip.reports(),
                if (visible < stocks.length) ...[
                  Text(
                    'Showing $visible of ${stocks.length} stocks',
                    style: AppTypo.meta(context.tokens),
                  ),
                  const SizedBox(height: AppSpace.s8),
                ],
              ],
            ),
          ),
        ),
        // Replace the old week immediately. Cross-fading full lists would
        // retain old prices and lay out offscreen results on every step.
        SliverList.builder(
          key: ValueKey(report.id),
          itemCount: visible,
          itemBuilder: (context, i) {
            final offset = i - (_revealFrom ?? visible);
            return wrap(Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpace.cardGap),
              child: Entrance(
                index: math.max(0, offset),
                animate: offset >= 0 && offset < 3,
                child: WeeklyResultCard._published(
                  stock: stocks[i],
                  report: report,
                  columns: columns,
                ),
              ),
            ));
          },
        ),
      ],
      children: [
        if (canExpand) ...[
          const SizedBox(height: AppSpace.s8),
          _ExpandToggle(
            expanded: _showAll,
            count: stocks.length,
            onTap: () {
              if (!_showAll) _revealRows(widget.collapsedCount);
              setState(() => _showAll = !_showAll);
            },
          ),
        ],
      ],
    );
  }
}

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
          ? Semantics(header: true, child: title)
          : LayoutBuilder(
              builder: (context, bounds) {
                // The week buttons stay put when the date changes length.
                final titleWidth = singleLineTextWidth(context, 'Reports', titleStyle);
                final shortcuts = total > 1 &&
                    bounds.maxWidth >= titleWidth + AppSpace.sm + _WeekStepper.width;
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
    final spokenRange = formatWeekRange(week.weekStart, week.weekEnd, separator: ' to ');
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
                  constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
                  child: heading,
                ),
              ),
            ),
    );
  }
}

class _WeekDates extends StatelessWidget {
  const _WeekDates({required this.week, required this.style, this.inPicker = false});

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
    if (singleLineTextWidth(context, short, style) <= width) return (short, style);
    final compact = style.copyWith(fontSize: 14);
    if (singleLineTextWidth(context, short, compact) <= width) return (short, compact);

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
    final unknown = stocks.where((s) => !s.targetHit && !s.stopLossHit).length;
    final cells = [
      (stocks.length, 'Total picks'),
      (stocks.where((stock) => stock.targetHit).length, 'Target hit'),
      (stocks.where((stock) => stock.stopLossHit).length, 'Stop loss hit'),
      if (unknown > 0) (unknown, 'Unclassified'),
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
        textAlign: stacked ? TextAlign.end : TextAlign.center,
      );
      final caption = Text(
        label,
        textAlign: stacked ? TextAlign.start : TextAlign.center,
        style: labelStyle,
      );
      return Semantics(
        label: label == 'Total picks' ? '$value recommendations' : '$value $label',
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
                  children: [figure, const SizedBox(height: AppSpace.xxs), caption],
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
              2 * sidePadding + math.max(
                singleLineTextWidth(context, value.toString(), valueStyle),
                singleLineTextWidth(context, label, labelStyle),
              ),
          ];
          final required = minimums.reduce((a, b) => a + b);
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

// ─── Week picker ───────────────────────────────────────────────────────────

class _WeekPickerSheet extends StatefulWidget {
  const _WeekPickerSheet({required this.reports, required this.selectedIndex});

  final List<WeeklyReport> reports;
  final int selectedIndex;

  @override
  State<_WeekPickerSheet> createState() => _WeekPickerSheetState();
}

class _WeekPickerSheetState extends State<_WeekPickerSheet> {
  // Only offer months with published reports. A week belongs to its start month.
  final _months = <DateTime, List<WeeklyReport>>{};
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    for (final (i, report) in widget.reports.indexed) {
      final start = report.weekStart;
      final month = DateTime(start.year, start.month);
      (_months[month] ??= []).add(report);
      if (i == widget.selectedIndex) _month = month;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dates = MaterialLocalizations.of(context);
    final selected = widget.reports[widget.selectedIndex];
    final months = _months.keys.toList();
    final index = months.indexOf(_month);
    final weeks = _months[_month]!;
    final monthStyle = AppTypo.rowLabel(t, color: t.accentInk);

    Widget monthButton(int offset) {
      final next = index + offset;
      return IconButton(
        tooltip: offset > 0 ? 'Earlier month' : 'Later month',
        onPressed: next < 0 || next >= months.length
            ? null
            : () => setState(() => _month = months[next]),
        icon: FinanceIcon(FinanceGlyph.chevron, quarterTurns: offset > 0 ? 2 : 0, size: 18),
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppSpace.minTarget),
          foregroundColor: t.accentInk,
          disabledForegroundColor: t.textDisabled.withValues(alpha: .45),
        ),
      );
    }

    return AyreSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Choose a week', style: AppTypo.sectionTitle(t)),
                ),
              ),
              IconButton(
                tooltip: dates.closeButtonTooltip,
                onPressed: () => Navigator.of(context).pop(),
                icon: AyreIcon(AyreGlyph.close, color: t.foregroundMuted),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          for (final (label, report) in [
            ('Selected', selected),
            ('Latest', widget.reports.first),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s8),
              child: AyreText(
                '$label · ${formatWeekRange(report.weekStart, report.weekEnd, abbreviated: true)}',
                style: AppTypo.body(t),
              ),
            ),
          if (months.length > 1)
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.sheetOption,
                borderRadius: AppShape.field,
              ),
              child: Row(
                children: [
                  monthButton(1),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<DateTime>(
                        value: _month,
                        isExpanded: true,
                        alignment: Alignment.center,
                        borderRadius: AppShape.field,
                        itemHeight: null,
                        menuMaxHeight: MediaQuery.sizeOf(context).height * .5,
                        dropdownColor: t.surface,
                        icon: AyreIcon(AyreGlyph.down, size: 16, color: t.accentInk),
                        items: [
                          for (final month in months)
                            DropdownMenuItem(
                              value: month,
                              alignment: Alignment.center,
                              child: AyreText(
                                dates.formatMonthYear(month),
                                style: monthStyle,
                                textAlign: TextAlign.center,
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _month = value);
                        },
                      ),
                    ),
                  ),
                  monthButton(-1),
                ],
              ),
            )
          else
            AyreText(dates.formatMonthYear(_month), style: monthStyle),
          const SizedBox(height: AppSpace.s13),
          for (final (i, week) in weeks.indexed) ...[
            if (i > 0 && week.id != selected.id && weeks[i - 1].id != selected.id)
              const HairlineDivider(indent: AppSpace.md, endIndent: AppSpace.md),
            _WeekOption(
              week: week,
              selected: week.id == selected.id,
              latest: week.id == widget.reports.first.id,
            ),
          ],
          if (index > 0 || widget.selectedIndex > 0) ...[
            const SizedBox(height: AppSpace.xs),
            TextButton(
              onPressed: () => Navigator.of(context).pop(widget.reports.first.id),
              child: const Text('Go to latest week'),
            ),
          ],
        ],
      ),
    );
  }
}

class _WeekOption extends StatelessWidget {
  const _WeekOption({required this.week, required this.selected, required this.latest});

  final WeeklyReport week;
  final bool selected;
  final bool latest;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final count = week.stocks.length;
    final range = formatWeekRange(week.weekStart, week.weekEnd, separator: ' to ');
    final detail = '$count ${count == 1 ? 'stock' : 'stocks'}';
    final ink = selected ? t.accentInk : t.textPrimary;
    void choose() => Navigator.of(context).pop(week.id);

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      label: '$range, $detail${latest ? ', latest week' : ''}',
      onTap: choose,
      child: PressableScale(
        onTap: choose,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
          decoration: BoxDecoration(
            color: selected ? t.accentSoft : Colors.transparent,
            borderRadius: AppShape.field,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _WeekDates(
                      week: week,
                      inPicker: true,
                      style: AppTypo.ticker(fontSize: 15, height: 1.35, color: ink),
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    Wrap(
                      spacing: AppSpace.xs,
                      runSpacing: AppSpace.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AyreText(detail, style: AppTypo.meta(t)),
                        if (latest)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: t.highlight,
                                  shape: BoxShape.circle,
                                ),
                                child: const SizedBox.square(dimension: 5),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Latest week',
                                  style: AppTypo.fieldLabel(t, color: t.accentInk),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              if (selected)
                Container(
                  width: AppSpace.xl,
                  height: AppSpace.xl,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: t.accent),
                  child: AyreIcon(AyreGlyph.check, size: 16, color: t.onAccent),
                )
              else
                AyreIcon(AyreGlyph.forward, size: 20, color: t.foregroundMuted),
            ],
          ),
        ),
      ),
    );
  }
}

enum ReportField { identity, returns, entry, outcome, exit }

typedef ReportMarker = Widget Function(ReportField, Widget);

const _missingPerShare = 'Amount per share unavailable';
const _detailGap = AppSpace.xs;

TextStyle _symbolStyle(AppThemeTokens t) =>
    AppTypo.display(fontSize: 17, height: 1.3, color: t.textPrimary);
TextStyle _returnStyle(Color color) => AppTypo.ticker(
  fontSize: 18,
  fontWeight: FontWeight.w800,
  height: 1.3,
  color: color,
);
TextStyle _perShareStyle(Color color) =>
    AppTypo.ticker(fontSize: 14, height: 1.4, color: color);
TextStyle _detailStyle(AppThemeTokens t) =>
    AppTypo.value(t, fontSize: 16).copyWith(height: 1.35);

typedef _ReportDetail = ({String label, String value, String? date, Color color});

/// Keep displayed strings and width calculations on the same formatting path.
extension _ReportValues on WeeklyReportStock {
  num? get percent => profitPct?.isFinite == true ? profitPct : null;
  num? get amount => pnlAmount?.isFinite == true ? pnlAmount : null;
  num? get entry => entryPrice?.isFinite == true ? entryPrice : null;
  num? get exit => exitPrice?.isFinite == true ? exitPrice : null;
  String get company => name?.trim() ?? '';
  bool get hasCompany =>
      company.isNotEmpty && company.toUpperCase() != symbol.toUpperCase();
  String get returnText =>
      percent == null ? 'Return —' : _reportPercent(percent!);
  String get perShare => amount == null
      ? '— per share'
      : '${_formatSignedRupees(amount!)} per share';
  String? get movement => entry != null && exit != null
      ? '${_compactRupees(entry!)} → ${_compactRupees(exit!)}'
      : null;

  List<_ReportDetail> details(WeeklyReport report, AppThemeTokens t) {
    String price(num? value) =>
        value == null ? '—' : '₹${formatPrice(value)}';
    String date(DateTime? value) => value == null
        ? 'No date'
        : formatDisplayDate(
            value,
            includeYear: value.year != report.weekEnd.year,
          );
    final (result, ink) = switch (outcome) {
      'target' => ('Target hit', t.positiveText),
      'stop_loss' => ('Stop loss hit', t.negativeText),
      _ when percent != null || amount != null =>
        ('Unclassified', t.foregroundMuted),
      _ => ('Unavailable', t.foregroundMuted),
    };
    return [
      (
        label: 'Entry price',
        value: price(entry),
        date: date(dateOfRecommendation),
        color: t.textPrimary,
      ),
      (label: 'Outcome', value: result, date: null, color: ink),
      (
        label: 'Exit price',
        value: price(exit),
        date: date(exitDate),
        color: t.textPrimary,
      ),
    ];
  }
}

/// Share widths only for the lower price grid. One long company name must
/// never displace the return on another stock's header.
class _ReportColumns {
  _ReportColumns.measure(
    BuildContext context,
    WeeklyReport report,
    Iterable<WeeklyReportStock> stocks,
  ) {
    final t = context.tokens;
    final labelStyle = AppTypo.fieldLabel(t, color: t.foregroundMuted);
    final dateStyle = AppTypo.valueSmall(t).copyWith(height: 1.4);
    final valueStyle = _detailStyle(t);
    final widths = <(String, TextStyle), double>{};
    double width(String text, TextStyle style) => widths.putIfAbsent(
      (text, style),
      () => singleLineTextWidth(context, text, style),
    );
    for (final stock in stocks) {
      for (final (i, field) in stock.details(report, t).indexed) {
        final caption = math.max(
          width(field.label, labelStyle),
          field.date == null ? 0.0 : width(field.date!, dateStyle),
        );
        final value = width(field.value, valueStyle);
        final requiredWidth = math.max(caption, value);
        if (i == 1) {
          middle = math.max(middle, requiredWidth);
        } else {
          side = math.max(side, requiredWidth);
        }
        inline = math.max(inline, caption + _detailGap + value);
      }
    }
  }

  double side = 0;
  double middle = 0;
  double inline = 0;
}

class WeeklyResultCard extends StatelessWidget {
  const WeeklyResultCard({
    super.key,
    required this.stock,
    required this.report,
    this.marker,
  }) : sample = false,
       _columns = null;

  const WeeklyResultCard._published({
    required this.stock,
    required this.report,
    required _ReportColumns this._columns,
  }) : sample = false,
       marker = null;

  const WeeklyResultCard.sample({
    super.key,
    required this.stock,
    required this.report,
  }) : sample = true,
       _columns = null,
       marker = null;

  final _ReportColumns? _columns;
  final bool sample;
  final ReportMarker? marker;

  final WeeklyReportStock stock;
  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final loss = t.negativeText;
    final pct = stock.percent;
    final pnl = stock.amount;
    final name = stock.company;
    final hasName = stock.hasCompany;
    final movement = stock.movement;
    final returnText = stock.returnText;
    final profitPerShare = stock.perShare;
    final fields = stock.details(report, t);
    final outcome = fields[1].value;
    final outcomeColor = fields[1].color;
    final entryValue = fields.first.value;
    final exitValue = fields.last.value;
    final gain = t.positiveText;
    Color signedTone(num value) => !value.isFinite || value == 0
        ? t.textPrimary
        : (value > 0 ? gain : loss);

    final published = !sample && marker == null;
    final symbolStyle = _symbolStyle(t);
    final returnStyle = _returnStyle(
      pct == null ? t.foregroundMuted : signedTone(pct),
    );
    final secondaryStyle = AppTypo.meta(t);
    final profitStyle = _perShareStyle(
      pnl == null ? t.foregroundMuted : signedTone(pnl),
    );
    final identity = Row(
      children: [
        AyreInstrumentTile(
          symbol: stock.symbol,
          name: hasName ? name : null,
          size: published ? AppSpace.s34 : AyreInstrumentTile.defaultSize,
        ),
        SizedBox(width: published ? AppSpace.s8 : AppSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AyreText(stock.symbol, style: symbolStyle),
              if (hasName) ...[
                const SizedBox(height: 2),
                AyreText(name, style: secondaryStyle),
              ] else if (marker != null && movement != null) ...[
                const SizedBox(height: 2),
                AyreText(movement, style: secondaryStyle),
              ],
            ],
          ),
        ),
      ],
    );
    final percentText = AyreText(
      returnText,
      style: returnStyle,
      textAlign: TextAlign.end,
      semanticsLabel: pct == null ? 'Return unavailable' : null,
    );
    final amountText = AyreText(
      profitPerShare,
      style: profitStyle,
      textAlign: TextAlign.end,
      semanticsLabel: pnl == null ? _missingPerShare : null,
    );
    final returns = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        percentText,
        if (pnl != null || marker == null) ...[
          const SizedBox(height: AppSpace.xxs),
          amountText,
        ],
      ],
    );
    const sampleChip = AyreChip(label: 'Sample', tone: ChipTone.neutral);
    if (sample) {
      return _ReportStockFrame(
        summary: [
          'Sample, not a real result',
          hasName ? name : stock.symbol,
          outcome,
          if (movement != null) 'Entry price $entryValue, exit price $exitValue',
        ].join(', '),
        outcomeColor: outcomeColor,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.s8,
              runSpacing: AppSpace.xs,
              children: [
                AyreText(hasName ? name : stock.symbol, style: symbolStyle),
                sampleChip,
              ],
            ),
            const SizedBox(height: AppSpace.s8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.s8,
              runSpacing: AppSpace.xs,
              children: [
                Text(outcome, style: AppTypo.bodyStrong(t, color: outcomeColor)),
                if (movement != null) AyreText(movement, style: AppTypo.value(t)),
              ],
            ),
          ],
        ),
      );
    }
    final header = marker?.call(
      ReportField.identity,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [sampleChip, const SizedBox(height: AppSpace.xs), identity],
      ),
    ) ?? identity;
    final result = marker?.call(ReportField.returns, returns) ?? returns;
    String changeLabel(num value) =>
        value > 0 ? 'Gain' : (value < 0 ? 'Loss' : 'No change');

    final widths = _columns ?? _ReportColumns.measure(context, report, [stock]);
    final frame = _ReportStockFrame(
      published: published,
      summary: marker != null
          ? null
          : [
              stock.symbol,
              if (hasName) name,
              if (pct != null)
                '${changeLabel(pct)} ${_absoluteDelta(pct, percent: true)}'
              else
                'Return unavailable',
              if (pnl != null)
                '${changeLabel(pnl)} per share '
                    '${_absoluteDelta(pnl, percent: false)}'
              else
                _missingPerShare,
              if (stock.entry == null)
                'Entry price unavailable, ${fields.first.date}'
              else
                'Entry price, $entryValue, ${fields.first.date}',
              'Outcome, $outcome',
              if (stock.exit == null)
                'Exit price unavailable, ${fields.last.date}'
              else
                'Exit price, $exitValue, ${fields.last.date}',
            ].join(', '),
      outcomeColor: outcomeColor,
      header: LayoutBuilder(
        builder: (context, constraints) {
          final returnWidth = math.max(
            singleLineTextWidth(context, returnText, returnStyle),
            singleLineTextWidth(context, profitPerShare, profitStyle),
          );
          const gapsAndLogo = AppSpace.s34 + 2 * AppSpace.s8;
          final nameRoom = constraints.maxWidth - gapsAndLogo - returnWidth;
          final symbolWidth = singleLineTextWidth(
            context,
            stock.symbol,
            symbolStyle,
          );
          // Reserve the two signed values first. Allow a long ticker or
          // company to wrap without forcing all other rows into a new layout.
          final minimumName = math.min(
            symbolWidth,
            MediaQuery.textScalerOf(context).scale(17) * 5,
          );
          if (published && nameRoom >= minimumName) {
            return Row(
              children: [
                Expanded(child: header),
                const SizedBox(width: AppSpace.s8),
                SizedBox(width: returnWidth, child: result),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: AppSpace.xs),
              result,
            ],
          );
        },
      ),
      details: _StockDetails(marker: marker, fields: fields, widths: widths),
    );
    if (marker == null) return frame;
    return Semantics(
      container: true,
      label: 'Sample, not a real result',
      child: frame,
    );
  }
}

class _ReportStockFrame extends StatelessWidget {
  const _ReportStockFrame({
    required this.header,
    this.published = false,
    this.details,
    this.outcomeColor,
    this.summary,
  });

  final Widget header;
  final bool published;
  final Widget? details;
  final Color? outcomeColor;
  final String? summary;

  static const double _stripeWidth = 3;
  static const double _contentStart = AppSpace.md + _stripeWidth + AppSpace.xs;
  static const _padding = EdgeInsetsDirectional.fromSTEB(
    _contentStart,
    AppSpace.s13,
    AppSpace.md,
    AppSpace.s13,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    // Only the details sit on the tinted background in a published report.
    final fill = Color.lerp(t.surface, t.positiveSoft, .60)!;
    final edge = Color.lerp(fill, t.foregroundMuted, .19)!;
    Widget withStripe(Widget child, {required bool inDetails}) {
      if (outcomeColor == null || inDetails != published) return child;
      return Stack(
        children: [
          child,
          PositionedDirectional(
            start: inDetails ? AppSpace.sectionLabelBelow : AppSpace.md,
            top: AppSpace.s13,
            bottom: AppSpace.s13,
            width: _stripeWidth,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: outcomeColor,
                borderRadius: BorderRadius.circular(_stripeWidth),
              ),
            ),
          ),
        ],
      );
    }

    final top = Padding(
      padding: published ? const EdgeInsets.all(AppSpace.s13) : _padding,
      child: summary == null
          ? header
          : Semantics(
              container: true,
              excludeSemantics: true,
              label: summary,
              child: header,
            ),
    );

    return AyreCard(
      color: fill,
      borderColor: edge,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (published)
            ColoredBox(color: t.surface, child: top)
          else
            withStripe(top, inDetails: false),
          if (details case final body?) ...[
            if (!published)
              Divider(
                height: 1,
                thickness: 1,
                color: edge,
                indent: AppSpace.md,
                endIndent: AppSpace.md,
              ),
            withStripe(
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.s13,
                ),
                child: summary == null ? body : ExcludeSemantics(child: body),
              ),
              inDetails: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _StockDetails extends StatelessWidget {
  const _StockDetails({
    required this.fields,
    required this.widths,
    this.marker,
  });

  final ReportMarker? marker;
  static const _parts = [
    ReportField.entry,
    ReportField.outcome,
    ReportField.exit,
  ];
  final List<_ReportDetail> fields;
  final _ReportColumns widths;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final labelStyle = AppTypo.fieldLabel(t, color: t.foregroundMuted);
    final dateStyle = AppTypo.valueSmall(t).copyWith(height: 1.4);
    const gap = _detailGap;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns =
            marker == null &&
            widths.side * 2 + widths.middle + 2 * gap <= width;
        // Keep the two prices on one baseline even when the outcome
        // needs its own row. At very large sizes, switch to a list.
        final paired =
            !columns && marker == null && widths.side * 2 + gap <= width;
        final inline = !columns && widths.inline <= width;
        Widget detail(int i, {bool line = false}) {
          final field = fields[i];
          final align = switch (i) {
            _ when line || (!columns && !paired) => TextAlign.start,
            0 => TextAlign.start,
            1 => TextAlign.center,
            _ => TextAlign.end,
          };
          final label = AyreText(
            field.label,
            style: labelStyle,
            textAlign: align,
          );
          final value = AyreText(
            field.value,
            style: _detailStyle(t).copyWith(color: field.color),
            semanticsLabel: field.value == '—' ? 'Unavailable' : null,
            textAlign: line ? TextAlign.end : align,
          );
          final caption = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              label,
              if (!line) ...[const SizedBox(height: AppSpace.xxs), value],
              if (field.date case final date?) ...[
                const SizedBox(height: 2),
                AyreText(date, style: dateStyle, textAlign: align),
              ],
            ],
          );
          final body = line
              ? Row(
                  children: [
                    Expanded(child: caption),
                    const SizedBox(width: gap),
                    value,
                  ],
                )
              : caption;
          return marker?.call(_parts[i], body) ?? body;
        }

        // The middle stays on the card's centerline even for unequal prices.
        if (columns) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: detail(0)),
              const SizedBox(width: gap),
              SizedBox(width: widths.middle, child: detail(1)),
              const SizedBox(width: gap),
              Expanded(child: detail(2)),
            ],
          );
        }
        if (paired) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: detail(0)),
                  const SizedBox(width: gap),
                  Expanded(child: detail(2)),
                ],
              ),
              const SizedBox(height: AppSpace.sm),
              detail(1, line: inline),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < fields.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpace.sm),
              detail(i, line: inline),
            ],
          ],
        );
      },
    );
  }
}

// ─── See all ───────────────────────────────────────────────────────────────

/// "See all N stocks" / "Show less" — an in-place expand of the same week.
/// 48pt tall target.
class _ExpandToggle extends StatelessWidget {
  const _ExpandToggle({
    required this.expanded,
    required this.count,
    required this.onTap,
  });

  final bool expanded;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      expanded: expanded,
      child: PressableScaleRow(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
              child: AyreText(
                expanded
                    ? 'Show less'
                    : count == 1 ? 'See 1 stock' : 'See all $count stocks',
                style: AppTypo.ui(
                  fontSize: AppTextScale.body,
                  fontWeight: FontWeight.w700,
                  color: t.link,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Skeleton ──────────────────────────────────────────────────────────────

class WeeklyReportSummarySkeleton extends StatelessWidget {
  const WeeklyReportSummarySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AyreCard(
      strongShadow: true,
      notch: true,
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++)
            const Expanded(
              child: Column(
                children: [
                  SkeletonBlock(width: 26, height: 21),
                  SizedBox(height: 3),
                  SkeletonBlock(width: 55, height: 12),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class WeeklyReportSkeleton extends StatelessWidget {
  const WeeklyReportSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _reportGuide,
      SkeletonGroup(child: _stockPlaceholders()),
    ],
  );

  Widget _stockPlaceholders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) const SizedBox(height: AppSpace.cardGap),
          _ReportStockFrame(
            published: true,
            header: const Row(
              children: [
                SkeletonBlock(
                  width: AppSpace.s34,
                  height: AppSpace.s34,
                  radius: AppRadius.iconTile,
                ),
                SizedBox(width: AppSpace.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBlock(width: 85, height: 16),
                      SizedBox(height: AppSpace.xxs),
                      SkeletonBlock(width: 96, height: 12),
                    ],
                  ),
                ),
                SizedBox(width: AppSpace.s8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SkeletonBlock(width: 63, height: 18),
                    SizedBox(height: AppSpace.xxs),
                    SkeletonBlock(width: 88, height: 14),
                  ],
                ),
              ],
            ),
            details: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final alignment in [
                  CrossAxisAlignment.start,
                  CrossAxisAlignment.center,
                  CrossAxisAlignment.end,
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: alignment,
                      children: [
                        const SkeletonBlock(width: 54, height: 12),
                        const SizedBox(height: AppSpace.xxs),
                        const SkeletonBlock(width: 68, height: 16),
                        if (alignment != CrossAxisAlignment.center) ...[
                          const SizedBox(height: AppSpace.xxs),
                          const SkeletonBlock(width: 36, height: 12),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Formatting ────────────────────────────────────────────────────────────

/// One day, one month, and cross-year weeks share the same day-first style.
String formatWeekRange(
  DateTime start,
  DateTime end, {
  bool abbreviated = false,
  bool showYear = true,
  bool multiline = false,
  String separator = ' – ',
}) {
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  String date(DateTime value, {required bool year}) {
    if (abbreviated) return formatDisplayDate(value, includeYear: year);
    final day = '${value.day} ${months[value.month - 1]}';
    return year ? '$day ${value.year}' : day;
  }

  final crossYear = start.year != end.year;
  final last = date(end, year: showYear || crossYear);
  if (DateUtils.isSameDay(start, end)) return last;
  if (DateUtils.isSameMonth(start, end)) {
    // On two lines, keep the day span together above the month and year.
    final endLabel = multiline ? last.replaceFirst(' ', '\n') : last;
    return '${start.day}$separator$endLabel';
  }
  final first = date(start, year: crossYear);
  return multiline ? '$first\nto $last' : '$first$separator$last';
}

String _weekdayRange(DateTime start, DateTime end) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  String date(DateTime value) =>
      '${days[value.weekday - 1]}, ${formatDisplayDate(value, includeYear: false)}';
  if (DateUtils.isSameDay(start, end)) return date(start);
  return '${date(start)} – ${date(end)}';
}

String _compactRupees(num value) {
  final decimals = value == value.roundToDouble() ? 0 : 2;
  return '₹${formatPrice(value, decimals: decimals)}';
}

String _absoluteDelta(num value, {required bool percent}) {
  if (value != 0 && value.abs() < 0.01) {
    return percent ? 'less than 0.01%' : 'less than ₹0.01';
  }
  return percent
      ? '${value.abs().toStringAsFixed(2)}%'
      : _compactRupees(value.abs());
}

String _reportPercent(num value) {
  if (value != 0 && value.abs() < 0.01) {
    return value > 0 ? 'Gain <0.01%' : 'Loss <0.01%';
  }
  return formatDelta(value);
}

/// A signed rupee amount — "+₹4,200" / "−₹700". Whole-rupee amounts render
/// without decimals; anything with a fractional part keeps two, same
/// rounding [formatPrice] itself uses everywhere else.
String _formatSignedRupees(num value) {
  if (value != 0 && value.abs() < 0.01) {
    return value > 0 ? 'Gain <₹0.01' : 'Loss <₹0.01';
  }
  final sign = value > 0 ? '+' : (value < 0 ? '−' : '');
  return '$sign${_compactRupees(value.abs())}';
}
