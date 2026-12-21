import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../learning/contextual_learning.dart';
import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_catalog.dart';
import '../learning/learning_glossary.dart';
import '../learning/learning_repository.dart';
import '../legal/legal_content.dart'
    show kMarketRiskStatement, kSebiRegistrationDisclaimer;
import '../services/app_lifecycle.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_charts.dart' show ProgressRing;
import '../widgets/ayre_masthead.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_tab_scroll.dart';
import '../widgets/first_use_tip.dart';
import '../widgets/responsive.dart';
import 'daily_concept_screen.dart';
import 'learning_library.dart';
import 'practice_screen.dart';

class LearnTab extends StatefulWidget {
  const LearnTab({
    super.key,
    required this.repository,
    this.active = true,
    this.scrollController,
  });

  final LearningRepository repository;
  final bool active;
  final ScrollController? scrollController;

  @override
  State<LearnTab> createState() => _LearnTabState();
}

class _LearnTabState extends State<LearnTab> {
  _Section _section = _Section.paths;
  DateTime _day = DateTime.now();
  Timer? _midnight;

  void _rollDay() {
    _midnight?.cancel();
    _day = DateTime.now();
    if (!widget.active) return;
    final tomorrow = DateTime(_day.year, _day.month, _day.day + 1);
    _midnight = Timer(tomorrow.difference(_day), () {
      if (mounted) setState(_rollDay);
    });
  }

  @override
  void initState() {
    super.initState();
    _rollDay();
    if (widget.active) widget.repository.ensureLoaded();
    AppLifecycleService.instance.addListener(_resume);
  }

