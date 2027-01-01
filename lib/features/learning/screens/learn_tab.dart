import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/core/lifecycle/app_lifecycle.dart';
import 'package:ayre_scanner/features/learning/catalog/learning_catalog.dart';
import 'package:ayre_scanner/features/learning/glossary/learning_glossary.dart';
import 'package:ayre_scanner/features/learning/illustrations/learn_art.dart';
import 'package:ayre_scanner/features/learning/library/learning_library.dart';
import 'package:ayre_scanner/features/learning/practice/practice_screen.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/features/legal/legal_content.dart'
    show kMarketRiskStatement, kSebiRegistrationDisclaimer;
import 'package:ayre_scanner/features/legal/research_disclosure.dart';
import 'package:ayre_scanner/features/onboarding/first_use_tip.dart';
import 'package:ayre_scanner/shared/animations/change_transition.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/feedback/device_action.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart'
    show AyreBusyIndicator;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_masthead.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_scroll.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'daily_concept_screen.dart';

class LearnTab extends StatefulWidget {
  const LearnTab({super.key, this.active = true, this.scrollController});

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
    AppLifecycleService.instance.addListener(_resume);
  }

  @override
  void didUpdateWidget(LearnTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) {
      _rollDay();
    }
  }

  void _resume() {
    if (!widget.active) return;
    setState(_rollDay);
  }

  @override
  void dispose() {
    _midnight?.cancel();
    AppLifecycleService.instance.removeListener(_resume);
    super.dispose();
  }

  // Keep the mast and scroll view fixed. Only the leading content settles
  // after a section change. Recycled rows mount at their final position.
  Widget _sectionLead(Widget child) =>
      ChangeTransition(change: _section, child: child);

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final done = library.articles.where(library.explored).toList();
    final paths = library.collections.where((s) => s.order.isNotEmpty);
    const readingWidth = AppBreakpoints.contentMaxWidth;
    final mast = context.tokens.mastLearn;
    final next = _section == _Section.paths && library.hydrated
        ? library.upNext
        : null;
    final menu = switch (_section) {
      _Section.paths => const <Widget>[],
      _Section.tools => _tools(context, library),
      _Section.guides => _guides(context),
    };
    return AyreTabScroll(
      controller: widget.scrollController,
      maxWidth: readingWidth,
      header: AyreMastScaffold(
        maxWidth: readingWidth,
        mast: AyreMasthead.tab(
          overlap: AppShape.mastOverlap,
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
                onTap: () => openLearnSearch(context),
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
        overlapChild: _SectionPicker(
          selected: _section,
          onSelect: (section) {
            if (_section == section) return;
            AppHaptics.selection(context);
            setState(() => _section = section);
          },
        ),
      ),
      children: [
        const SizedBox(height: AppSpace.s13),
        if (library.historyNotice case final message?)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(message, style: c.meta),
          ),
        if (_section == _Section.paths) ...[
          if (done.isNotEmpty && next != null)
            InkWell(
              borderRadius: AppShape.field,
              onTap: () => showLearnPage(context, const CollectedConcepts()),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
                child: Row(
                  children: [
                    AyreIcon(AyreGlyph.check, color: c.forest, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AyreText(
                            '${done.length} ${done.length == 1 ? 'lesson' : 'lessons'} complete',
                            style: c.meta.copyWith(color: c.link, fontWeight: FontWeight.w700),
                          ),
                          AyreText(
                            '${library.progress.weeklyMinutes} min this week',
                            style: c.meta,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AyreIcon(AyreGlyph.forward, color: c.forest, size: 16),
                  ],
                ),
              ),
            ),
          if (!library.hydrated)
            AyreBusyIndicator.linear(
              color: c.progress,
              semanticsLabel: 'Loading your progress',
            )
          else if (next != null)
            _sectionLead(LessonEntryCard(lesson: next, showSubject: true))
          else if (done.isNotEmpty)
            _sectionLead(
              LearnRow(
                title: 'All lessons complete',
                subtitle: 'Review your lessons and takeaways',
                leading: AyreIcon(AyreGlyph.check, color: c.forest),
                onTap: () => showLearnPage(context, const CollectedConcepts()),
              ),
            ),
          _sectionLead(
            DailyConceptHero(day: _day, featuredLessonId: next?.id),
          ),
          LearnHeading(
            'Learning paths',
            action: 'All lessons',
            onTap: () => showLearnPage(context, const BrowseLessons()),
          ),
          const FirstUseTip.learn(),
          if (paths.isNotEmpty)
            LearnMenu(
              children: [
                for (final (index, subject) in paths.indexed)
                  _PathRow(subject: subject, index: index),
              ],
            ),
          for (final subject in library.collections.where(
            (s) => s.order.isEmpty,
          ))
            LearnRow(
              title: subject.title,
              subtitle: subject.summary,
              leading: AyreIcon(AyreGlyph.document, color: c.forest),
              onTap: () =>
                  showLearnPage(context, SubjectScreen(subject: subject)),
            ),
        ] else
          for (final (i, child) in menu.indexed)
            i < 2 ? _sectionLead(child) : child,
      ],
    );
  }

  List<Widget> _tools(BuildContext context, LearningRepository library) {
    Widget tool(String title, String detail, AyreGlyph glyph, Widget page) =>
        LearnRow(
          divider: false,
          leading: LearnSymbolTile(glyph),
          title: title,
          subtitle: detail,
          onTap: () => showLearnPage(context, page),
        );

    return [
      const LearnHeading('Exercises', first: true),
      LearnMenu(
        children: [
          tool(
            'Flashcards',
            'Review due cards or choose a lesson',
            AyreGlyph.refresh,
            const PracticeScreen(),
          ),
          tool(
            'Interactive lessons',
            'Go straight to an activity',
            AyreGlyph.play,
            const BrowseLessons(labs: true),
          ),
          tool(
            'Educational calculators',
            'Explore costs, returns and risk',
            AyreGlyph.sliders,
            const BrowseLessons(calculators: true),
          ),
        ],
      ),
      const LearnHeading('Notes and reflection'),
      LearnMenu(
        children: [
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
        ],
      ),
    ];
  }

  List<Widget> _guides(BuildContext context) {
    final c = LearnColors.of(context);
    return [
      const LearnHeading('Terms and definitions', first: true),
      LearnMenu(
        color: c.sage,
        children: [
          LearnRow(
            divider: false,
            title: 'Glossary',
            subtitle: 'Find a term or abbreviation',
            leading: const LearnSymbolTile(AyreGlyph.learn),
            onTap: () => showLearnPage(context, const GlossaryScreen()),
          ),
        ],
      ),
      const LearnHeading('Investee guides'),
      LearnMenu(
        children: [
          for (final (topic, icon, detail) in const [
            (
              LearnContext.recommendations,
              AyreGlyph.document,
              'Explore a sample card',
            ),
            (LearnContext.reports, AyreGlyph.report, 'Dates and outcomes'),
            (LearnContext.updates, AyreGlyph.bell, 'What an exit update means'),
            (
              LearnContext.registration,
              AyreGlyph.shield,
              'Check SEBI’s register',
            ),
          ])
            LearnRow(
              divider: false,
              title: topic.title,
              subtitle: detail,
              leading: LearnSymbolTile(icon),
              onTap: () => showLearnGuide(context, topic),
            ),
        ],
      ),
      const LearnHeading('About Learn'),
      LearnMenu(
        children: [
          LearnRow(
            divider: false,
            title: 'About Investee Learn',
            subtitle: 'Research and market risks',
            leading: const LearnSymbolTile(AyreGlyph.about),
            onTap: () => showLearnPage(context, const _AboutLearn()),
          ),
        ],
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
      strongShadow: true,
      padding: const EdgeInsets.all(AppSpace.xxs),
      radius: AppRadius.control,
      color: c.sage,
      child: LayoutBuilder(
        builder: (context, bounds) {
          const selectedScale = 1.035;
          // Allow for both sides of the padding and focus outline. Use the
          // same fit for every selection so changing tabs cannot reflow them.
          final widths = [
            for (final section in _Section.values)
              singleLineTextWidth(context, section.label, c.label) *
                      selectedScale +
                  AppSpace.sm,
          ];
          final needed = widths.reduce((a, b) => a + b);
          final buttons = [
            for (final section in _Section.values)
              Semantics(
                selected: section == selected,
                button: true,
                inMutuallyExclusiveGroup: true,
                child: Material(
                  color: section == selected ? c.accent : c.sage,
                  animationDuration: Duration.zero,
                  borderRadius: AppShape.field,
                  child: InkWell(
                    borderRadius: AppShape.field,
                    onTap: () => onSelect(section),
                    child: Builder(
                      builder: (context) {
                        final focused =
                            Focus.maybeOf(context)?.hasFocus ?? false;
                        final ink = section == selected ? c.onAccent : c.muted;
                        return Container(
                          constraints: const BoxConstraints(
                            minHeight: AppSpace.minTarget,
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpace.xs,
                            horizontal: AppSpace.xxs,
                          ),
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
          if (needed > bounds.maxWidth) return Column(children: buttons);
          final equal = bounds.maxWidth / buttons.length;
          final useEqual = widths.every((width) => width <= equal);
          final spare = (bounds.maxWidth - needed) / buttons.length;
          return Row(
            children: [
              for (final (i, button) in buttons.indexed)
                SizedBox(
                  width: useEqual ? equal : widths[i] + spare,
                  child: button,
                ),
            ],
          );
        },
      ),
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
    level: 'Lessons 1–4',
    done: 2,
    total: 4,
    sample: true,
  );
}

class _PathRow extends StatelessWidget {
  const _PathRow({required this.subject, required this.index});

  final LearningSubject subject;
  final int index;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final lessons = library.inSubject(subject);
    return _PathCardContent(
      subjectId: subject.id,
      title: subject.title,
      detail: subject.summary,
      index: index,
      level: subject.level,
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
    required this.level,
    required this.done,
    required this.total,
    this.sample = false,
    this.onTap,
  });

  final String subjectId;
  final String title;
  final String detail;
  final int index;
  final String level;
  final int done;
  final int total;
  final bool sample;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final accent = c.chapterInk(subjectId);
    final content = LayoutBuilder(
      builder: (context, bounds) {
        final showArt = bounds.maxWidth >= MediaQuery.textScalerOf(context).scale(15) * 16;
        final progress = total == 0 ? 0.0 : done / total;
        final picture = Container(
          width: sample ? 60 : 44,
          height: sample ? 60 : 44,
          decoration: BoxDecoration(
            color: c.tint(subjectId),
            borderRadius: AppShape.field,
          ),
          padding: const EdgeInsets.all(4),
          child: LearnArt(subject: subjectId, compact: true),
        );
        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (sample) ...[
              const AyreChip(label: 'Sample', tone: ChipTone.neutral),
              const SizedBox(height: 6),
            ],
            AyreText(
              sample
                  ? '${(index + 1).toString().padLeft(2, '0')} / $level'
                  : 'Path ${index + 1} · $level',
              style: c.meta.copyWith(color: accent, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            AyreText(title, style: sample ? c.sectionTitle : c.label),
          ],
        );
        final progressLine = Row(
          children: [
            Expanded(
              child: ExcludeSemantics(
                child: LinearProgressIndicator(
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(4),
                  value: progress,
                  backgroundColor: c.raised,
                  color: c.progress,
                ),
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: bounds.maxWidth * .62),
              child: AyreText(
                '$done of $total complete',
                semanticsLabel: '$done of $total lessons complete',
                style: c.meta.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
        if (sample) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (showArt) ...[picture, const SizedBox(width: 12)],
                  Expanded(child: heading),
                ],
              ),
              const SizedBox(height: 10),
              AyreText(detail, style: c.reading.copyWith(fontSize: 15, height: 1.4)),
              const SizedBox(height: 12),
              progressLine,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showArt) ...[picture, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: heading),
                      const SizedBox(width: 8),
                      AyreIcon(AyreGlyph.forward, color: c.forest, size: 18),
                    ],
                  ),
                  const SizedBox(height: 4),
                  AyreText(detail, style: c.reading.copyWith(fontSize: 14, height: 1.4)),
                  const SizedBox(height: 8),
                  progressLine,
                ],
              ),
            ),
          ],
        );
      },
    );
    if (sample) {
      return AyreCard(padding: const EdgeInsets.all(14), child: content);
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppShape.field,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: content,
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
      title: 'Completed lessons',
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

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final library = LearningScope.of(context);
    return LearnPage(
      title: 'About Investee Learn',
      child: LearnList(
        children: [
          Text(
            'What happens after you place an order? Why can a business make a profit and still run short of cash? Start with the question you have today, or work through a learning path from the beginning.',
            style: c.reading,
          ),
          const LearnHeading(
            'Where do Investee’s stock recommendations come from?',
          ),
          Text(
            'A Research Analyst (RA) studies a company, its business and the factors that could affect its share price. The stock recommendations you see on Investee are based on that research. Each one reflects the analyst’s view when it was published.',
            style: c.reading,
          ),
          const SizedBox(height: 8),
          const ResearchDisclosure(),
          const LearnHeading('About the Learn tab'),
          Text(
            'Most lessons use fictional examples. They don’t show the analyst’s past performance or recommend trades. The two historical lessons identify the studies by the Securities and Exchange Board of India (SEBI) and the years they cover.',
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
            DeviceAction.link(
              Uri.parse(url),
              builder: (invoke, _) => LearnRow(
                title: title,
                external: true,
                trailing: AyreIcon(AyreGlyph.external, color: c.link),
                onTap: invoke,
              ),
            ),
        ],
      ),
    );
  }
}
