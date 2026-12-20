import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../learning/contextual_learning.dart';
import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_catalog.dart';
import '../learning/learning_glossary.dart';
import '../learning/learning_repository.dart';
import '../services/app_lifecycle.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_masthead.dart';
import '../widgets/ayre_icons.dart';
import 'practice_screen.dart';
import '../widgets/ayre_tab_scroll.dart';
import 'daily_concept_screen.dart';
import 'learning_library.dart';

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
    final days = library.progress.days.length;
    return AyreTabScroll(
      controller: widget.scrollController,
      maxWidth: 760,
      onRefresh: library.refresh,
      header: AyreMasthead.tab(
        tone: AyreMastTone.learn,
        height: 146,
        overlap: 34,
        contentBottomClearance: 16,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Learn',
                  style: AppTypo.pageTitle(context.tokens, color: mast.ink),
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
        const SizedBox(height: 18),
        if (library.historyNotice case final message?)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(message, style: c.meta),
          ),
        if (_section == _Section.paths) ...[
          DailyConceptHero(day: _day, suggestion: library.upNext),
          LearnHeading(
            'Learning paths',
            action: 'All lessons',
            onTap: () => showLearnPage(context, const BrowseLessons()),
          ),
          Text(
            'Start with the question you have today, or work through a learning path from the beginning.',
            style: c.reading.copyWith(fontSize: 15, color: c.muted),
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
              subtitle: '${done.length} complete  ·  $days ${days == 1 ? "day" : "days"} of learning  ·  ${library.progress.weeklyMinutes} min this week',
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
          subtitle: 'Research, examples and market risks',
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
      Text('Learn by doing', style: c.title(26)),
      const SizedBox(height: 6),
      tool(
        'Practice',
        'Take one question at a time. Review tricky cards tomorrow.',
        AyreGlyph.refresh,
        const PracticeScreen(),
      ),
      tool(
        'Glossary',
        'Look up a word, see it in a short example and follow the lesson link to try it in context.',
        AyreGlyph.learn,
        const GlossaryScreen(),
      ),
      tool(
        'Educational calculators',
        'Change one number at a time and watch which part of the result changes.',
        AyreGlyph.sliders,
        const BrowseLessons(calculators: true),
      ),
      tool(
        'Interactive lessons',
        'Make a prediction, move a price or explore a sample report.',
        AyreGlyph.play,
        const BrowseLessons(labs: true),
      ),
      const LearnHeading('Notes and reflection'),
      if (library.find('pretrade_checklist') case final checklist?)
        tool(
          'Review checklist',
          'Use the six questions in lesson 59 to see which assumptions you’ve checked and which ones still need work.',
          AyreGlyph.check,
          ReflectionTool(lesson: checklist),
        ),
      if (library.find('trade_journal') case final journal?)
        tool(
          'Personal journal',
          'Write about a real choice or an imaginary one. The prompts in lesson 60 help you compare what you expected, how you felt and what you later learned.',
          AyreGlyph.edit,
          ReflectionTool(lesson: journal),
        ),
      tool(
        'Saved notes',
        'Return to your takeaways and the lessons behind them.',
        AyreGlyph.document,
        const SavedLibrary(notesOnly: true),
      ),
    ];
  }

  List<Widget> _guides(BuildContext context) {
    final c = LearnColors.of(context);
    return [
      Text('What is this?', style: c.title(26)),
      const SizedBox(height: 8),
      Text(
        'Find the same explanations you can open from cards and information buttons across Investee.',
        style: c.reading,
      ),
      const SizedBox(height: 12),
      for (final (topic, icon, detail) in const [
        (LearnContext.recommendations, AyreGlyph.document, 'Explore the details of a made-up (fictional) recommendation.'),
        (LearnContext.reports, AyreGlyph.report, 'Dates, outcomes and your own result'),
        (LearnContext.updates, AyreGlyph.bell, 'What an exit update means for your shares'),
        (LearnContext.registration, AyreGlyph.shield, 'What to look for in SEBI’s register'),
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
  paths('Paths'),
  tools('Tools'),
  guides('Guides');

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
      radius: 20,
      featured: !c.dark,
      borderColor: c.line,
      child: LayoutBuilder(
        builder: (context, bounds) {
          final stacked = MediaQuery.textScalerOf(context).scale(15) * 16 >
              bounds.maxWidth;
          final buttons = [
            for (final section in _Section.values)
              Semantics(
                selected: section == selected,
                button: true,
                inMutuallyExclusiveGroup: true,
                child: Material(
                  color: section == selected ? c.forest : c.surface,
                  animationDuration: Duration.zero,
                  borderRadius: BorderRadius.circular(15),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () => onSelect(section),
                    child: Builder(
                      builder: (context) {
                        final focused = Focus.maybeOf(context)?.hasFocus ?? false;
                        final ink = section == selected ? c.paper : c.muted;
                        return Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              width: 2,
                              color: focused ? ink : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            section.label,
                            textAlign: TextAlign.center,
                            style: c.label.copyWith(fontSize: 15, color: ink),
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
        color: c.tint('market'),
        borderRadius: BorderRadius.circular(14),
      ),
      child: AyreIcon(glyph, color: c.forest, size: 23),
    );
  }
}

class _PathCard extends StatelessWidget {
  const _PathCard({required this.subject, required this.index});

  final LearningSubject subject;
  final int index;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final lessons = library.inSubject(subject);
    final numbers = lessons.map((lesson) => lesson.number).whereType<int>();
    final done = lessons.where(library.explored).length;
    final accent = c.chapterInk(subject.id);
    final range = numbers.isEmpty
        ? subject.level
        : 'Lessons ${numbers.first}–${numbers.last}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AyreCard(
        radius: 19,
        padding: const EdgeInsets.all(14),
        onTap: () => showLearnPage(context, SubjectScreen(subject: subject)),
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
                      color: c.tint(subject.id),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.all(5),
                    child: LearnArt(subject: subject.id, compact: true),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '0${index + 1}   /   $range',
                        style: c.meta.copyWith(color: accent),
                      ),
                      const SizedBox(height: 4),
                      Text(subject.title, style: c.title(21)),
                      const SizedBox(height: 4),
                      Text(subject.level, style: c.meta),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                minHeight: 5,
                                value: lessons.isEmpty ? 0 : done / lessons.length,
                                backgroundColor: c.line,
                                color: accent,
                                semanticsLabel: 'Path progress',
                                semanticsValue: '$done of ${lessons.length} lessons complete',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ExcludeSemantics(
                            child: Text('$done/${lessons.length}', style: c.meta),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AyreIcon(AyreGlyph.forward, color: accent, size: 18),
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
    return LearnPage(
      title: 'About Investee Learn',
      child: LearnList(
        children: [
          Text('Investee Learn', style: c.title()),
          const SizedBox(height: 12),
          Text(
            'What happens after you place an order? Why can a business make a profit and still run short of cash? Start with the question you have today, or work through a learning path from the beginning.',
            style: c.reading,
          ),
          const LearnHeading('Where do Investee’s stock recommendations come from?'),
          Text(
            'A Research Analyst (RA) studies a company, its business and the factors that could affect its share price. The stock recommendations you see on Investee are based on that research. Each one reflects the analyst’s view when it was published. It doesn’t take your personal finances, goals or ability to bear a loss into account.',
            style: c.reading,
          ),
          const LearnHeading('About the Learn tab'),
          Text(
            'The lessons use fictional stocks, prices and trades to explain how the market works. These examples are for learning only. They don’t show the analyst’s past performance or tell you which stocks to buy, hold or sell. Lessons 71 and 72 explain findings from studies by the Securities and Exchange Board of India (SEBI).',
            style: c.reading,
          ),
          const SizedBox(height: 20),
          AyreCard(
            color: c.tint('risk'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Market risk', style: c.label),
                const SizedBox(height: 6),
                Text(
                  'Investment in securities market are subject to market risks. Read all the related documents carefully before investing.',
                  style: c.reading,
                ),
                const SizedBox(height: 16),
                Text('Registration and returns', style: c.label),
                const SizedBox(height: 6),
                Text(
                  'Registration granted by SEBI and certification from NISM in no way guarantee performance of the intermediary or provide any assurance of returns to investors.',
                  style: c.reading,
                ),
              ],
            ),
          ),
          const LearnHeading('Sources'),
          for (final (title, url) in _sources)
            LearnRow(
              title: title,
              trailing: AyreIcon(AyreGlyph.external, color: c.forest),
              onTap: () => _open(context, url),
            ),
        ],
      ),
    );
  }
}