  @override
  void didUpdateWidget(LearnTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) {
      _rollDay();
      if (widget.active) widget.repository.ensureLoaded();
    }
  }

  void _resume() {
    if (!widget.active) return;
    setState(_rollDay);
    if (AppLifecycleService.instance.lastAway >= const Duration(seconds: 30)) {
      unawaited(widget.repository.refresh());
    }
  }

  @override
  void dispose() {
    _midnight?.cancel();
    AppLifecycleService.instance.removeListener(_resume);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final done = library.articles.where(library.explored).toList();
    final paths = library.collections.where((s) => s.order.isNotEmpty);
    final mast = context.tokens.mastLearn;
    final resume = library.resume;
    return AyreTabScroll(
      controller: widget.scrollController,
      maxWidth: 760,
      onRefresh: library.refresh,
      header: AyreMasthead.tab(
        tone: AyreMastTone.learn,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'Learn',
                    style: AppTypo.pageTitle(context.tokens, color: mast.ink),
                  ),
                ),
              ),
            ),
            MastIconButton(
              tone: AyreMastTone.learn,
              semanticLabel: 'Search Learn',
              child: AyreIcon(AyreGlyph.search, color: mast.ink),
              onTap: () => showLearnPage(context, const LearningSearch()),
            ),
            MastIconButton(
              tone: AyreMastTone.learn,
              semanticLabel: 'Your library',
              child: AyreIcon(AyreGlyph.bookmark, color: mast.ink),
              onTap: () => showLearnPage(context, const SavedLibrary()),
            ),
          ],
        ),
      ),
      children: [
        _SectionPicker(
          selected: _section,
          onSelect: (section) => setState(() => _section = section),
        ),
        const SizedBox(height: 14),
        if (resume != null) ...[
          LearnRow(
            title: 'Continue',
            subtitle: resume.title,
            leading: ProgressRing(
              value: library.fractionOf(resume),
              size: 40,
              thickness: 3,
              showPercent: false,
              label: AyreIcon(AyreGlyph.play, color: c.forest, size: 18),
            ),
            onTap: () => openLesson(context, resume, resume: true),
          ),
          const SizedBox(height: 14),
        ],
        const FirstUseTip.learn(),
        if (library.historyNotice case final message?)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(message, style: c.meta),
          ),
        if (_section == _Section.paths) ...[
          DailyConceptHero(
            day: _day,
            suggestion: resume == null ? library.upNext : null,
          ),
          LearnHeading(
            'Learning paths',
            action: 'All lessons',
            onTap: () => showLearnPage(context, const BrowseLessons()),
          ),
          Text(
            'Start with the question you have today, or work through a learning path from the beginning.',
            style: c.reading,
          ),
          const SizedBox(height: 14),
          for (final (index, subject) in paths.indexed)
            _PathCard(subject: subject, index: index),
          for (final subject in library.collections.where((s) => s.order.isEmpty))
            LearnRow(
              title: subject.title,
              subtitle: subject.summary,
              leading: AyreIcon(AyreGlyph.document, color: c.forest),
              onTap: () => showLearnPage(context, SubjectScreen(subject: subject)),
            ),
          if (done.isNotEmpty)
            LearnRow(
              title: 'Concepts you’ve learned',
              subtitle: '${done.length} complete · ${library.progress.weeklyMinutes} min this week',
              leading: AyreIcon(AyreGlyph.check, color: c.forest),
              onTap: () => showLearnPage(context, const CollectedConcepts()),
            ),
        ] else if (_section == _Section.tools)
          ..._tools(context, library)
        else
          ..._guides(context),
        if (library.delayed)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text('Showing offline lessons. Pull down to refresh.', style: c.meta),
          ),
        const SizedBox(height: 16),
        LearnRow(
          title: 'About Investee Learn',
          subtitle: 'Research and market risks',
          leading: AyreIcon(AyreGlyph.about, color: c.forest),
          onTap: () => showLearnPage(context, const _AboutLearn()),
        ),
      ],
    );
  }

  List<Widget> _tools(BuildContext context, LearningRepository library) {
    final c = LearnColors.of(context);
    Widget tool(String title, String detail, AyreGlyph glyph, Widget page) =>
        LearnRow(
          leading: _SymbolTile(glyph),
          title: title,
          subtitle: detail,
          onTap: () => showLearnPage(context, page),
        );

    return [
      Text('Learn by doing', style: c.sectionTitle),
      const SizedBox(height: 6),
      tool(
        'Practice',
        'Review a question at a time',
        AyreGlyph.refresh,
        const PracticeScreen(),
      ),
      tool(
        'Educational calculators',
        'Explore costs, returns and risk',
        AyreGlyph.sliders,
        const BrowseLessons(calculators: true),
      ),
      tool(
        'Interactive lessons',
        'Try a simulation',
        AyreGlyph.play,
        const BrowseLessons(labs: true),
      ),
      const LearnHeading('Notes and reflection'),
      if (library.find('pretrade_checklist') case final checklist?)
        tool(
          'Review checklist',
          'Check your assumptions',
          AyreGlyph.check,
          ReflectionTool(lesson: checklist),
        ),
      if (library.find('trade_journal') case final journal?)
        tool(
          'Personal journal',
          'Reflect on your decisions',
          AyreGlyph.edit,
          ReflectionTool(lesson: journal),
        ),
      tool(
        'Saved notes',
        'Revisit lesson notes',
        AyreGlyph.document,
        const SavedLibrary(notesOnly: true),
      ),
    ];
  }

  List<Widget> _guides(BuildContext context) {
    final c = LearnColors.of(context);
    return [
      Text('What is this?', style: c.sectionTitle),
      const SizedBox(height: 8),
      Text(
        'Find the same explanations you can open from cards and information buttons across Investee.',
        style: c.reading,
      ),
      const SizedBox(height: 12),
      for (final (topic, icon, detail) in const [
        (LearnContext.recommendations, AyreGlyph.document, 'Explore a sample card'),
        (LearnContext.reports, AyreGlyph.report, 'Dates and outcomes'),
        (LearnContext.updates, AyreGlyph.bell, 'What an exit update means'),
        (LearnContext.registration, AyreGlyph.shield, 'Check SEBI’s register'),
      ])
        LearnRow(
          title: topic.title,
          subtitle: detail,
          leading: _SymbolTile(icon),
          onTap: () => showLearnGuide(context, topic),
        ),
      LearnRow(
        title: 'Glossary',
        subtitle: 'Find a term or abbreviation',
        leading: const _SymbolTile(AyreGlyph.learn),
        onTap: () => showLearnPage(context, const GlossaryScreen()),
      ),
    ];
  }
}

enum _Section {
  paths('Courses'),
  tools('Practice'),
  guides('Reference');

  const _Section(this.label);
  final String label;
}

