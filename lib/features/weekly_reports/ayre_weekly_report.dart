import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/features/onboarding/first_use_tip.dart';
import 'package:ayre_scanner/features/recommendations/board/saved_copy_notice.dart';
import 'package:ayre_scanner/shared/animations/change_transition.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/components/ayre_stock_identity.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/icons/finance_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_masthead.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_scroll.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

part 'report_summary.dart';
part 'week_picker.dart';
part 'weekly_result_card.dart';
part 'report_skeletons.dart';
part 'report_formatting.dart';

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
    this.checkedAt,
    this.checking = false,
  });

  final List<WeeklyReport> reports;
  final int collapsedCount;
  final ScrollController? controller;
  final Future<void> Function()? onRefresh;
  final bool stale;
  final DateTime? checkedAt;
  final bool checking;

  @override
  State<WeeklyReportCard> createState() => _WeeklyReportCardState();
}

typedef _ReportLayout = ({
  int year,
  _ReportColumns columns,
  _ReportSummary summary,
});

class _WeeklyReportCardState extends State<WeeklyReportCard> {
  String? _selectedId;
  int _weekChange = 0;
  double _weekShift = 0;
  bool _showAll = false;
  int? _revealFrom;
  _ReportLayout? _layout;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_fontsChanged);
    if (!widget.stale) _revealRows(0);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_fontsChanged);
    super.dispose();
  }

  void _fontsChanged() => setState(() => _layout = null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The measurement reads the theme, default text style, accessibility
    // settings, text scaler, direction and locale from this context.
    _layout = null;
  }

  _ReportLayout _layoutFor(WeeklyReport report) {
    // Expansion doesn't change the summary or any column widths. Rows have
    // final fields, so snapshot their references to detect in-place list
    // edits as well. Date formatting depends on the week-end year.
    final layout = _layout;
    if (layout != null &&
        layout.year == report.weekEnd.year &&
        listEquals(layout.summary.stocks, report.stocks)) {
      return layout;
    }
    final stocks = List.of(report.stocks, growable: false);
    return _layout = (
      year: report.weekEnd.year,
      columns: _ReportColumns.measure(context, report, stocks),
      summary: _ReportSummary(stocks: stocks),
    );
  }

  // Only rows laid out with the new content should enter. In particular,
  // don't replay the stagger when scrolling back to a recycled card.
  void _revealRows(int start) {
    _revealFrom = start;
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealFrom = null);
  }

  int _indexIn(List<WeeklyReport> reports) {
    if (_selectedId == null) return 0;
    final i = reports.indexWhere((report) => report.id == _selectedId);
    return i < 0 ? 0 : i;
  }

  int get _index => _indexIn(widget.reports);

  @override
  void didUpdateWidget(WeeklyReportCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.reports, widget.reports)) return;
    final previousId = oldWidget.reports.isEmpty
        ? null
        : oldWidget.reports[_indexIn(oldWidget.reports)].id;
    final currentId = widget.reports.isEmpty ? null : widget.reports[_index].id;
    if (previousId != currentId) {
      _showAll = false;
      _revealFrom = null;
    }
  }

  void _select(int index) {
    if (index < 0 || index >= widget.reports.length || index == _index) return;
    setState(() {
      // Match the older/newer arrows. Data refreshes never trigger motion.
      _weekShift = index > _index ? -8 : 8;
      _weekChange++;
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
      builder: (_) =>
          _WeekPickerSheet(reports: reports, selectedIndex: selectedIndex),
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
    final layout = _layoutFor(report);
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
        overlapChild: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.stale) ...[
              SavedCopyNotice(
                label: 'Saved report',
                checking: widget.checking,
                checkedAt: widget.checkedAt,
                onRetry: widget.onRefresh,
              ),
              const SizedBox(height: AppSpace.s8),
            ],
            ChangeTransition(
              change: _weekChange,
              offset: Offset(_weekShift, 0),
              child: RepaintBoundary(child: layout.summary),
            ),
          ],
        ),
      ),
      leadingSlivers: (wrap) => [
        SliverToBoxAdapter(
          child: wrap(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpace.s13),
                if (stocks.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.s8),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpace.s8,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'RESULTS',
                            style: AppTypo.label(
                              context.tokens,
                              color: context.tokens.accentInk,
                            ),
                          ),
                        ),
                        CardLessonLink.report(
                          compact: true,
                          sourceLabel:
                              'Reports · ${formatWeekRange(report.weekStart, report.weekEnd, abbreviated: true)}',
                        ),
                      ],
                    ),
                  ),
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
            return wrap(
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpace.cardGap),
                child: Entrance(
                  index: math.max(0, offset),
                  animate: offset >= 0 && offset < 3,
                  child: WeeklyResultCard._published(
                    stock: stocks[i],
                    report: report,
                    columns: layout.columns,
                  ),
                ),
              ),
            );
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
