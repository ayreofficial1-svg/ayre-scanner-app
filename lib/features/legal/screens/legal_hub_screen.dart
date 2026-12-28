import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'privacy_policy_screen.dart';
import 'research_analyst_screen.dart';
import 'risk_disclosure_screen.dart';
import 'terms_screen.dart';

/// Every legal and regulatory document in one place, so Profile carries a
/// single "Legal and disclosures" row instead of a long list.
///
/// Grouped by what the reader is looking for: the agreements that apply to
/// using the app, then the Research Analyst regulatory material. Grievance
/// redressal stays under Help on Profile, where someone with a complaint
/// will look for it.
class LegalHubScreen extends StatelessWidget {
  const LegalHubScreen({super.key, required this.marketData});

  final MarketDataService marketData;

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(terminalRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return AyrePageScaffold(
      title: 'Legal and disclosures',
      children: [
        const SectionLabel(label: 'Using Investee', eyebrow: true),
        RowGroup(
          children: [
            SettingRow(
              glyph: AyreGlyph.document,
              title: 'Terms and conditions',
              subtitle: 'The terms for using this app',
              onTap: () => _open(context, const TermsScreen()),
            ),
            SettingRow(
              glyph: AyreGlyph.shield,
              title: 'Privacy policy',
              subtitle: 'How your information is handled',
              onTap: () => _open(context, const PrivacyPolicyScreen()),
            ),
            SettingRow(
              glyph: AyreGlyph.alerts,
              title: 'Risk disclosure',
              subtitle: 'The risks of investing in securities',
              onTap: () => _open(context, const RiskDisclosureScreen()),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sectionGap),
        const SectionLabel(label: 'Research Analyst', eyebrow: true),
        RowGroup(
          children: [
            SettingRow(
              glyph: AyreGlyph.about,
              title: 'Registration and disclosures',
              subtitle: 'Our registration details and standard disclaimer',
              onTap: () =>
                  _open(context, ResearchAnalystScreen(marketData: marketData)),
            ),
            SettingRow(
              glyph: AyreGlyph.document,
              title: 'Most Important Terms and Conditions',
              subtitle: 'Key terms for research services (MITC)',
              onTap: () => _open(context, const MitcScreen()),
            ),
            SettingRow(
              glyph: AyreGlyph.check,
              title: 'Investor Charter',
              subtitle: 'Your rights and our duties as an analyst',
              onTap: () => _open(context, const InvestorCharterScreen()),
            ),
          ],
        ),
      ],
    );
  }
}
