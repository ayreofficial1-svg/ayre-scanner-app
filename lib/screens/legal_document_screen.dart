import 'package:flutter/material.dart';

import '../legal/legal_config.dart';
import '../legal/legal_content.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_page_header.dart';

/// Renders any [LegalDocument] in the app's standard pushed-screen layout.
///
/// Terms, Privacy Policy, Risk Disclosure, MITC, Investor Charter and the
/// disclosures block all use this one renderer, so the text lives in
/// `lib/legal/legal_content.dart` and the layout lives here.
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.document, this.footer});

  final LegalDocument document;

  /// Optional widgets shown after the last section.
  final List<Widget>? footer;

  @override
  Widget build(BuildContext context) {
    return AyrePageScaffold(
      title: document.title,
      children: [
        LegalDocumentBody(document: document),
        ...?footer,
      ],
    );
  }
}

/// The scrollable content of a [LegalDocument], reusable inside other screens.
class LegalDocumentBody extends StatelessWidget {
  const LegalDocumentBody({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (document.summary case final summary?) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(
              color: t.accentSoft,
              borderRadius: AppShape.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text('In short', style: AppTypo.bodyStrong(t)),
                ),
                const SizedBox(height: AppSpace.xs),
                AyreText(summary, selectable: true, style: AppTypo.body(t)),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s21),
        ],
        if (document.showLastUpdated)
          AyreText('Last updated: $kLegalLastUpdated', style: AppTypo.caption(t)),
        if (document.intro != null) ...[
          const SizedBox(height: AppSpace.md),
          AyreText(document.intro!, selectable: true, style: AppTypo.reading(t)),
        ],
        for (final section in document.sections) ...[
          const SizedBox(height: AppSpace.s21),
          if (section.heading != null) ...[
            Semantics(
              header: true,
              child: AyreText(section.heading!, style: AppTypo.sectionTitle(t)),
            ),
            const SizedBox(height: AppSpace.s13),
          ],
          for (final (index, p) in section.paragraphs.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpace.s13),
            AyreText(p, selectable: true, style: AppTypo.reading(t)),
          ],
          if (section.paragraphs.isNotEmpty && section.bullets.isNotEmpty)
            const SizedBox(height: AppSpace.s13),
          for (final (index, b) in section.bullets.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpace.sm),
            _Bullet(text: b),
          ],
          for (final (index, p) in section.closing.indexed) ...[
            if (index > 0 || section.paragraphs.isNotEmpty || section.bullets.isNotEmpty)
              const SizedBox(height: AppSpace.s13),
            AyreText(p, selectable: true, style: AppTypo.reading(t)),
          ],
        ],
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Numbered items (MITC) already carry their own number.
    final numbered = RegExp(r'^\d+\. ').hasMatch(text);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!numbered)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpace.sm),
            child: Text('•', style: AppTypo.reading(t)),
          ),
        Expanded(child: AyreText(text, selectable: true, style: AppTypo.reading(t))),
      ],
    );
  }
}
