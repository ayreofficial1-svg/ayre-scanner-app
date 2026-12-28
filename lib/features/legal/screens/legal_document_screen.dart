import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/legal/legal_config.dart';
import 'package:ayre_scanner/features/legal/legal_content.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Renders any [LegalDocument] in the app's standard pushed-screen layout.
///
/// Terms, Privacy Policy, Risk Disclosure, MITC, Investor Charter and the
/// disclosures block all use this one renderer, so the text lives in
/// `lib/features/legal/legal_content.dart` and the layout lives here.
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
class LegalDocumentBody extends StatefulWidget {
  const LegalDocumentBody({super.key, required this.document});

  final LegalDocument document;

  @override
  State<LegalDocumentBody> createState() => _LegalDocumentBodyState();
}

class _LegalDocumentBodyState extends State<LegalDocumentBody> {
  LegalDocument get document => widget.document;
  final _anchors = <(int, int), GlobalKey>{};

  GlobalKey _anchor(int section, [int rule = -1]) =>
      _anchors.putIfAbsent((section, rule), () => GlobalKey());

  // Named sections in policies and individual numbered rules in the MITC.
  Map<GlobalKey, String> _contents() => {
    for (final (i, section) in document.sections.indexed)
      if (section.heading != null)
        _anchor(i): section.heading!
      else
        for (final (j, rule) in section.bullets.indexed)
          _anchor(i, j): textPreview(rule, words: 9),
  };

  Future<void> _jump(Map<GlobalKey, String> contents) async {
    final key = await showAyreSheet<GlobalKey>(
      context: context,
      builder: (sheetContext) => AyreSheet(
        title: 'Jump to section',
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final entry in contents.entries)
              SettingRow(
                glyph: AyreGlyph.document,
                title: entry.value,
                onTap: () => Navigator.of(sheetContext).pop(entry.key),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    final destination = key?.currentContext;
    if (destination == null) return;
    if (!destination.mounted) return;
    await Scrollable.ensureVisible(
      destination,
      alignment: 0.04,
      duration: MediaQuery.disableAnimationsOf(destination)
          ? Duration.zero
          : AppMotion.pageTransition,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final contents = _contents();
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
                  child: Text('In short', style: AppTypo.sectionHeading(t)),
                ),
                const SizedBox(height: AppSpace.xs),
                AyreText(summary, selectable: true, style: AppTypo.reading(t)),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s21),
        ],
        if (document.showLastUpdated)
          AyreText(
            'Last updated: $kLegalLastUpdated',
            style: AppTypo.caption(t),
          ),
        if (contents.length > 3) ...[
          const SizedBox(height: AppSpace.s13),
          AyreButton(
            label: 'Jump to section',
            glyph: AyreGlyph.document,
            kind: AyreButtonKind.outline,
            onPressed: () => _jump(contents),
          ),
        ],
        if (document.intro != null) ...[
          const SizedBox(height: AppSpace.md),
          AyreText(document.intro!, selectable: true, style: AppTypo.reading(t)),
        ],
        for (final (i, section) in document.sections.indexed) ...[
          const SizedBox(height: AppSpace.s21),
          if (section.heading != null) ...[
            Semantics(
              key: _anchor(i),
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
            _Bullet(key: _anchor(i, index), text: b),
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
  const _Bullet({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final number = RegExp(r'^(\d+\.)\s+').firstMatch(text);
    final style = AppTypo.reading(t);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: number == null
              ? AppSpace.sm
              : singleLineTextWidth(context, '99.', style),
          child: Text(
            number?[1] ?? '•',
            textAlign: TextAlign.end,
            style: style,
          ),
        ),
        const SizedBox(width: AppSpace.xs),
        Expanded(
          child: AyreText(
            text.substring(number?.end ?? 0),
            selectable: true,
            style: style,
          ),
        ),
      ],
    );
  }
}
