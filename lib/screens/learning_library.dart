import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../learning/behavior_labs.dart';
import '../learning/contextual_learning.dart';
import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_catalog.dart';
import '../learning/learning_glossary.dart';
import '../learning/learning_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_sheet.dart';
import '../widgets/responsive.dart';
import 'lesson_screen.dart';
import 'practice_screen.dart';

void openLesson(
  BuildContext context,
  Lesson lesson, {
  bool resume = false,
  bool lab = false,
}) {
  showLearnPage(
    context,
    LessonScreen(lesson: lesson, resume: resume, lab: lab),
  );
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
    final reading =
        library.progress.places.containsKey(lesson.id) ||
        library.progress.recent.contains(lesson.id);
    final metadata = [
      if (lesson.number case final number?) 'Lesson $number',
      if (showSubject) lesson.subject.title,
      '${lesson.minutes} min',
      if (explored)
        'Complete'
      else if (reading && library.stepOf(lesson) > 0)
        'Step ${library.stepOf(lesson)} of ${lesson.pages.length}'
      else if (lesson.hasLab)
        'Interactive',
    ].join(' · ');
    return LearnRow(
      title: lesson.title,
      subtitle: note ?? metadata,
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
        lab: lab,
        resume: !lab && (resume || (reading && !explored)),
      ),
    );
  }
}

class SubjectScreen extends StatelessWidget {
  const SubjectScreen({super.key, required this.subject});

