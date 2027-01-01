import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show FocusSemanticEvent;

import 'package:ayre_scanner/features/legal/legal_config.dart';
import 'package:ayre_scanner/features/legal/legal_content.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_host.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Renders any [LegalDocument] in the app's standard pushed-screen layout.
///
/// Terms, Privacy Policy, Risk Disclosure, MITC, Investor Charter and the
/// disclosures block all use this one renderer, so the text lives in
/// `lib/features/legal/legal_content.dart` and the layout lives here.
class LegalDocumentScreen extends StatefulWidget {
  const LegalDocumentScreen({
    super.key,
    required this.document,
    this.title,
    this.preambleTitle,
    this.preamble,
    this.footer,
  });

  final LegalDocument document;
  final String? title;
  final String? preambleTitle;
  final List<Widget>? preamble;
  final List<Widget>? footer;

  @override
  State<LegalDocumentScreen> createState() => _LegalDocumentScreenState();
}

class _LegalDocumentScreenState extends State<LegalDocumentScreen> {
  final _body = GlobalKey<_LegalDocumentBodyState>();
  final _preamble = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final gutter = AppSpace.gutterOf(context);
    final title = widget.title ?? widget.document.title;
    final brief = switch (title) {
      'Research Analyst information' => 'Analyst',
      'Most Important Terms and Conditions' => 'MITC',
      'Investor Charter' => 'Charter',
      _ => title.split(' ').first,
    };
    final titleStyle = AppTypo.sectionTitle(t);
    final linkStyle = AppTypo.rowLabel(t, color: t.link);
    return Scaffold(
      backgroundColor: t.background,
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: LayoutBuilder(
            builder: (context, bounds) {
              // Leave the full title in the reading area when it would
              // crowd the pinned section picker.
              final titleSpace =
                  bounds.maxWidth -
                  2 * gutter -
                  AppSpace.minTarget -
                  2 * AppSpace.xs -
                  singleLineTextWidth(context, 'Contents', linkStyle) -
                  32;
              final compact =
                  singleLineTextWidth(context, title, titleStyle) > titleSpace;
              final narrow =
                  singleLineTextWidth(context, brief, titleStyle) > titleSpace;
              return Column(
                children: [
                  AyrePageHeader(
                    title: compact ? brief : title,
                    trailing: narrow && titleSpace < 0
                        ? IconButton(
                            tooltip: 'Contents',
                            onPressed: _jump,
                            icon: AyreIcon(AyreGlyph.document, color: t.link),
                          )
                        : narrow
                        ? TextButton(
                            onPressed: _jump,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size.square(
                                AppSpace.minTarget,
                              ),
                            ),
                            child: Text('Contents', style: linkStyle),
                          )
                        : TextButton.icon(
                            onPressed: _jump,
                            style: TextButton.styleFrom(
                              foregroundColor: t.link,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size.square(
                                AppSpace.minTarget,
                              ),
                            ),
                            icon: AyreIcon(
                              AyreGlyph.document,
                              size: 18,
                              color: t.link,
                            ),
                            label: Text('Contents', style: linkStyle),
                          ),
                  ),
                  const HairlineDivider(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        gutter,
                        AppSpace.s13,
                        gutter,
                        AppSpace.s21 + AyreTabHost.clearanceOf(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (compact) ...[
                            Semantics(
                              header: true,
                              child: Text(title, style: titleStyle),
                            ),
                            const SizedBox(height: AppSpace.s13),
                          ],
                          if (widget.preambleTitle case final text?)
                            _DocumentTarget(
                              anchor: _preamble,
                              child: SectionLabel(label: text, eyebrow: true),
                            ),
                          ...?widget.preamble,
                          LegalDocumentBody(
                            key: _body,
                            document: widget.document,
                          ),
                          ...?widget.footer,
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _jump() => _body.currentState?._jump({
    _preamble: ?widget.preambleTitle,
  });
}

/// Contents moves both reading focus and the keyboard's next tab location.
/// Headings are not extra stops while tabbing through a document normally.
class _DocumentTarget extends StatelessWidget {
  const _DocumentTarget({
    required this.anchor,
    required this.child,
    this.heading = true,
  });

  final GlobalKey anchor;
  final Widget child;
  final bool heading;

  @override
  Widget build(BuildContext context) => Focus(
    skipTraversal: true,
    child: Semantics(
      key: anchor,
      container: true,
      header: heading,
      child: child,
    ),
  );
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

  // Used in both Contents and the headings above the published clauses.
  static const _clauseTopics = [
    'Research services and consent',
    'Fees',
    'Advance payments',
    'Payment methods',
    'Disclosures',
    'Assured returns',
    'Limits on guarantees',
    'Investment risks',
    'Registration',
    'Grievances',
    'Contact details',
    'Account credentials',
  ];

  // Named sections in policies and individual numbered rules in the MITC.
  Map<GlobalKey, String> _contents() => {
    _anchor(-1): document.summary != null
        ? 'In short'
        : document.intro != null
        ? 'Introduction'
        : document.title,
    for (final (i, section) in document.sections.indexed)
      if (section.heading != null)
        _anchor(i): section.heading!
      else
        for (final (j, rule) in section.bullets.indexed)
          _anchor(
            i,
            j,
          ): identical(document, kMitcDocument) && j < _clauseTopics.length
              ? '${j + 1}. ${_clauseTopics[j]}'
              : textPreview(rule, words: 9),
  };

  Future<void> _jump(Map<GlobalKey, String> preamble) async {
    final contents = {...preamble, ..._contents()};
    final key = await showAyreSheet<GlobalKey>(
      context: context,
      useRootNavigator: true,
      builder: (sheetContext) => AyreSheet(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Jump to section',
                      style: AppTypo.sectionTitle(sheetContext.tokens),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(sheetContext).closeButtonTooltip,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  icon: AyreIcon(
                    AyreGlyph.close,
                    color: sheetContext.tokens.foregroundMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s8),
            RowGroup.account(
              children: [
                for (final entry in contents.entries)
                  TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(entry.key),
                    style: TextButton.styleFrom(
                      minimumSize: const Size.square(AppSpace.minTarget),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.md,
                        vertical: AppSpace.sm,
                      ),
                      shape: const RoundedRectangleBorder(),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.value,
                            style: AppTypo.rowLabel(sheetContext.tokens),
                          ),
                        ),
                        const SizedBox(width: AppSpace.s8),
                        AyreIcon(
                          AyreGlyph.forward,
                          size: 17,
                          color: sheetContext.tokens.foregroundMuted,
                        ),
                      ],
                    ),
                  ),
              ],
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
    await WidgetsBinding.instance.endOfFrame;
    if (!destination.mounted || ModalRoute.isCurrentOf(destination) != true) {
      return;
    }
    Focus.maybeOf(destination, createDependency: false)?.requestFocus();
    destination.findRenderObject()?.sendSemanticsEvent(
      const FocusSemanticEvent(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (document.showLastUpdated)
          if (document.summary == null && document.intro == null)
            _DocumentTarget(
              anchor: _anchor(-1),
              heading: false,
              child: _updateDate(context),
            )
          else
            _updateDate(context),
        if (document.summary case final summary?) ...[
          if (document.showLastUpdated) const SizedBox(height: AppSpace.md),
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
                _DocumentTarget(
                  anchor: _anchor(-1),
                  child: Text('In short', style: AppTypo.sectionHeading(t)),
                ),
                const SizedBox(height: AppSpace.xs),
                AyreText(summary, selectable: true, style: AppTypo.reading(t)),
              ],
            ),
          ),
        ],
        if (document.intro case final intro?) ...[
          if (document.summary != null || document.showLastUpdated)
            const SizedBox(height: AppSpace.md),
          if (document.summary == null)
            Container(
              padding: const EdgeInsets.all(AppSpace.md),
              decoration: BoxDecoration(
                color: t.accentSoft,
                borderRadius: AppShape.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DocumentTarget(
                    anchor: _anchor(-1),
                    child: Text(
                      'Introduction',
                      style: AppTypo.sectionHeading(t),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  AyreText(intro, selectable: true, style: AppTypo.reading(t)),
                ],
              ),
            )
          else
            AyreText(intro, selectable: true, style: AppTypo.reading(t)),
        ],
        for (final (i, section) in document.sections.indexed) ...[
          const SizedBox(height: AppSpace.s21),
          if (i > 0) ...[
            const HairlineDivider(),
            const SizedBox(height: AppSpace.s21),
          ],
          if (section.heading != null) ...[
            _SectionHeading(
              anchor: _anchor(i),
              text: section.heading!,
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
            if (identical(document, kMitcDocument) &&
                section.heading == null &&
                index < _clauseTopics.length) ...[
              if (index > 0) ...[
                const SizedBox(height: AppSpace.lg),
                const HairlineDivider(),
                const SizedBox(height: AppSpace.lg),
              ],
              _SectionHeading(
                anchor: _anchor(i, index),
                text: b,
                topic: _clauseTopics[index],
              ),
            ] else ...[
              if (index > 0) const SizedBox(height: AppSpace.sm),
              if (section.heading == null)
                _DocumentTarget(
                  anchor: _anchor(i, index),
                  heading: false,
                  child: _Bullet(text: b),
                )
              else
                _Bullet(text: b),
            ],
          ],
          for (final (index, p) in section.closing.indexed) ...[
            if (index > 0 ||
                section.paragraphs.isNotEmpty ||
                section.bullets.isNotEmpty)
              const SizedBox(height: AppSpace.s13),
            AyreText(p, selectable: true, style: AppTypo.reading(t)),
          ],
        ],
      ],
    );
  }

  Widget _updateDate(BuildContext context) => AyreText(
    'Document updated · $kLegalLastUpdated',
    style: AppTypo.caption(context.tokens),
  );
}

/// For MITC, move the existing clause number into its topic heading.
/// Only that heading belongs to the Contents target, never the body.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.anchor,
    required this.text,
    this.topic,
  });

  final GlobalKey anchor;
  final String text;
  final String? topic;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final number = RegExp(r'^(\d+\.)\s+').firstMatch(text);
    final content = text.substring(number?.end ?? 0);
    final style = topic == null
        ? AppTypo.sectionTitle(t)
        : AppTypo.sectionHeading(t);
    final indent = number == null
        ? 0.0
        : singleLineTextWidth(context, '99.', style) + AppSpace.sm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DocumentTarget(
          anchor: anchor,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (number != null)
                SizedBox(
                  width: indent,
                  child: Text(
                    number[1]!,
                    style: style.copyWith(color: t.sectionInk),
                  ),
                ),
              Expanded(child: AyreText(topic ?? content, style: style)),
            ],
          ),
        ),
        if (topic != null)
          Padding(
            padding: EdgeInsetsDirectional.only(start: indent, top: AppSpace.s8),
            child: AyreText(content, selectable: true, style: AppTypo.reading(t)),
          ),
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
