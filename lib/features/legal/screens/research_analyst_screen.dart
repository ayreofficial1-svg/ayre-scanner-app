import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/features/legal/legal_content.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart' show formatDisplayDate;
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'legal_document_screen.dart';

/// Research Analyst information.
///
/// The registration number and standard disclaimer come from the backend
/// (`GET /api/compliance`, driven by the `RA_REG_NUMBER` environment variable)
/// exactly as before. No placeholder is ever shown in their place: a failed
/// fetch renders [StatePanel.failed] for that block only.
///
/// Below it, the full disclosure document ([kDisclosuresDocument]) is always
/// shown from the bundled text, so the required disclosures stay available
/// offline and never depend on the network.
class ResearchAnalystScreen extends StatefulWidget {
  const ResearchAnalystScreen({super.key, required this.marketData});

  final MarketDataService marketData;

  @override
  State<ResearchAnalystScreen> createState() => _ResearchAnalystScreenState();
}

class _ResearchAnalystScreenState extends State<ResearchAnalystScreen> {
  DataResult<ComplianceInfo>? _result;
  bool _loading = true;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load(forceRefresh: false);
  }

  Future<void> _load({bool forceRefresh = true}) async {
    if (!mounted) return;
    setState(() => _loading = true);
    final request = ++_request;
    final source = _result != null
        ? widget.marketData
        : widget.marketData.withPreview<ComplianceInfo>((saved) {
            if (!mounted || request != _request) return;
            setState(() => _result = saved);
          });
    final result = await source.getComplianceInfo(forceRefresh: forceRefresh);
    if (!mounted || request != _request) return;
    setState(() {
      _result = result.keepingLastGood(_result);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final info = _result?.value;
    final saved = _loading || _result?.stale == true;

    return LegalDocumentScreen(
      document: kDisclosuresDocument,
      title: 'Research Analyst information',
      preambleTitle: 'Registration record',
      preamble: [
        if (_loading && info == null)
          Semantics(
            label: 'Loading registration details',
            liveRegion: true,
            child: const AyreCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBlock(width: 160, height: 14),
                  SizedBox(height: AppSpace.md),
                  SkeletonBlock(height: 12),
                  SizedBox(height: AppSpace.xs),
                  SkeletonBlock(height: 12),
                  SizedBox(height: AppSpace.xs),
                  SkeletonBlock(width: 220, height: 12),
                ],
              ),
            ),
          )
        else if (_result?.isEmpty == true)
          const StatePanel.empty(
            headline: 'Registration details unavailable',
            message: 'The disclosures below are still available.',
            pullToRefreshHint: false,
          )
        else if (info == null)
          StatePanel.failed(
            headline: "Couldn’t load this",
            message: "The registration details didn’t come through.",
            onRetry: _load,
          )
        else
          AyreCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _loading
                        ? 'Saved copy · Checking for updates…'
                        : saved
                        ? 'Saved copy · Couldn’t check for updates'
                        : 'Registration details from the research service',
                    style: AppTypo.hint(t, color: saved ? t.warningInk : null),
                  ),
                ),
                if (_result?.checkedAt?.toLocal() case final checked?) ...[
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    'Record checked · ${formatDisplayDate(checked)} · '
                    '${TimeOfDay.fromDateTime(checked).format(context)}',
                    style: AppTypo.caption(t),
                  ),
                ],
                const SizedBox(height: AppSpace.s13),
                Text('Registration number', style: AppTypo.meta(t)),
                const SizedBox(height: AppSpace.s8),
                AyreText(
                  info.registrationNumber,
                  selectable: true,
                  style: AppTypo.sectionTitle(t),
                ),
                const SizedBox(height: AppSpace.s13),
                AyreText(
                  info.disclaimer,
                  selectable: true,
                  style: AppTypo.reading(t),
                ),
                const SizedBox(height: AppSpace.s13),
                AyreButton(
                  label: _result?.stale == true ? 'Retry' : 'Check for updates',
                  kind: AyreButtonKind.outline,
                  busy: _loading,
                  onPressed: _loading ? null : _load,
                ),
              ],
            ),
          ),
        const ContextualLearning(LearnContext.registration),
        const SizedBox(height: AppSpace.xl),
        const HairlineDivider(),
        const SizedBox(height: AppSpace.xl),
        const SectionLabel(
          label: 'Disclosures saved with the app',
          subtitle: 'These statements are available offline and may be older than the registration record.',
        ),
      ],
    );
  }
}