  final LearningSubject subject;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final library = LearningScope.of(context);
    final lessons = library.inSubject(subject);
    final minutes = lessons.fold<int>(0, (sum, item) => sum + item.minutes);
    final done = lessons.where(library.explored).length;
    final inProgress = library.progress.recent
        .map(library.find)
        .whereType<Lesson>()
        .where(
          (lesson) =>
              lesson.subject.id == subject.id && !library.explored(lesson),
        )
        .firstOrNull;
    final current =
        inProgress ??
        lessons.where((lesson) => !library.explored(lesson)).firstOrNull;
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
          onPressed: () => showLearnPage(context, const LearningSearch()),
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
                    final wordWidth = c.dark
                        ? widestWordWidth(context, subject.title, heading)
                        : 0.0;
                    final showArt =
                        bounds.maxWidth >= 102 + math.max(12 * scaled, wordWidth);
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
                              AyreText(pathLabel, style: c.kicker.copyWith(color: accent)),
                              const SizedBox(height: 6),
                              Semantics(
                                header: true,
                                child: AyreText(subject.title, style: heading),
                              ),
                              const SizedBox(height: 6),
                              AyreText('${subject.level} · $minutes min', style: c.meta),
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
                  AyreText('$done of ${lessons.length} complete', style: c.meta),
                ],
              ],
            ),
          ),
          if (lessons.isNotEmpty) ...[
            if (current != null) ...[
              const SizedBox(height: 14),
              AyreCard(
                radius: AppRadius.control,
                color: c.dark ? c.raised : c.accent,
                borderColor: c.dark ? context.tokens.featuredBorder : c.accent,
                onTap: () => openLesson(context, current, resume: true),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AyreText(
                            [
                              if (inProgress != null) 'Continue' else 'Start here',
                              if (current.number case final n?) 'Lesson $n',
                              if (library.stepOf(current) > 0)
                                'Step ${library.stepOf(current)} of ${current.pages.length}',
                            ].join(' · '),
                            style: c.kicker.copyWith(
                              color: c.dark ? c.forest : c.onAccent,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AyreText(
                            current.title,
                            style: c.dark
                                ? c.label
                                : c.label.copyWith(color: c.onAccent),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AyreIcon(
                      AyreGlyph.forward,
                      color: c.dark ? c.link : c.onAccent,
                    ),
                  ],
                ),
              ),
            ],
            LearnHeading(subject.order.isEmpty ? 'Articles' : 'In this path'),
            for (final lesson in lessons)
              _TrailStop(
                lesson: lesson,
                done: library.explored(lesson),
                current: current?.id == lesson.id,
              ),
          ],
          if (next != null) ...[
            LearnHeading(next.order.isEmpty ? 'Further reading' : 'Next path'),
            LearnRow(
              title: next.title,
              subtitle: next.level,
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
              ? AyreIcon(AyreGlyph.document, color: current ? c.onAccent : accent)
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
        else if (step > 0)
          'Step $step of ${lesson.pages.length}'
        else if (current)
          'Up next',
        '${lesson.minutes} min',
        if (lesson.hasLab) 'Interactive',
        if (saved) 'Saved',
      ].join(' · '),
      trailing: done
          ? AyreIcon(AyreGlyph.check, color: c.forest)
          : null,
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
  'loss_recovery': (
    'Loss recovery',
    'Gain needed to recover',
  ),
  'position_size': (
    'Position size',
    'Shares within your risk budget',
  ),
  'risk_win_rate': (
    'Risk and win rate',
    'Wins needed to break even',
  ),
  'cost_drag': (
    'Trading costs',
    'Your result after costs',
  ),
  'compounding': (
    'Compounding',
    'Steady growth and setbacks',
  ),
  'option_payoff': (
    'Option payoff',
    'Buyer’s result at expiry',
  ),
  'leverage_lots': (
    'Leverage and lots',
    'Price changes across a lot',
  ),
};

String? _calculatorFor(Lesson lesson) {
  for (final page in lesson.pages) {
    for (final block in page.blocks) {
      if (_calculators.containsKey(block.widgetKey)) return block.widgetKey;
    }
  }
  return null;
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
                      ? AyreIcon(AyreGlyph.check, color: LearnColors.of(sheet).forest)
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
    final groups = <LearningSubject, List<Lesson>>{};
    for (final subject in library.collections) {
      final lessons = library.inSubject(subject).where((lesson) {
        if (widget.calculators) return _calculatorFor(lesson) != null;
        return !widget.labs || lesson.hasLab;
      }).toList();
      if (lessons.isNotEmpty) groups[subject] = lessons;
    }
    final filter = groups.keys.where((s) => s.id == _path).firstOrNull;
    final items = <Widget>[
      if (widget.calculators)
        Text(
          'Change one number at a time and watch which part of the result changes.',
          style: c.reading,
        )
      else if (widget.labs)
        Text(
          'What do you think will happen next? Take a guess if you like, then read the explanation to see why it worked out that way.',
          style: c.reading,
        ),
      if (widget.calculators || widget.labs)
        LearnDisclosure(
          title: 'Simplified examples',
          child: Text(
            'Each exercise focuses on one concept. A real order might take time to complete, trade at a different price or stay unfilled. Charges can change your result too. The examples show how the maths works. They don’t predict your return.',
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
      for (final lesson in groups[subject]!) {
        final calculator = widget.calculators
            ? _calculators[_calculatorFor(lesson)]
            : null;
        if (calculator == null) {
          items.add(LessonRow(lesson: lesson, lab: widget.labs));
        } else {
          items.add(
            LearnRow(
              title: calculator.$1,
              subtitle: calculator.$2,
              leading: AyreIcon(AyreGlyph.sliders, color: c.chapterInk(subject.id)),
              onTap: () => openLesson(context, lesson, lab: true),
            ),
          );
        }
      }
    }
    return LearnPage(
      title: widget.calculators
          ? 'Educational calculators'
          : widget.labs
          ? 'Learn by doing'
          : 'All lessons',
      actions: [
        IconButton(
          tooltip: 'Search Learn',
          onPressed: () => showLearnPage(context, const LearningSearch()),
          icon: AyreIcon(AyreGlyph.search, color: c.forest),
        ),
      ],
      child: Column(
        children: [
          if (groups.length > 1 && !widget.calculators)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpace.gutterOf(context)),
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

List<Widget> toolRows(BuildContext context, {bool Function(String)? matches}) {
  final library = LearningScope.of(context);
  final c = LearnColors.of(context);
  final tools = <(String, AyreGlyph, String, Widget)>[
    ('Glossary', AyreGlyph.learn, 'terms definitions', const GlossaryScreen()),
    ('Practice', AyreGlyph.refresh, 'review flashcards', const PracticeScreen()),
    (
      'Educational calculators',
      AyreGlyph.sliders,
      _calculators.values.map((item) => item.$1).join(' '),
      const BrowseLessons(calculators: true),
    ),
    ('Interactive lessons', AyreGlyph.play, 'learn by doing labs', const BrowseLessons(labs: true)),
    if (library.find('pretrade_checklist') case final checklist?)
      ('Review checklist', AyreGlyph.check, 'check list', ReflectionTool(lesson: checklist)),
    if (library.find('trade_journal') case final journal?)
      ('Personal journal', AyreGlyph.edit, 'reflection diary', ReflectionTool(lesson: journal)),
    ('Saved notes', AyreGlyph.document, 'takeaway', const SavedLibrary(notesOnly: true)),
    ('Your library', AyreGlyph.bookmark, 'recent saved bookmarks', const SavedLibrary()),
  ];
  return [
    for (final (label, icon, keywords, page) in tools)
      if (matches == null || matches('$label $keywords'))
        LearnRow(
          title: label,
          leading: AyreIcon(icon, color: c.forest),
          onTap: () => showLearnPage(context, page),
        ),
    if (matches != null)
      for (final topic in LearnContext.values)
        if (matches('${topic.title} how to read this what is this guide'))
          LearnRow(
            title: topic.title,
            leading: AyreIcon(AyreGlyph.about, color: c.forest),
            onTap: () => showLearnGuide(context, topic),
          ),
  ];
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
          AyreText(lesson.course.body, style: LearnColors.of(context).reading),
          const SizedBox(height: 20),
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
    final terms = glossaryTerms.where(
      (term) => progress.savedTerms.contains(term.name),
    ).toList();
    final recent = progress.recent.map(library.find).whereType<Lesson>().toList();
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
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final section in _Shelf.values)
              AyreFilterChip(
                label: '${section.label}  ${counts[section]}',
                selected: section == shelf,
                onTap: () => setState(() => _selected = section),
              ),
          ],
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
        for (final lesson in saved) LessonRow(lesson: lesson, showSubject: true),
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
          onPressed: () => showLearnPage(context, const LearningSearch()),
        ),
      ],
      child: LearnList(key: ValueKey(shelf), children: items),
    );
  }
}

