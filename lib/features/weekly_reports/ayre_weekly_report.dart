import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/features/onboarding/first_use_tip.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/components/ayre_instrument_tile.dart';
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
