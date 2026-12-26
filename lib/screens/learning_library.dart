import 'dart:async' show Timer, unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../learning/behavior_labs.dart';
import '../learning/contextual_learning.dart';
import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_catalog.dart';
import '../learning/learning_glossary.dart';
import '../learning/learning_repository.dart';
import '../learning/lesson_models.dart' show LessonPage;
import '../theme/app_theme.dart';
import '../widgets/ayre_charts.dart' show ProgressRing;
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_sheet.dart';
import '../widgets/responsive.dart';
import '../widgets/state_views.dart' show AyreBusyIndicator;
import 'lesson_screen.dart';
import 'practice_screen.dart';

part 'learning_search.dart';

void openLesson(
  BuildContext context,
  Lesson lesson, {
  bool resume = false,
  bool lab = false,
  String? initialStep,
}) {
  final path = context.findAncestorWidgetOfExactType<SubjectScreen>();
  showLearnPage(
    context,
    LessonScreen(
      lesson: lesson,
      resume: resume,
      lab: lab,
      initialStep: initialStep,
      fromPath: path?.subject.id == lesson.subject.id,
    ),
  );
}

String _pathAction(LearningRepository library, Lesson lesson) {
  if (library.stepOf(lesson) > 0) return 'Resume lesson';
  final started = library.inSubject(lesson.subject).any(library.explored);
  return started ? 'Next lesson' : 'Start lesson';
}

/// Courses and each path offer a single entry with the same reading position.
class LessonEntryCard extends StatelessWidget {
  const LessonEntryCard({
    super.key,
    required this.lesson,
    this.showSubject = false,
  });

  final Lesson lesson;
  final bool showSubject;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final step = library.stepOf(lesson);
    final action = _pathAction(library, lesson);
    final details = [
      if (showSubject) lesson.subject.title,
      if (lesson.number case final n?) 'Lesson $n',
      '${lesson.minutes} min',
    ].join(' · ');
    return AyreCard(
      radius: AppRadius.control,
      color: c.dark ? context.tokens.mastLearn.fill : c.accent,
      borderColor: c.dark ? context.tokens.featuredBorder : c.accent,
      padding: const EdgeInsets.all(16),
      onTap: () => openLesson(context, lesson, resume: true),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AyreText(
                  step > 0
                      ? 'Resume · ${lesson.pages[step - 1].label}'
                      : action,
                  style: c.kicker.copyWith(color: c.dark ? c.ink : c.onAccent),
                ),
                const SizedBox(height: 6),
                AyreText(
                  lesson.title,
                  style: c.sectionTitle.copyWith(
                    color: c.dark ? c.ink : c.onAccent,
                  ),
                ),
                const SizedBox(height: 6),
                AyreText(
                  details,
                  style: c.dark ? c.meta : c.meta.copyWith(color: c.onAccent),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: c.surface,
                shape: BoxShape.circle,
              ),
              child: ProgressRing(
                value: library.fractionOf(lesson),
                size: 40,
                thickness: 3,
                label: AyreIcon(AyreGlyph.play, color: c.forest, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// A guide's illustrated experiment is interactive even when it doesn't
// use a simulator. Published lessons must supply an actual supported lab.
LessonPage? _activityFor(Lesson lesson) {
  if (lesson.isTool) return null;
  if (!lesson.usesGuide) return lesson.labPage;
  return lesson.pages.where((page) => page.id == 'play').firstOrNull;
}

class LessonRow extends StatelessWidget {
  const LessonRow({
    super.key,
    required this.lesson,
    this.showSubject = false,
    this.resume = false,
    this.lab = false,
    this.note,
  });

  final Lesson lesson;
  final bool showSubject;
  final bool resume;
  final bool lab;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final explored = library.explored(lesson);
    final step = library.stepOf(lesson);
    final activity = lab ? _activityFor(lesson) : null;
    final metadata = [
      if (activity != null)
        'Opens step ${lesson.pages.indexOf(activity) + 1} of ${lesson.pages.length}'
      else if (explored)
        'Complete'
      else if (step > 0)
        'Step $step of ${lesson.pages.length}',
      if (lesson.number case final number?)
        'Lesson $number'
      else if (showSubject)
        'Lesson',
      if (showSubject) lesson.subject.title,
      if (activity == null) '${lesson.minutes} min',
    ].join(' · ');
    return LearnRow(
      title: activity != null && lesson.usesGuide
          ? activity.label
          : lesson.title,
      subtitle: note == null ? metadata : textPreview(note!, words: 24),
      leading: MediaQuery.textScalerOf(context).scale(16) > 20
          ? null
          : Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: c.tint(lesson.subject.id),
                borderRadius: AppShape.field,
              ),
              child: LearnArt(
                subject: lesson.subject.id,
                concept: lesson.heroKey,
                compact: true,
              ),
            ),
      trailing: library.progress.bookmarks.contains(lesson.id)
          ? AyreIcon(
              AyreGlyph.bookmark,
              filled: true,
              size: 20,
              color: c.forest,
              semanticLabel: 'Saved',
            )
          : null,
      onTap: () => openLesson(
        context,
        lesson,
        initialStep: activity?.id,
        resume: activity == null && (resume || (step > 0 && !explored)),
      ),
    );
  }
}

// Use stable lesson keys so an additional published article cannot shift
// a topic boundary or acquire a bundled lesson number.
const _topicStarts = {
  'shares': 'Ownership and prices',
  'demat': 'From an order to your account',
  'candlesticks': 'Reading price charts',
  'indices': 'Companies and indices',
  'corporate_actions': 'Splits, bonuses and dividends',
  'levels': 'Entry, exit and risk',
  'risk_win_rate': 'Gains, losses and size',
  'cost_drag': 'Costs, samples and averages',
  'compounding': 'Growth, portfolio risk and tax',
  'recommendation_card': 'Reading a recommendation',
  'weekly_report_card': 'Reports and updates',
  'fundamentals': 'Sales, profit and cash',
  'pe': 'Valuation and financial ratios',
  'behavior_scenarios': 'Decisions under pressure',
  'outcome_bias': 'Judging the evidence',
  'pretrade_checklist': 'Reviewing your decisions',
  'futures_options': 'Futures and daily settlement',
  'call_put': 'Options and pricing',
  'leverage_lots': 'Exposure and settlement',
  'sebi_derivatives': 'What the SEBI studies measured',
  'scams': 'Checking a claim',
  'complaints': 'Complaints and account protection',
};

class SubjectScreen extends StatelessWidget {
  const SubjectScreen({super.key, required this.subject});