class LearningSearch extends StatefulWidget {
  const LearningSearch({super.key});

  @override
  State<LearningSearch> createState() => _LearningSearchState();
}

class _LearningSearchState extends State<LearningSearch> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _normal(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r"['’]"), '')
      .replaceAll(RegExp(r'[-_/\s?!.,:–—]+'), ' ')
      .trim();

  void _clear() {
    _input.clear();
    setState(() => _query = '');
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final words = _query.split(' ');
    bool matches(String text) {
      final normal = _normal(text);
      return words.every(normal.contains);
    }

    final results = <Widget>[];
    if (_query.isEmpty) {
      results.add(
        Text(
          'Try a question or a term like “stop loss”.',
          style: c.reading,
        ),
      );
      results.add(
        LearnRow(
          title: 'All lessons',
          leading: AyreIcon(AyreGlyph.course, color: c.forest),
          onTap: () => showLearnPage(context, const BrowseLessons()),
        ),
      );
      results.addAll(toolRows(context));
    } else {
      final numberQuery = RegExp(r'^(?:lesson *)?#?(\d+)$').firstMatch(_query);
      final number = int.tryParse(numberQuery?.group(1) ?? '');
      final exact = number == null
          ? null
          : library.all.where((lesson) => lesson.number == number).firstOrNull;
      final terms = glossaryTerms
          .where(
            (term) =>
                term.names.any(matches) ||
                (_query.length > 2 && matches(term.definition)),
          )
          .toList();
      int termRank(GlossaryTerm term) {
        final names = term.names.map(_normal);
        if (names.contains(_query)) return 0;
        if (names.any((name) => name.startsWith(_query))) return 1;
        return term.names.any(matches) ? 2 : 3;
      }

      terms.sort((a, b) {
        final rank = termRank(a).compareTo(termRank(b));
        return rank == 0
            ? a.label.toLowerCase().compareTo(b.label.toLowerCase())
            : rank;
      });
      final direct = {
        for (final term in terms)
          if (term.names.any((name) => _normal(name) == _query)) term.lessonKey,
      };
      int priority(Lesson lesson) {
        if (direct.contains(lesson.key) || matches(lesson.title)) return 0;
        if (matches(lesson.subject.title)) return 1;
        return 2;
      }

      final lessons = library.all
          .where(
            (lesson) =>
                lesson != exact &&
                (direct.contains(lesson.key) || matches(lesson.searchText)),
          )
          .toList()
        ..sort((a, b) {
          final rank = priority(a).compareTo(priority(b));
          if (rank != 0) return rank;
          if (a.number != null && b.number != null) {
            return a.number!.compareTo(b.number!);
          }
          if (a.number != null || b.number != null) return a.number == null ? 1 : -1;
          return a.title.compareTo(b.title);
        });
      final collections = library.collections.where(
        (s) => matches([s.title, ...s.aliases].join(' ')),
      );
      if (exact != null) {
        results.add(LessonRow(lesson: exact, showSubject: true));
      }
      final tools = toolRows(context, matches: matches);
      if (tools.isNotEmpty) {
        results.add(const LearnHeading('Practice and reference'));
        results.addAll(tools);
      }
      for (final subject in collections) {
        results.add(
          LearnRow(
            title: subject.title,
            subtitle: 'Learning path',
            onTap: () => showLearnPage(context, SubjectScreen(subject: subject)),
          ),
        );
      }
      if (terms.isNotEmpty) {
        results.add(const LearnHeading('Definitions'));
        for (final term in terms.take(3)) {
          results.add(
            LearnRow(
              title: term.label,
              subtitle: term.definition,
              onTap: () => showDefinition(context, term),
            ),
          );
        }
        if (terms.length > 3) {
          results.add(
            LearnDisclosure(
              title: 'Show ${terms.length - 3} more definitions',
              child: Column(
                children: [
                  for (final term in terms.skip(3))
                    LearnRow(
                      title: term.label,
                      onTap: () => showDefinition(context, term),
                    ),
                ],
              ),
            ),
          );
        }
      }
      if (lessons.isNotEmpty) {
        results.add(LearnHeading('Lessons · ${lessons.length}'));
        for (final lesson in lessons) {
          results.add(LessonRow(lesson: lesson, showSubject: true));
        }
      }
      if (results.isEmpty) {
        results.addAll([
          Semantics(
            liveRegion: true,
            child: Text('No matches. Try a shorter term or a path name.', style: c.reading),
          ),
          LearnRow(
            title: 'Browse all lessons',
            onTap: () => showLearnPage(context, const BrowseLessons()),
          ),
          LearnRow(
            title: 'Open the glossary',
            onTap: () => showLearnPage(context, const GlossaryScreen()),
          ),
        ]);
      }
    }

    return LearnPage(
      title: 'Search Learn',
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.gutterOf(context),
              12,
              AppSpace.gutterOf(context),
              4,
            ),
            child: TextField(
              autofocus: true,
              controller: _input,
              focusNode: _focus,
              decoration: InputDecoration(
                hintText: 'Lessons, practice and terms',
                hintMaxLines: c.dark ? 2 : null,
                prefixIcon: AyreIcon(AyreGlyph.search, color: c.forest),
                suffixIcon: _input.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: _clear,
                        icon: AyreIcon(AyreGlyph.close, color: c.muted),
                      ),
              ),
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = _normal(value)),
            ),
          ),
          Expanded(
            child: LearnList(key: ValueKey(_query), children: results),
          ),
        ],
      ),
    );
  }
}

