import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/features/legal/legal_content.dart';
import 'package:ayre_scanner/features/legal/screens/grievance_screen.dart';
import 'package:ayre_scanner/features/legal/screens/privacy_policy_screen.dart';
import 'package:ayre_scanner/features/legal/screens/research_analyst_screen.dart';
import 'package:ayre_scanner/features/legal/screens/risk_disclosure_screen.dart';
import 'package:ayre_scanner/features/legal/screens/terms_screen.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_flow.dart';
import 'package:ayre_scanner/features/settings/settings_screen.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// FAQ. Questions and answers live in `lib/features/legal/legal_content.dart`
/// ([kLegalFaqs]); this screen only lays them out as expandable rows.
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key, this.marketData, this.onOpenReports});

  final MarketDataService? marketData;
  final VoidCallback? onOpenReports;

  Widget _link(BuildContext context, FaqLink link) {
    void open(Widget screen, {bool fullScreen = false}) {
      Navigator.of(
        context,
        rootNavigator: fullScreen,
      ).push(terminalRoute<void>(builder: (_) => screen));
    }

    final (String label, VoidCallback? action) = switch (link) {
      FaqLink.intro => (
        'Replay introduction',
        () => open(const OnboardingFlow.replay(), fullScreen: true),
      ),
      FaqLink.analyst => (
        'Registration and disclosures',
        marketData == null
            ? null
            : () => open(ResearchAnalystScreen(marketData: marketData!)),
      ),
      FaqLink.risk => (
        'Risk disclosure',
        () => open(const RiskDisclosureScreen()),
      ),
      FaqLink.terms => (
        'Terms and conditions',
        () => open(const TermsScreen()),
      ),
      FaqLink.levels => (
        'How to read a stock pick',
        () => showLearnGuide(context, LearnContext.recommendations),
      ),
      FaqLink.reports => ('View weekly reports', onOpenReports),
      FaqLink.privacy => (
        'Privacy policy',
        () => open(const PrivacyPolicyScreen()),
      ),
      FaqLink.settings ||
      FaqLink.account => ('Open Settings', () => open(const SettingsScreen())),
      FaqLink.safety => (
        'Investor Charter',
        () => open(const InvestorCharterScreen()),
      ),
      FaqLink.grievance => (
        'Make a complaint',
        () => open(const GrievanceScreen()),
      ),
    };
    if (action == null) return const SizedBox.shrink();
    final t = context.tokens;
    return TextButton.icon(
      onPressed: action,
      style: TextButton.styleFrom(
        foregroundColor: t.link,
        minimumSize: const Size.square(AppSpace.minTarget),
        padding: EdgeInsets.zero,
      ),
      iconAlignment: IconAlignment.end,
      icon: AyreIcon(AyreGlyph.forward, size: 16, color: t.link),
      label: Text(
        label,
        style: AppTypo.rowLabel(t, color: t.link).copyWith(
          decoration: TextDecoration.underline,
          decorationColor: t.link,
        ),
      ),
    );
  }

  Map<String, List<LegalFaq>> _topics() {
    final groups = <String, List<LegalFaq>>{};
    var topic = 'General';
    for (final entry in kLegalFaqs) {
      topic = entry.topic ?? topic;
      (groups[topic] ??= []).add(entry);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AyrePageScaffold(
      title: 'FAQ',
      children: [
        Text(
          'Answers to the questions we hear most often.',
          style: AppTypo.reading(t),
        ),
        for (final group in _topics().entries) ...[
          const SizedBox(height: AppSpace.sectionGap),
          AccountGroupLabel(group.key),
          for (final (index, entry) in group.value.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpace.s8),
            _FaqTile(
              entry: entry,
              links: [
                _link(context, entry.link),
                if (entry.link == FaqLink.intro)
                  _link(context, FaqLink.reports),
                if (entry.link == FaqLink.account)
                  _link(context, FaqLink.privacy),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// One expandable question; tapping reveals or hides the answer.
class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.entry, required this.links});

  final List<Widget> links;

  final LegalFaq entry;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;
  bool _closing = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduced = MediaQuery.disableAnimationsOf(context);
    void toggle() => setState(() {
      _closing = _open && !reduced;
      _open = !_open;
    });

    return AyreCard(
      padding: EdgeInsets.zero,
      borderColor: _open ? t.sectionInk : t.hairline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: widget.entry.question,
            button: true,
            expanded: _open,
            onTap: toggle,
            excludeSemantics: true,
            child: PressableScaleRow(
              onTap: toggle,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpace.minTarget,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: AyreText(
                          widget.entry.question,
                          style: AppTypo.rowLabel(t),
                        ),
                      ),
                      const SizedBox(width: AppSpace.s13),
                      AnimatedRotation(
                        turns: _open ? 0.75 : 0.25,
                        duration: reduced ? Duration.zero : AppMotion.expand,
                        curve: AppMotion.easeInOut,
                        child: AyreIcon(
                          AyreGlyph.forward,
                          size: 16,
                          color: t.foregroundMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Keep long answers out of layout and semantics until first opened.
          // A single height transition can reverse cleanly on a second tap.
          if (_open || _closing)
            ExcludeSemantics(
              excluding: !_open,
              child: ClipRect(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _open ? 1 : 0),
                  duration: reduced ? Duration.zero : AppMotion.expand,
                  curve: AppMotion.easeInOut,
                  onEnd: () {
                    if (_closing) setState(() => _closing = false);
                  },
                  builder: (_, factor, child) => Align(
                    alignment: Alignment.topCenter,
                    heightFactor: reduced ? (_open ? 1 : 0) : factor,
                    child: child,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.md,
                      0,
                      AppSpace.md,
                      AppSpace.s13,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AyreText(
                          widget.entry.answer,
                          style: AppTypo.reading(t),
                        ),
                        const SizedBox(height: AppSpace.xs),
                        ...widget.links,
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
