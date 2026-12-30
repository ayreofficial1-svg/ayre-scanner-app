import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/legal/legal_config.dart';
import 'package:ayre_scanner/features/legal/screens/privacy_policy_screen.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/device_action.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Grievance Redressal.
///
/// Sets out the three-step route SEBI prescribes for investors of Research
/// Analysts (the Research Analyst, then SCORES, then SMART ODR), the contact
/// details, and the monthly complaint-data table SEBI requires Research
/// Analysts to publish.
///
/// Update [_complaintMonth] and [_complaintRows] every month. The figures are
/// placeholders until you enter them; they are deliberately not pre-filled.
class GrievanceScreen extends StatelessWidget {
  const GrievanceScreen({super.key});

  static const String _scoresUrl = 'https://scores.sebi.gov.in';
  static const String _smartOdrUrl = 'https://smartodr.in';
  static const String _sebiTollFree = '1800 22 7575 / 1800 266 7575';
  static const String _sebiAddress =
      'Office of Investor Assistance and Education, Securities and Exchange '
      'Board of India, SEBI Bhavan, Plot No. C4-A, G Block, Bandra-Kurla '
      'Complex, Bandra (East), Mumbai – 400 051';

  /// Month the complaint table below covers.
  static const String _complaintMonth = '[MONTH YYYY]';