  final LearningSubject subject;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final library = LearningScope.of(context);
    if (!library.hydrated) {
      return LearnPage(
        title: subject.title,
        child: const Center(
          child: AyreBusyIndicator(semanticsLabel: 'Loading lessons'),
        ),
      );
    }
    final lessons = library.inSubject(subject);
    final firstExtra = lessons.where((item) => item.guide == null).firstOrNull;
    final minutes = lessons.fold<int>(0, (sum, item) => sum + item.minutes);
    final done = lessons.where(library.explored).length;
    final current = library.upNextIn(subject);
    final paths = library.collections.toList();
    final index = paths.indexWhere((path) => path.id == subject.id);
    final next = index >= 0 && index + 1 < paths.length
        ? paths[index + 1]
        : null;
    final numbers = lessons.map((l) => l.number).whereType<int>();
    final accent = c.chapterInk(subject.id);
    final pathLabel = numbers.isEmpty
        ? 'Articles'
        : 'Lessons ${numbers.first}–${numbers.last}';

    return LearnPage(
      title: subject.order.isEmpty ? 'More from Investee' : 'Learning path',
      actions: [
        IconButton(
          tooltip: 'Search Learn',
          onPressed: () => openLearnSearch(context),
          icon: AyreIcon(AyreGlyph.search, color: c.forest),
        ),
      ],
      child: LearnList(
        children: [
          AyreCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, bounds) {
                    final scaled = MediaQuery.textScalerOf(context).scale(16);
                    // Give whole words priority over the optional artwork.
                    var heading = c.pageTitle;
                    final wordWidth = widestWordWidth(
                      context,
                      subject.title,
                      heading,
                    );
                    final showArt =
                        bounds.maxWidth >=
                        102 + math.max(12 * scaled, wordWidth);
                    if (wordWidth > bounds.maxWidth) {
                      heading = heading.copyWith(
                        fontSize: math.max(
                          AppTextScale.cardTitle,
                          AppTextScale.page * bounds.maxWidth / wordWidth,
                        ),
                      );
                      // A smaller size may receive more nonlinear scaling.
                      if (widestWordWidth(context, subject.title, heading) >
                          bounds.maxWidth) {
                        heading = heading.copyWith(
                          fontSize: AppTextScale.cardTitle,
                        );
                      }
                    }
                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AyreText(
                                pathLabel,
                                style: c.kicker.copyWith(color: accent),
                              ),
                              const SizedBox(height: 6),
                              Semantics(
                                header: true,
                                child: AyreText(subject.title, style: heading),
                              ),
                              const SizedBox(height: 6),
                              AyreText(
                                '${subject.level} · $minutes min',
                                style: c.meta,
                              ),
                            ],
                          ),
                        ),
                        if (showArt) ...[
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 92,
                            height: 84,
                            child: LearnArt(subject: subject.id, compact: true),
                          ),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                AyreText(subject.summary, style: c.reading),
                if (lessons.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: done / lessons.length,
                      backgroundColor: c.raised,
                      color: c.progress,
                      semanticsLabel: 'Path progress',
                    ),
                  ),
                  const SizedBox(height: 8),
                  AyreText(
                    '$done of ${lessons.length} ${lessons.length == 1 ? 'lesson' : 'lessons'} complete',
                    style: c.meta,
                  ),
                ],
              ],
            ),
          ),
          if (lessons.isNotEmpty) ...[
            if (current != null) ...[
              const SizedBox(height: 14),
              LessonEntryCard(lesson: current),
            ],
            if (subject.order.isEmpty) const LearnHeading('Articles'),
            for (final lesson in lessons) ...[
              if (_topicStarts[lesson.guide?.key] case final topic?)
                LearnHeading(topic)
              else if (subject.order.isNotEmpty && lesson == firstExtra)
                const LearnHeading('Further reading'),
              _TrailStop(
                lesson: lesson,
                done: library.explored(lesson),
                current: current?.id == lesson.id,
              ),
            ],
          ],
          if (next != null) ...[
            LearnHeading(next.order.isEmpty ? 'Further reading' : 'Next path'),
            LearnRow(
              title: next.title,
              subtitle: next.summary,
              leading: SizedBox(
                width: 60,
                height: 48,
                child: LearnArt(subject: next.id, compact: true),
              ),
              onTap: () => Navigator.of(context).pushReplacement<void, void>(
                terminalRoute<void>(
                  builder: (_) => SubjectScreen(subject: next),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrailStop extends StatelessWidget {
  const _TrailStop({
    required this.lesson,
    required this.done,
    required this.current,
  });

  final Lesson lesson;
  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final library = LearningScope.of(context);
    final step = library.stepOf(lesson);
    final accent = c.chapterInk(lesson.subject.id);
    final saved = library.progress.bookmarks.contains(lesson.id);
    return LearnRow(
      title: lesson.title,
      leading: Container(
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: current ? c.accent : c.tint(lesson.subject.id),
          borderRadius: AppShape.field,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: lesson.number == null
              ? AyreIcon(
                  AyreGlyph.document,
                  color: current ? c.onAccent : accent,
                )
              : AyreText(
                  lesson.number.toString().padLeft(2, '0'),
                  semanticsLabel: 'Lesson ${lesson.number}',
                  style: c.label.copyWith(color: current ? c.onAccent : accent),
                ),
        ),
      ),
      subtitle: [
        if (done)
          'Complete'
        else if (current && step > 0)
          'Resume at step $step of ${lesson.pages.length}'
        else if (current)
          'Up next'
        else if (step > 0)
          'Step $step of ${lesson.pages.length}',
        '${lesson.minutes} min',
        if (saved) 'Saved',
      ].join(' · '),
      trailing: done ? AyreIcon(AyreGlyph.check, color: c.forest) : null,
      onTap: () => openLesson(context, lesson, resume: !done),
    );
  }
}

class BrowseLessons extends StatefulWidget {
  const BrowseLessons({super.key, this.labs = false, this.calculators = false});

  final bool labs;
  final bool calculators;

  @override
  State<BrowseLessons> createState() => _BrowseLessonsState();
}

const _calculators = <String, (String, String)>{
  'loss_recovery': ('Loss recovery', 'Gain needed to recover'),
  'position_size': ('Position size', 'Shares within your risk budget'),
  'risk_win_rate': ('Risk and win rate', 'Wins needed to break even'),
  'cost_drag': ('Trading costs', 'Your result after costs'),
  'compounding': ('Compounding', 'Steady growth and setbacks'),
  'option_payoff': ('Option payoff', 'Buyer’s result at expiry'),
  'leverage_lots': ('Leverage and lots', 'Price changes across a lot'),
};

// A published lesson can contain several activities. Open the page that
// contains the chosen calculator, even when a different lab comes first.
Iterable<({String title, String detail, String step})> _calculatorsFor(
  Lesson lesson,
) sync* {
  final listed = <String>{};
  for (final page in lesson.pages) {
    for (final block in page.blocks) {
      final key = block.widgetKey;
      final calculator = _calculators[key];
      if (key != null && calculator != null && listed.add(key)) {
        yield (title: calculator.$1, detail: calculator.$2, step: page.id);
      }
    }
  }
}

class _BrowseLessonsState extends State<BrowseLessons> {
  String _path = '';

  Future<void> _choose(List<LearningSubject> paths) async {
    final selected = await showAyreSheet<String>(
      context: context,
      builder: (sheet) => AyreSheet(
        title: 'Filter by path',
        child: Column(
          children: [
            for (final (key, label) in [
              ('', 'All paths'),
              for (final path in paths) (path.id, path.title),
            ])
              Semantics(
                selected: key == _path,
                child: LearnRow(
                  title: label,
                  trailing: key == _path
                      ? AyreIcon(
                          AyreGlyph.check,
                          color: LearnColors.of(sheet).forest,
                        )
                      : null,
                  onTap: () => Navigator.of(sheet).pop(key),
                ),
              ),
          ],
        ),
      ),
    );
    if (mounted && selected != null) setState(() => _path = selected);
  }

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final groups = <LearningSubject, List<Widget>>{};
    for (final subject in library.collections) {
      final rows = <Widget>[];
      for (final lesson in library.inSubject(subject)) {
        if (widget.calculators) {
          for (final calculator in _calculatorsFor(lesson)) {
            rows.add(
              LearnRow(
                title: calculator.title,
                subtitle: calculator.detail,
                leading: AyreIcon(
                  AyreGlyph.sliders,
                  color: c.chapterInk(subject.id),
                ),
                onTap: () =>
                    openLesson(context, lesson, initialStep: calculator.step),
              ),
            );
          }
        } else if (!widget.labs || _activityFor(lesson) != null) {
          rows.add(LessonRow(lesson: lesson, lab: widget.labs));
        }
      }
      if (rows.isNotEmpty) groups[subject] = rows;
    }
    final filter = groups.keys.where((s) => s.id == _path).firstOrNull;
    final items = <Widget>[
      if (widget.calculators)
        Text(
          'Change one number at a time to see its effect on the result.',
          style: c.reading,
        )
      else if (widget.labs)
        Text(
          'Choose an activity. Use Explain for a worked example or Contents '
          'to move through the lesson.',
          style: c.reading,
        ),
      if (widget.calculators || widget.labs)
        LearnDisclosure(
          title: 'About the examples',
          child: Text(
            'Examples use simplified assumptions. A real order may fill at a '
            'different price or stay unfilled. Fees can change the result.',
            style: c.reading,
          ),
        ),
      if (groups.isEmpty) Text('No lessons available.', style: c.reading),
    ];
    for (final subject in groups.keys) {
      if (filter != null && subject.id != filter.id) continue;
      items.add(
        LearnHeading(
          subject.title,
          action: 'View path',
          onTap: () => showLearnPage(context, SubjectScreen(subject: subject)),
        ),
      );
      items.addAll(groups[subject]!);
    }
    return LearnPage(
      title: widget.calculators
          ? 'Educational calculators'
          : widget.labs
          ? 'Interactive lessons'
          : 'All lessons',
      actions: [
        IconButton(
          tooltip: 'Search Learn',
          onPressed: () => openLearnSearch(context),
          icon: AyreIcon(AyreGlyph.search, color: c.forest),
        ),
      ],
      child: Column(
        children: [
          if (groups.length > 1)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpace.gutterOf(context),
              ),
              child: LearnRow(
                title: filter?.title ?? 'All paths',
                leading: AyreIcon(AyreGlyph.filter, color: c.forest),
                trailing: AyreIcon(AyreGlyph.down, color: c.forest),
                onTap: () => _choose(groups.keys.toList()),
              ),
            ),
          Expanded(
            child: LearnList(key: ValueKey(filter?.id), children: items),
          ),
        ],
      ),
    );
  }
}

