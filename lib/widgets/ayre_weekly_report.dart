import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../learning/contextual_learning.dart';
import '../services/market_models.dart';
import '../theme/app_theme.dart';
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

/// The selected published week, its full summary and its result cards.
class WeeklyReportCard extends StatefulWidget {
  const WeeklyReportCard({
    super.key,
    required this.reports,
    this.collapsedCount = 3,
    this.controller,
    this.onRefresh,
    this.stale = false,
  });

  final List<WeeklyReport> reports;
  final int collapsedCount;
  final ScrollController? controller;
  final Future<void> Function()? onRefresh;
  final bool stale;

  @override
  State<WeeklyReportCard> createState() => _WeeklyReportCardState();
}

class _WeeklyReportCardState extends State<WeeklyReportCard> {
  String? _selectedId;
  bool _showAll = false;
  late final String? _firstWeek = widget.reports.firstOrNull?.id;
  bool _changedWeek = false;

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
      _changedWeek = true;
    }
  }

  void _select(int index) {
    if (index < 0 || index >= widget.reports.length || index == _index) return;
    setState(() {
      _selectedId = widget.reports[index].id;
      _showAll = false;
      _changedWeek = true;
    });
  }

  void _openPicker() {
    final reports = widget.reports;
    final selectedIndex = _index;
    showAyreSheet<void>(
      context: context,
      builder: (_) => _WeekPickerSheet(
        reports: reports,
        selectedIndex: selectedIndex,
        onSelected: (i) {
          if (!mounted) return;
          _select(
            widget.reports.indexWhere((report) => report.id == reports[i].id),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reports = widget.reports;
    if (reports.isEmpty) return const SizedBox.shrink();

    final index = _index;
    final report = reports[index];
    final stocks = report.stocks;
    final canExpand = stocks.length > widget.collapsedCount;
    final visible = _showAll ? stocks : stocks.take(widget.collapsedCount);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final animate = !_changedWeek && report.id == _firstWeek && !widget.stale;
    final stockList = Column(
      key: ValueKey(report.id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, stock) in visible.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpace.cardGap),
          Entrance(
            index: i,
            animate: animate && i < widget.collapsedCount,
            child: WeeklyResultCard(stock: stock, report: report),
          ),
        ],
      ],
    );

    return AyreTabScroll(
      eager: true,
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
          onPick: _openPicker,
        ),
        overlapChild: _ReportSummary(stocks: stocks, animate: animate),
      ),
      children: [
        const SizedBox(height: AppSpace.s13),
        const FirstUseTip.reports(),
        const CardLessonLink.report(),
        const SizedBox(height: AppSpace.s8),
        if (widget.stale) ...[
          Semantics(
            liveRegion: true,
            child: AyreCard(
              radius: AppRadius.control,
              color: context.tokens.neutralSoft,
              padding: const EdgeInsets.all(AppSpace.s13),
              child: Text(
                'Showing the last available reports.',
                style: AppTypo.hint(context.tokens, color: context.tokens.neutralText),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s13),
        ],
        if (reduceMotion)
          stockList
        else
          AnimatedSize(
            duration: AppMotion.expand,
            curve: AppMotion.easeInOut,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: AppMotion.expand,
              switchInCurve: AppMotion.easeInOut,
              switchOutCurve: AppMotion.easeInOut,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [
                  for (final child in previous)
                    ExcludeFocus(
                      child: ExcludeSemantics(
                        child: IgnorePointer(child: child),
                      ),
                    ),
                  ?current,
                ],
              ),
              child: stockList,
            ),
          ),
        if (canExpand) ...[
          const SizedBox(height: AppSpace.s8),
          _ExpandToggle(
            expanded: _showAll,
            count: stocks.length,
            onTap: () {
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
    const tone = AyreMastTone.reports;
    final p = tone.paletteOf(t);
    final week = report;
    final status = index == 0 ? 'Latest week' : 'Earlier week';

    final titleStyle = AppTypo.pageTitle(t, color: p.ink);
    final title = Semantics(
      header: true,
      child: Text('Reports', style: titleStyle),
    );

    return AyreMasthead.tab(
      tone: tone,
      overlap: hasSummary ? AppShape.mastOverlap : 0,
      child: week == null
          ? title
          : LayoutBuilder(
              builder: (context, constraints) {
                final date = formatWeekRange(week.weekStart, week.weekEnd);
                final dateStyle = AppTypo.bodyStrong(t, color: p.ink);
                final pickerWidth = singleLineTextWidth(context, date, dateStyle) +
                    (onPick == null ? 0 : AppSpace.xs + 16);
                final titleWidth = singleLineTextWidth(context, 'Reports', titleStyle);
                final space = constraints.maxWidth - titleWidth - AppSpace.s8;
                final picker = Semantics(
                  label: '${_spokenWeekRange(week.weekStart, week.weekEnd)}. $status'
                      '${total > 1 ? ', ${index + 1} of $total' : ''}',
                  button: onPick != null,
                  onTap: onPick,
                  hint: onPick == null ? null : 'Choose a week',
                  excludeSemantics: true,
                  child: PressableScale(
                    onTap: onPick,
                    shape: AppShape.field,
                    focusColor: p.ink,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: AyreText(date, style: dateStyle)),
                          if (onPick != null) ...[
                            const SizedBox(width: AppSpace.xs),
                            FinanceIcon(
                              FinanceGlyph.chevron,
                              quarterTurns: 1,
                              size: 16,
                              color: p.ink,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
                // The week picker reaches every report even when both
                // adjacent-week shortcuts would crowd the date.
                if (space < pickerWidth) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, picker],
                  );
                }
                final shortcuts = total > 1 &&
                    space >= pickerWidth + 2 * AppSpace.minTarget;
                return Row(
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: AppSpace.s8),
                    if (shortcuts)
                      MastIconButton(
                        palette: p,
                        semanticLabel: 'Older week',
                        onTap: onOlder,
                        child: const FinanceIcon(
                          FinanceGlyph.chevron,
                          quarterTurns: 2,
                          size: 20,
                        ),
                      ),
                    picker,
                    if (shortcuts)
                      MastIconButton(
                        palette: p,
                        semanticLabel: 'Newer week',
                        onTap: onNewer,
                        child: const FinanceIcon(
                          FinanceGlyph.chevron,
                          size: 20,
                        ),
                      ),
                  ],
                );
              },
            ),
    );
  }
}

class _ReportSummary extends StatelessWidget {
  const _ReportSummary({required this.stocks, required this.animate});

  final List<WeeklyReportStock> stocks;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final unknown = stocks.where((s) => !s.targetHit && !s.stopLossHit).length;
    final cells = [
      (stocks.length, 'Recommendations'),
      (stocks.where((stock) => stock.targetHit).length, 'Exit price hit'),
      (stocks.where((stock) => stock.stopLossHit).length, 'Stop loss hit'),
      if (unknown > 0) (unknown, 'Outcome unavailable'),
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
      final figure = CountUpFigure(
        value: value.toDouble(),
        from: animate ? 0 : value.toDouble(),
        format: (number) => number.round().toString(),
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
        label: '$value $label',
        excludeSemantics: true,
        child: stacked
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.s8,
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.xxs,
                  children: [caption, figure],
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: sidePadding),
                child: Column(
                  children: [figure, const SizedBox(height: 3), caption],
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
          final cellWidth =
              (constraints.maxWidth - (cells.length - 1)) / cells.length -
              2 * sidePadding;
          final fitsInColumns = cells.every(
            (cell) =>
                singleLineTextWidth(context, cell.$1.toString(), valueStyle) <=
                    cellWidth &&
                cell.$2
                    .split(' ')
                    .every(
                      (word) =>
                          singleLineTextWidth(context, word, labelStyle) <=
                          cellWidth,
                    ),
          );
          if (!fitsInColumns) {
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
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (value, label)) in cells.indexed) ...[
                  if (i > 0)
                    VerticalDivider(width: 1, thickness: 1, color: t.hairline),
                  Expanded(child: metric(value, label, stacked: false)),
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

class _WeekPickerSheet extends StatelessWidget {
  const _WeekPickerSheet({
    required this.reports,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<WeeklyReport> reports;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final inset = t.isDark ? AppSpace.gutterOf(context) : AppSpace.lg;
    return AyreSheet(
      title: 'Choose a week',
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < reports.length; i++)
            Builder(
              builder: (context) {
                final r = reports[i];
                final selected = i == selectedIndex;
                final count = r.stocks.length;
                return Semantics(
                  button: true,
                  selected: selected,
                  child: PressableScaleRow(
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelected(i);
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpace.minTarget,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: inset,
                          vertical: AppSpace.md,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AyreText(
                                    formatWeekRange(r.weekStart, r.weekEnd),
                                    style: selected
                                        ? AppTypo.rowLabel(
                                            t,
                                            color: t.accentInk,
                                          ).copyWith(
                                            fontWeight: FontWeight.w700,
                                          )
                                        : AppTypo.rowLabel(t),
                                  ),
                                  const SizedBox(height: 2),
                                  AyreText(
                                    '$count ${count == 1 ? 'stock' : 'stocks'}'
                                    '${i == 0 ? ' · Latest' : ''}',
                                    style: AppTypo.meta(t),
                                  ),
                                ],
                              ),
                            ),
                            if (selected)
                              AyreIcon(
                                AyreGlyph.check,
                                size: 20,
                                color: t.accentInk,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

enum ReportField { identity, returns, entry, outcome, exit }

typedef ReportMarker = Widget Function(ReportField, Widget);

class WeeklyResultCard extends StatelessWidget {
  const WeeklyResultCard({
    super.key,
    required this.stock,
    required this.report,
    this.marker,
  }) : sample = false;

  const WeeklyResultCard.sample({
    super.key,
    required this.stock,
    required this.report,
  }) : sample = true,
       marker = null;

  final bool sample;
  final ReportMarker? marker;

  final WeeklyReportStock stock;
  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final loss = t.isDark ? t.negative : t.negativeText;
    final (outcome, outcomeColor) = switch (stock.outcome) {
      'target' => ('Exit price hit', t.positiveText),
      'stop_loss' => (sample ? 'Stop hit' : 'Stop loss hit', loss),
      _ => ('Outcome unavailable', t.foregroundMuted),
    };
    final name = stock.name?.trim() ?? '';
    final hasName =
        name.isNotEmpty && name.toUpperCase() != stock.symbol.toUpperCase();
    final pct = stock.profitPct;
    final pnl = stock.pnlAmount;
    final returnText = pct != null && pct.isFinite ? formatDelta(pct) : '—';
    final profitText = pnl != null && pnl.isFinite
        ? _formatSignedRupees(pnl)
        : null;
    final entry = stock.entryPrice;
    final exit = stock.exitPrice;
    final entryPrice = entry != null && entry.isFinite ? entry : null;
    final exitPrice = exit != null && exit.isFinite ? exit : null;
    final entryValue = entryPrice == null ? '—' : '₹${formatPrice(entryPrice)}';
    final exitValue = exitPrice == null ? '—' : '₹${formatPrice(exitPrice)}';
    final movement = entryPrice != null && exitPrice != null
        ? '${_compactRupees(entryPrice)} → ${_compactRupees(exitPrice)}'
        : null;

    String tradeDate(DateTime date) {
      final label = _shortDate(date, includeYear: date.year != report.weekEnd.year);
      // Keep the day and month together in both measurement and rendering.
      return t.isDark ? label.replaceFirst(' ', '\u00A0') : label;
    }

    final entryLabel = entryPrice == null
        ? 'Entry price'
        : stock.dateOfRecommendation == null
        ? 'Entry price · Week start ${tradeDate(report.weekStart)}'
        : 'Entry price · ${tradeDate(stock.dateOfRecommendation!)}';
    final exitLabel = exitPrice == null
        ? 'Exit price'
        : 'Exit price · ${tradeDate(stock.exitDate ?? report.weekEnd)}';

    final gain = t.isDark ? t.positive : t.positiveText;
    Color signedTone(num value) => !value.isFinite || value == 0
        ? t.textPrimary
        : (value > 0 ? gain : loss);

    final symbolStyle = AppTypo.rowLabel(
      t,
    ).copyWith(fontSize: 17, fontWeight: FontWeight.w800);
    final returnStyle = AppTypo.ticker(
      fontSize: 18,
      color: pct == null ? t.foregroundMuted : signedTone(pct),
    );
    final profitStyle = AppTypo.value(
      t,
      color: pnl == null ? null : signedTone(pnl),
      fontSize: 13,
    );
    final profitPerShare = profitText == null ? null : '$profitText /share';
    final identity = Row(
      children: [
        AyreInstrumentTile(
          symbol: stock.symbol,
          size: 44,
          name: hasName ? name : null,
        ),
        const SizedBox(width: AppSpace.s13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AyreText(stock.symbol, style: symbolStyle),
              if (movement != null || hasName) const SizedBox(height: 2),
              if (movement != null) AyreText(movement, style: AppTypo.meta(t)),
              if (hasName) AyreText(name, style: AppTypo.meta(t)),
            ],
          ),
        ),
      ],
    );
    final returns = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AyreText(returnText, style: returnStyle, textAlign: TextAlign.end),
        if (profitPerShare != null) ...[
          const SizedBox(height: 2),
          AyreText(profitPerShare, style: profitStyle, textAlign: TextAlign.end),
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
        value > 0 ? 'Gain' : (value < 0 ? 'Loss' : 'Change');

    final frame = _ReportStockFrame(
      summary: marker != null ? null : [
        stock.symbol,
        if (hasName) name,
        if (pct != null && pct.isFinite)
          '${changeLabel(pct)} ${pct.abs().toStringAsFixed(2)} percent',
        if (pnl != null && pnl.isFinite)
          '${changeLabel(pnl)} per share ${_compactRupees(pnl.abs())}',
        if (entryPrice == null)
          'Entry price unavailable'
        else
          '$entryLabel, $entryValue',
        outcome,
        if (exitPrice == null)
          'Exit price unavailable'
        else
          '$exitLabel, $exitValue',
      ].join(', '),
      outcomeColor: outcomeColor,
      header: LayoutBuilder(
        builder: (context, constraints) {
          // A narrow identity column can split the entry/exit pair at the
          // arrow or even mid-price. Give the existing stacked header first
          // refusal when the pair and return cannot share a row.
          final identityWidth = AyreInstrumentTile.defaultSize +
              AppSpace.s13 +
              math.max(
                singleLineTextWidth(context, stock.symbol, symbolStyle),
                movement == null
                    ? 0.0
                    : singleLineTextWidth(context, movement, AppTypo.meta(t)),
              );
          final returnWidth = math.max(
            singleLineTextWidth(context, returnText, returnStyle),
            profitPerShare == null
                ? 0.0
                : singleLineTextWidth(context, profitPerShare, profitStyle),
          );
          if (identityWidth + AppSpace.s8 + returnWidth <=
              constraints.maxWidth) {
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
              const SizedBox(height: AppSpace.s8),
              result,
            ],
          );
        },
      ),
      details: _StockDetails(
        marker: marker,
        fields: [
          (label: entryLabel, value: entryValue, color: t.textPrimary),
          (label: 'Outcome', value: outcome, color: outcomeColor),
          (label: exitLabel, value: exitValue, color: t.textPrimary),
        ],
      ),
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
    this.details,
    this.outcomeColor,
    this.summary,
  });

  final Widget header;
  final Widget? details;
  final Color? outcomeColor;
  final String? summary;

  static const double _stripeWidth = 3;
  static const double _contentStart = AppSpace.md + _stripeWidth + AppSpace.sm;
  static const _padding = EdgeInsetsDirectional.fromSTEB(
    _contentStart,
    AppSpace.s13,
    AppSpace.md,
    AppSpace.s13,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return AyreCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              Padding(
                padding: _padding,
                child: summary == null
                    ? header
                    : Semantics(
                        container: true,
                        excludeSemantics: true,
                        label: summary,
                        child: header,
                      ),
              ),
              if (outcomeColor != null)
                PositionedDirectional(
                  start: AppSpace.md,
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
          ),
          if (details case final body?) ...[
            const HairlineDivider(),
            ColoredBox(
              color: t.isDark ? t.surfaceRaised : t.surfaceSunken,
              child: Padding(
                padding: _padding,
                child: summary == null ? body : ExcludeSemantics(child: body),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StockDetails extends StatelessWidget {
  const _StockDetails({required this.fields, this.marker});

  final ReportMarker? marker;
  static const _parts = [ReportField.entry, ReportField.outcome, ReportField.exit];

  final List<({String label, String value, Color color})> fields;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTypo.meta(context.tokens);
    final valueStyle = AppTypo.ticker(fontSize: 16);

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpace.s8;
        final available = constraints.maxWidth - gap * (fields.length - 1);
        final valueWidths = [
          for (final field in fields)
            singleLineTextWidth(context, field.value, valueStyle),
        ];
        final minimums = [
          for (final (i, field) in fields.indexed)
            field.label
                .split(' ')
                .fold<double>(
                  valueWidths[i],
                  (width, word) => math.max(
                    width,
                    singleLineTextWidth(context, word, labelStyle),
                  ),
                ),
        ];
        final required = minimums.reduce((a, b) => a + b);

        if (required > available) {
          final fitsInRows = fields.indexed.every((item) {
            final (i, field) = item;
            final labelWidth = singleLineTextWidth(context, field.label, labelStyle);
            return labelWidth + gap + valueWidths[i] <= constraints.maxWidth;
          });

          Widget detail(({String label, String value, Color color}) field) {
            final label = AyreText(field.label, style: labelStyle);
            final value = AyreText(
              field.value,
              style: valueStyle.copyWith(color: field.color),
            );
            if (fitsInRows) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(child: label),
                  const SizedBox(width: gap),
                  value,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label,
                const SizedBox(height: AppSpace.xxs),
                value,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, field) in fields.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpace.s8),
                marker?.call(_parts[i], detail(field)) ?? detail(field),
              ],
            ],
          );
        }

        // Equal side columns keep the outcome centered whenever they fit.
        // Unequal amounts can borrow space before the layout has to stack.
        final sideMin = math.max(minimums.first, minimums.last);
        final sideMax = (available - minimums[1]) / 2;
        final side = math.max(sideMin, math.min(available * 5 / 16, sideMax));
        final widths = sideMin <= sideMax
            ? [side, available - side * 2, side]
            : [
                for (final minimum in minimums)
                  minimum + (available - required) / minimums.length,
              ];

        // Pair a label with its value in one tap target for the walkthrough.
        final mark = marker;
        if (mark != null) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, field) in fields.indexed) ...[
                if (i > 0) const SizedBox(width: gap),
                SizedBox(
                  width: widths[i],
                  child: mark(_parts[i], Column(
                    children: [
                      AyreText(field.label, style: labelStyle, textAlign: TextAlign.center),
                      const SizedBox(height: 3),
                      AyreText(field.value, style: valueStyle.copyWith(color: field.color),
                          textAlign: TextAlign.center),
                    ],
                  )),
                ),
              ],
            ],
          );
        }

        Widget row({required bool labels}) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, field) in fields.indexed) ...[
              if (i > 0) const SizedBox(width: gap),
              SizedBox(
                width: widths[i],
                child: AyreText(
                  labels ? field.label : field.value,
                  style: labels
                      ? labelStyle
                      : valueStyle.copyWith(color: field.color),
                  textAlign: switch (i) {
                    0 => TextAlign.start,
                    1 => TextAlign.center,
                    _ => TextAlign.end,
                  },
                ),
              ),
            ],
          ],
        );

        return Column(
          children: [
            row(labels: true),
            const SizedBox(height: 3),
            row(labels: false),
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
                expanded ? 'Show less' : 'See all $count stocks',
                style: AppTypo.ui(
                  fontSize: AppTextScale.body,
                  fontWeight: FontWeight.w700,
                  color: t.link,
                ),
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
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) const SizedBox(height: AppSpace.cardGap),
          _ReportStockFrame(
            header: const Row(
              children: [
                SkeletonBlock(
                  width: 44,
                  height: 44,
                  radius: AppRadius.iconTile,
                ),
                SizedBox(width: AppSpace.s13),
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
                SkeletonBlock(width: 60, height: 18),
              ],
            ),
            details: Row(
              children: [
                for (final alignment in [
                  AlignmentDirectional.centerStart,
                  AlignmentDirectional.center,
                  AlignmentDirectional.centerEnd,
                ])
                  Expanded(
                    child: Align(
                      alignment: alignment,
                      child: const Column(
                        children: [
                          SkeletonBlock(width: 45, height: 12),
                          SizedBox(height: AppSpace.xxs),
                          SkeletonBlock(width: 60, height: 16),
                        ],
                      ),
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

/// The week as a compact range with the year — "1 – 8 Sep 2026",
/// "28 Sep – 4 Oct 2026". When the week straddles New Year each end carries
/// its own year ("29 Dec 2026 – 4 Jan 2027"). Computed from the plain ISO
/// dates the backend sends, so the display format can change without a data
/// migration.
String formatWeekRange(DateTime start, DateTime end) {
  const dash = '\u2009–\u2009';
  if (start.year != end.year) {
    return '${_shortDate(start)}$dash${_shortDate(end)}';
  }
  if (start.month == end.month) {
    return '${start.day}$dash${end.day} ${_monthAbbrev[end.month - 1]} '
        '${end.year}';
  }
  return '${start.day} ${_monthAbbrev[start.month - 1]}$dash'
      '${end.day} ${_monthAbbrev[end.month - 1]} ${end.year}';
}

/// The long spoken form — "1st September to 8th September 2026" — used only
/// for screen-reader labels, where "1 – 8 Sep" would be read poorly.
String _spokenWeekRange(DateTime start, DateTime end) {
  if (start.year == end.year) {
    return '${_ordinalDay(start)} to ${_ordinalDay(end)} ${end.year}';
  }
  return '${_ordinalDay(start)} ${start.year} to '
      '${_ordinalDay(end)} ${end.year}';
}

const List<String> _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _monthAbbrev = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _ordinalDay(DateTime date) =>
    '${date.day}${_ordinalSuffix(date.day)} ${_monthNames[date.month - 1]}';

String _ordinalSuffix(int day) {
  if (day >= 11 && day <= 13) return 'th';
  switch (day % 10) {
    case 1:
      return 'st';
    case 2:
      return 'nd';
    case 3:
      return 'rd';
    default:
      return 'th';
  }
}

String _shortDate(DateTime date, {bool includeYear = true}) =>
    '${date.day} ${_monthAbbrev[date.month - 1]}${includeYear ? ' ${date.year}' : ''}';

String _compactRupees(num value) {
  final decimals = value == value.roundToDouble() ? 0 : 2;
  return '₹${formatPrice(value, decimals: decimals)}';
}

/// A signed rupee amount — "+₹4,200" / "−₹700". Whole-rupee amounts render
/// without decimals; anything with a fractional part keeps two, same
/// rounding [formatPrice] itself uses everywhere else.
String _formatSignedRupees(num value) {
  final sign = value > 0 ? '↑ +' : (value < 0 ? '↓ −' : '');
  return '$sign${_compactRupees(value.abs())}';
}