  /// Monthly complaint data. Replace each value with the real number.
  static const List<(String, String)> _complaintRows = [
    ('Complaints pending at the start of the month', '[0]'),
    ('Complaints received during the month', '[0]'),
    ('Complaints resolved during the month', '[0]'),
    ('Complaints pending at the end of the month', '[0]'),
    ('Of which pending for more than 3 months', '[0]'),
    ('Average time taken to resolve (days)', '[0]'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget heading(String text) => Semantics(
      header: true,
      child: AyreText(text, style: AppTypo.sectionHeading(t)),
    );

    Widget contact(String label, String value, AyreGlyph glyph) {
      if (value.trim().isEmpty || value.trim().startsWith('[')) {
        return SettingRow(glyph: glyph, title: label, subtitle: value);
      }
      return DeviceAction.copy(
        value,
        builder: (invoke, busy) => SettingRow(
          glyph: glyph,
          title: label,
          subtitle: value,
          trailing: Text(
            'Copy',
            style: AppTypo.bodyStrong(
              t,
              color: t.link,
            ).copyWith(decoration: TextDecoration.underline),
          ),
          status: 'Copy',
          enabled: !busy,
          onTap: invoke,
        ),
      );
    }

    Widget portal(String url, String label) {
      final uri = Uri.parse(url);
      return DeviceAction.link(
        uri,
        builder: (invoke, busy) => SettingRow(
          glyph: AyreGlyph.document,
          title: uri.host,
          subtitle: label,
          externalLink: true,
          enabled: !busy,
          onTap: invoke,
        ),
      );
    }

    return AyrePageScaffold(
      title: 'Grievance redressal',
      children: [
        Text(
          'If you have a complaint about the research service, follow these '
          'steps in order. You don’t have to pay to complain.',
          style: AppTypo.reading(t),
        ),
        const SizedBox(height: AppSpace.xl),

        if ([
          kGrievanceEmail, kGrievancePhone, kRaName, kRaAddress,
          kRaasbComplaintEmail, kPrivacyContactName, kPrivacyEmail,
        ].any((value) => value.trim().startsWith('['))) ...[
          AyreCard(
            color: t.warningSoft,
            child: Text(
              'Contact details in brackets are unavailable.',
              style: AppTypo.bodyStrong(t, color: t.warningInk),
            ),
          ),
          const SizedBox(height: AppSpace.s13),
        ],
        heading('1. Contact the analyst'),
        const SizedBox(height: AppSpace.s13),
        AyreText(
          'Write or call first. Include your account email, what happened '
          'and what you would like the analyst to do.',
          style: AppTypo.reading(t),
        ),
        const SizedBox(height: AppSpace.md),
        RowGroup.account(
          children: [
            SettingRow(
              glyph: AyreGlyph.delayed,
              title: 'Resolution time',
              subtitle:
                  'The analyst aims to resolve your complaint immediately '
                  'and no later than 21 days after receiving it.',
            ),
            contact('Complaints email', kGrievanceEmail, AyreGlyph.mail),
            contact('Complaints phone', kGrievancePhone, AyreGlyph.account),
            SettingRow(
              glyph: AyreGlyph.about,
              title: kRaName,
              subtitle: kRaAddress,
            ),
          ],
        ),

        const SizedBox(height: AppSpace.xl),
        heading('2. SEBI SCORES'),
        const SizedBox(height: AppSpace.s13),
        AyreText(
          'If you’re not satisfied or haven’t had a reply in 21 days, file '
          'your complaint on SEBI’s SCORES complaint portal. SCORES sends it '
          'to RAASB (the Research Analyst Administration and Supervisory Body) '
          'for review, then to SEBI if it’s still unresolved.',
          style: AppTypo.reading(t),
        ),
        const SizedBox(height: AppSpace.md),
        RowGroup.account(
          children: [
            portal(_scoresUrl, 'Open the SCORES portal'),
            contact(
              'RAASB complaints email',
              kRaasbComplaintEmail,
              AyreGlyph.mail,
            ),
            contact('SEBI investor helpline', _sebiTollFree, AyreGlyph.support),
          ],
        ),

        const SizedBox(height: AppSpace.xl),
        heading('3. SMART ODR'),
        const SizedBox(height: AppSpace.s13),
        AyreText(
          'If the matter is still not resolved, you can use the SMART ODR '
          '(Online Dispute Resolution) portal for online conciliation or '
          'arbitration (a way to settle the dispute without going to court).',
          style: AppTypo.reading(t),
        ),
        const SizedBox(height: AppSpace.md),
        RowGroup.account(children: [portal(_smartOdrUrl, 'Open the SMART ODR portal')]),

        const SizedBox(height: AppSpace.xl),
        heading('Write to SEBI'),
        const SizedBox(height: AppSpace.sm),
        AyreText(_sebiAddress, selectable: true, style: AppTypo.reading(t)),

        const SizedBox(height: AppSpace.xl),
        heading('Complaints about personal data'),
        const SizedBox(height: AppSpace.sm),
        RowGroup.account(
          children: [
            contact(
              'Privacy contact · $kPrivacyContactName',
              kPrivacyEmail,
              AyreGlyph.mail,
            ),
            SettingRow(
              glyph: AyreGlyph.shield,
              title: 'Privacy policy',
              subtitle: 'Your rights and further complaint routes.',
              onTap: () => Navigator.of(context).push(
                terminalRoute<void>(builder: (_) => const PrivacyPolicyScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xl),
        heading('Complaints · $_complaintMonth'),
        if (_complaintRows.any((row) => row.$2.trim().startsWith('['))) ...[
          const SizedBox(height: AppSpace.s8),
          Text(
            'Figures in brackets are unavailable. A bracketed zero does '
            'not confirm that there were no complaints.',
            style: AppTypo.hint(t),
          ),
        ],
        const SizedBox(height: AppSpace.xs),
        AyreCard(
          child: Column(
            children: [
              _ComplaintLine('Monthly figures', 'Count', heading: true),
              for (final row in _complaintRows.take(
                _complaintRows.length - 1,
              )) ...[const HairlineDivider(), _ComplaintLine(row.$1, row.$2)],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.sectionGap),
        heading('Resolution time · $_complaintMonth'),
        const SizedBox(height: AppSpace.xs),
        AyreCard(
          child: Column(
            children: [
              _ComplaintLine('Monthly average', 'Days', heading: true),
              const HairlineDivider(),
              _ComplaintLine(_complaintRows.last.$1, _complaintRows.last.$2),
            ],
          ),
        ),
      ],
    );
  }
}

class _ComplaintLine extends StatelessWidget {
  const _ComplaintLine(this.label, this.value, {this.heading = false});

  final String label;
  final String value;
  final bool heading;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: heading ? AppTypo.rowLabel(t) : AppTypo.body(t),
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          Expanded(
            child: AyreText(
              value,
              style: heading ? AppTypo.rowLabel(t) : AppTypo.value(t),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