class ReflectionTool extends StatelessWidget {
  const ReflectionTool({super.key, required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return LearnPage(
      title: lesson.key == 'trade_journal'
          ? 'Personal journal'
          : 'Review checklist',
      child: LearnList(
        children: [
          if (lesson.key != 'trade_journal') ...[
            AyreText(
              lesson.course.body,
              style: LearnColors.of(context).reading,
            ),
            const SizedBox(height: 20),
          ],
          buildBehaviorLab(lesson.key)!,
          const LearnHeading('Related reading'),
          LessonRow(lesson: lesson),
        ],
      ),
    );
  }
}

enum _Shelf {
  lessons('Lessons'),
  terms('Terms'),
  notes('Notes'),
  recent('Recent');

  const _Shelf(this.label);
  final String label;
}

class SavedLibrary extends StatefulWidget {
  const SavedLibrary({super.key, this.notesOnly = false});

  final bool notesOnly;

  @override
  State<SavedLibrary> createState() => _SavedLibraryState();
}

class _SavedLibraryState extends State<SavedLibrary> {
  _Shelf? _selected;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final progress = library.progress;
    final c = LearnColors.of(context);
    final saved = progress.bookmarks
        .toList()
        .reversed
        .map(library.find)
        .whereType<Lesson>()
        .toList();
    final terms = glossaryTerms
        .where((term) => progress.savedTerms.contains(term.name))
        .toList();
    final recent = progress.recent
        .map(library.find)
        .whereType<Lesson>()
        .toList();
    final counts = {
      _Shelf.lessons: saved.length,
      _Shelf.terms: terms.length,
      _Shelf.notes: progress.notes.length,
      _Shelf.recent: recent.length,
    };
    final shelf = widget.notesOnly
        ? _Shelf.notes
        : _selected ??
              counts.keys.where((s) => counts[s]! > 0).firstOrNull ??
              _Shelf.lessons;
    final items = <Widget>[
      if (!widget.notesOnly)
        LayoutBuilder(
          builder: (context, bounds) {
            final scale = MediaQuery.textScalerOf(context);
            final single = scale.scale(14) > 18 || bounds.maxWidth < 292;
            final width = single ? bounds.maxWidth : (bounds.maxWidth - 8) / 2;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final section in _Shelf.values)
                  SizedBox(
                    width: width,
                    child: AyreFilterChip(
                      label: section.label,
                      count: counts[section],
                      selected: section == shelf,
                      onTap: () => setState(() => _selected = section),
                    ),
                  ),
              ],
            );
          },
        ),
      LearnHeading(switch (shelf) {
        _Shelf.lessons => 'Saved lessons',
        _Shelf.terms => 'Saved terms',
        _Shelf.notes => 'Lesson notes',
        _Shelf.recent => 'Recently opened',
      }),
      if (shelf == _Shelf.lessons) ...[
        if (saved.isEmpty)
          LearnRow(
            title: 'Browse lessons',
            subtitle: 'Bookmark a lesson to save it',
            onTap: () => showLearnPage(context, const BrowseLessons()),
          ),
        for (final lesson in saved)
          LessonRow(lesson: lesson, showSubject: true),
      ],
      if (shelf == _Shelf.terms) ...[
        if (terms.isEmpty)
          LearnRow(
            title: 'Browse the glossary',
            subtitle: 'Save a term from its definition',
            onTap: () => showLearnPage(context, const GlossaryScreen()),
          ),
        for (final term in terms)
          LearnRow(
            title: term.label,
            subtitle: term.definition,
            onTap: () => showDefinition(context, term),
          ),
      ],
      if (shelf == _Shelf.notes) ...[
        if (progress.notes.isEmpty)
          LearnRow(
            title: 'Browse lessons',
            subtitle: 'Save a note from any lesson.',
            onTap: () => showLearnPage(context, const BrowseLessons()),
          ),
        for (final entry in progress.notes.entries)
          if (library.find(entry.key) case final lesson?)
            LessonRow(lesson: lesson, note: entry.value)
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: AyreText(entry.value, selectable: true, style: c.reading),
            ),
      ],
      if (shelf == _Shelf.recent) ...[
        if (recent.isEmpty)
          LearnRow(
            title: 'Browse lessons',
            subtitle: 'Your reading history',
            onTap: () => showLearnPage(context, const BrowseLessons()),
          ),
        for (final lesson in recent)
          LessonRow(lesson: lesson, showSubject: true),
      ],
    ];
    return LearnPage(
      title: widget.notesOnly ? 'Saved notes' : 'Your library',
      actions: [
        IconButton(
          tooltip: 'Keeping notes private',
          icon: AyreIcon(AyreGlyph.lock, color: c.forest),
          onPressed: () => showAyreSheet<void>(
            context: context,
            builder: (sheet) => AyreSheet(
              title: 'Keeping notes private',
              child: Text(
                'Your saved learning progress, notes, reviews and exercise answers stay on this device for your account. They don’t sync to another device. Leave out passwords, account numbers and approval codes.',
                style: LearnColors.of(sheet).reading,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Search Learn',
          icon: AyreIcon(AyreGlyph.search, color: c.forest),
          onPressed: () => openLearnSearch(context),
        ),
      ],
      child: LearnList(key: ValueKey(shelf), children: items),
    );
  }
}
