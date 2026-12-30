import 'package:flutter/material.dart';

import 'package:ayre_scanner/core/lifecycle/app_lifecycle.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_masthead.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_scroll.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'ayre_weekly_report.dart';

/// Reports — the admin-entered Weekly Report (§A.3), as a tab of its own.
///
/// Owns the `GET /api/weekly-report` fetch. [WeeklyReportCard] draws its own
/// "Weekly Report" heading, week switcher and stock cards, so this tab adds
/// only the frame, pull-to-refresh and the loading / failed / empty states.
class WeeklyReportsTab extends StatefulWidget {
  const WeeklyReportsTab({
    super.key,
    required this.marketData,
    this.active = true,
    this.scrollController,
  });

  final MarketDataService marketData;

  /// Whether this is the tab currently showing in the shell's
  /// [IndexedStack]; loading is deferred until it is first selected.
  final bool active;

  /// Optional controller for the tab's scroll view (A2: re-tap scrolls to
  /// top). Null keeps the previous behaviour.
  final ScrollController? scrollController;

  @override
  State<WeeklyReportsTab> createState() => _WeeklyReportsTabState();
}

class _WeeklyReportsTabState extends State<WeeklyReportsTab> {
  DataResult<List<WeeklyReport>>? _result;
  int _request = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.active) _load();
    AppLifecycleService.instance.addListener(_onAppResumed);
  }

  /// Reloads silently if the app was away long enough for the report to be
  /// out of date.
  void _onAppResumed() {
    if (!mounted || !widget.active || _result == null) return;
    if (AppLifecycleService.instance.lastAway < const Duration(seconds: 30)) {
      return;
    }
    _load();
  }

  @override
  void dispose() {
    AppLifecycleService.instance.removeListener(_onAppResumed);
    super.dispose();
  }

  @override
  void didUpdateWidget(WeeklyReportsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active) {
      _load();
    }
  }

  Future<void> _refresh() => _load(forceRefresh: true);

  Future<void> _load({bool forceRefresh = false}) async {
    final request = ++_request;
    if (!_loading &&
        (_result?.isFailed == true ||
            _result?.stale == true ||
            _result?.isEmpty == true ||
            _result?.value?.isEmpty == true)) {
      setState(() => _loading = true);
    }
    final source = _result != null
        ? widget.marketData
        : widget.marketData.withPreview<List<WeeklyReport>>((saved) {
            if (!mounted || request != _request || !_loading) return;
            // This is a disk preview. The request is still in flight.
            setState(() => _result = saved);
          });
    final incoming = await source.getWeeklyReports(forceRefresh: forceRefresh);
    if (!mounted || request != _request) return;
    // Returning to a tab can find exactly the saved list already on screen.
    // A manual refresh, preview or change in freshness still gets its update.
    final current = _result;
    if (!forceRefresh && !_loading && current != null &&
        incoming.isReady && identical(incoming.value, current.value) &&
        incoming.checkedAt == current.checkedAt &&
        incoming.etag == current.etag && incoming.stale == current.stale) {
      return;
    }
    setState(() {
      _result = incoming.keepingLastGood(current);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) => AyreLoadingFrame(
    loading: widget.active && _loading,
    semanticsLabel: 'Updating weekly reports',
    child: _content(_result),
  );

  Widget _content(DataResult<List<WeeklyReport>>? result) {
    final reports = result?.value;
    if (reports != null && reports.isNotEmpty) {
      return WeeklyReportCard(
        reports: reports,
        controller: widget.scrollController,
        onRefresh: _refresh,
        stale: result!.stale,
        checkedAt: result.checkedAt,
        checking: _loading,
      );
    }

    return AyreTabScroll(
      controller: widget.scrollController,
      onRefresh: _refresh,
      header: result == null
          ? const AyreMastScaffold(
              mast: WeeklyReportMast(hasSummary: true),
              overlapChild: WeeklyReportSummarySkeleton(),
            )
          : const WeeklyReportMast(),
      children: [
        const SizedBox(height: AppSpace.s13),
        if (result == null || (_loading && result.stale))
          const WeeklyReportSkeleton()
        else if (result.isFailed || result.stale)
          StatePanel.failed(
            primaryAction: true,
            headline: 'Weekly report didn’t load',
            message: 'Pull down or try again in a moment.',
            onRetry: _refresh,
            retrying: _loading,
          )
        else
          StatePanel.empty(
            primaryAction: true,
            headline: 'No weekly reports yet',
            glyph: AyreGlyph.report,
            message: 'The first report will appear here when it’s published. '
                'Pull down to check again.',
            onRetry: _refresh,
            retryLabel: 'Refresh',
            retrying: _loading,
          ),
      ],
    );
  }
}