class _SectionPicker extends StatelessWidget {
  const _SectionPicker({required this.selected, required this.onSelect});
  final _Section selected;
  final ValueChanged<_Section> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return AyreCard(
      padding: const EdgeInsets.all(5),
      radius: AppRadius.control,
      color: c.track,
      borderColor: AppTheme.transparent,
      child: LayoutBuilder(
        builder: (context, bounds) {
          const selectedScale = 1.035;
          // Allow for both sides of the padding and focus outline. Use the
          // same fit for every selection so changing tabs cannot reflow them.
          final labelWidth = bounds.maxWidth / _Section.values.length - 12;
          final stacked = _Section.values.any(
            (section) =>
                singleLineTextWidth(context, section.label, c.label) *
                    selectedScale >
                labelWidth,
          );
          final buttons = [
            for (final section in _Section.values)
              Semantics(
                selected: section == selected,
                button: true,
                inMutuallyExclusiveGroup: true,
                child: Material(
                  color: section == selected ? c.accent : c.track,
                  animationDuration: Duration.zero,
                  borderRadius: AppShape.field,
                  child: InkWell(
                    borderRadius: AppShape.field,
                    onTap: () => onSelect(section),
                    child: Builder(
                      builder: (context) {
                        final focused = Focus.maybeOf(context)?.hasFocus ?? false;
                        final ink = section == selected ? c.onAccent : c.muted;
                        return Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          decoration: BoxDecoration(
                            borderRadius: AppShape.field,
                            border: Border.all(
                              width: 2,
                              color: focused ? ink : Colors.transparent,
                            ),
                          ),
                          child: AnimatedScale(
                            scale: section == selected ? selectedScale : 1,
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : AppMotion.buttonPress,
                            curve: AppMotion.ease,
                            child: Text(
                              section.label,
                              textAlign: TextAlign.center,
                              style: c.label.copyWith(color: ink),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
          ];
          if (stacked) return Column(children: buttons);
          return Row(children: [for (final button in buttons) Expanded(child: button)]);
        },
      ),
    );
  }
}

class _SymbolTile extends StatelessWidget {
  const _SymbolTile(this.glyph);
  final AyreGlyph glyph;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.dark ? c.raised : c.tint('market'),
        borderRadius: AppShape.field,
      ),
      child: AyreIcon(glyph, color: c.forest, size: 23),
    );
  }
}

/// The signed-out introduction has no learning repository or saved progress.
class SampleLearningPathCard extends StatelessWidget {
  const SampleLearningPathCard({super.key});

  @override
  Widget build(BuildContext context) => const _PathCardContent(
    subjectId: 'market',
    title: 'From shop to share',
    detail: 'The bakery opens · A second owner',
    index: 0,
    range: 'Lessons 1–4',
    done: 2,
    total: 4,
    sample: true,
  );
}

class _PathCard extends StatelessWidget {
  const _PathCard({required this.subject, required this.index});

  final LearningSubject subject;
  final int index;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final lessons = library.inSubject(subject);
    final numbers = lessons.map((lesson) => lesson.number).whereType<int>();
    return _PathCardContent(
      subjectId: subject.id,
      title: subject.title,
      detail: subject.level,
      index: index,
      range: numbers.isEmpty
          ? '${lessons.length} lessons'
          : 'Lessons ${numbers.first}–${numbers.last}',
      done: lessons.where(library.explored).length,
      total: lessons.length,
      onTap: () => showLearnPage(context, SubjectScreen(subject: subject)),
    );
  }
}

class _PathCardContent extends StatelessWidget {
  const _PathCardContent({
    required this.subjectId,
    required this.title,
    required this.detail,
    required this.index,
    required this.range,
    required this.done,
    required this.total,
    this.sample = false,
    this.onTap,
  });

  final String subjectId;
  final String title;
  final String detail;
  final int index;
  final String range;
  final int done;
  final int total;
  final bool sample;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final accent = c.chapterInk(subjectId);
    return Padding(
      padding: EdgeInsets.only(bottom: sample ? 0 : 12),
      child: AyreCard(
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, bounds) {
            final showArt = bounds.maxWidth >=
                MediaQuery.textScalerOf(context).scale(15) * 17;
            return Row(
              children: [
                if (showArt) ...[
                  Container(
                    width: 76,
                    height: 90,
                    decoration: BoxDecoration(
                      color: c.tint(subjectId),
                      borderRadius: AppShape.field,
                    ),
                    padding: const EdgeInsets.all(5),
                    child: LearnArt(subject: subjectId, compact: true),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (sample) ...[
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: AyreChip(label: 'Sample', tone: ChipTone.neutral),
                        ),
                        const SizedBox(height: 6),
                      ],
                      AyreText(
                        '${(index + 1).toString().padLeft(2, '0')} / $range',
                        style: c.meta.copyWith(color: accent),
                      ),
                      const SizedBox(height: 4),
                      AyreText(title, style: c.sectionTitle),
                      const SizedBox(height: 4),
                      AyreText(detail, style: c.meta),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                minHeight: 5,
                                value: total == 0 ? 0 : done / total,
                                backgroundColor: c.raised,
                                color: c.progress,
                                semanticsLabel:
                                    'Path progress, $done of $total ${total == 1 ? 'lesson' : 'lessons'} complete',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ExcludeSemantics(
                            child: AyreText('$done/$total', style: c.meta),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  AyreIcon(AyreGlyph.forward, color: c.forest, size: 18),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class CollectedConcepts extends StatelessWidget {
  const CollectedConcepts({super.key});

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    return LearnPage(
      title: 'Concepts you’ve learned',
      child: LearnList(
        children: [
          for (final lesson in library.articles.where(library.explored))
            LessonRow(lesson: lesson, note: lesson.summary),
        ],
      ),
    );
  }
}

class _AboutLearn extends StatelessWidget {
  const _AboutLearn();

  static const _sources = [
    (
      'SEBI’s guide to the Research Analyst’s role',
      'https://investor.sebi.gov.in/research_analyst.html',
    ),
    (
      'Standard market risk warning',
      'https://www.sebi.gov.in/sebi_data/attachdocs/feb-2026/1770375507051.pdf#page=34',
    ),
    (
      'Registration disclaimer',
      'https://www.sebi.gov.in/sebi_data/attachdocs/feb-2026/1770375507051.pdf#page=37',
    ),
  ];

  Future<void> _open(BuildContext context, String url) async {
    try {
      if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // The device may not have a browser available.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Couldn’t open this source.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final library = LearningScope.of(context);
    return LearnPage(
      title: 'About Investee Learn',
      child: LearnList(
        children: [
          Text('Investee Learn', style: c.pageTitle),
          const SizedBox(height: 12),
          Text(
            'What happens after you place an order? Why can a business make a profit and still run short of cash? Start with the question you have today, or work through a learning path from the beginning.',
            style: c.reading,
          ),
          const LearnHeading('Where do Investee’s stock recommendations come from?'),
          Text(
            'A Research Analyst (RA) studies a company, its business and the factors that could affect its share price. The stock recommendations you see on Investee are based on that research. Each one reflects the analyst’s view when it was published.',
            style: c.reading,
          ),
          const SizedBox(height: 8),
          const ResearchDisclosure(),
          const LearnHeading('About the Learn tab'),
          Text(
            'The lessons use fictional stocks, prices and trades to explain how the market works. These examples are for learning only. They don’t show the analyst’s past performance or tell you which stocks to buy, hold or sell. These lessons explain findings from studies by the Securities and Exchange Board of India (SEBI).',
            style: c.reading,
          ),
          for (final id in const ['sebi_derivatives', 'sebi_behaviour'])
            if (library.find(id) case final lesson?) LessonRow(lesson: lesson),
          const SizedBox(height: 20),
          AyreCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Market risk', style: c.label),
                const SizedBox(height: 6),
                Text(kMarketRiskStatement, style: c.reading),
                const SizedBox(height: 16),
                Text('Registration and returns', style: c.label),
                const SizedBox(height: 6),
                Text(kSebiRegistrationDisclaimer, style: c.reading),
              ],
            ),
          ),
          const LearnHeading('Sources'),
          for (final (title, url) in _sources)
            LearnRow(
              title: title,
              trailing: AyreIcon(AyreGlyph.external, color: c.link),
              onTap: () => _open(context, url),
            ),
        ],
      ),
    );
  }
}
