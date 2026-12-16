import 'package:flutter/material.dart';

import '../learning/behavior_labs.dart';
import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_catalog.dart';
import '../learning/learning_glossary.dart';
import '../learning/learning_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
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
      if (showSubject) lesson.subject.title,
      lesson.metadata,
      if (explored)
        'Complete'
      else if (reading && library.stepOf(lesson) > 0)
        'Step ${library.stepOf(lesson)} of ${lesson.pages.length}',
    ].join('  ·  ');
    return LearnRow(
      title: lesson.title,
      subtitle: note == null ? metadata : '$note\n$metadata',
      leading: SizedBox(
        width: 50,
        height: 50,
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
        resume: resume || (reading && !explored),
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

    return LearnPage(
      title: 'Learning path',
      child: LearnList(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.tint(subject.id),
              borderRadius: BorderRadius.circular(20),
            ),
            child: SizedBox(height: 158, child: LearnArt(subject: subject.id)),
          ),
          const SizedBox(height: 18),
          Text('${subject.level}  ·  $minutes min', style: c.meta),
          const SizedBox(height: 5),
          Text(subject.title, style: c.title()),
          const SizedBox(height: 12),
          Text(subject.summary, style: c.reading),
          const SizedBox(height: 16),
          if (lessons.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: done / lessons.length,
                backgroundColor: c.line,
                color: c.forest,
                semanticsLabel: 'Path progress',
              ),
            ),
            const SizedBox(height: 8),
            Text('$done of ${lessons.length} lessons complete', style: c.meta),
            const SizedBox(height: 16),
            if (current != null)
              AyreButton(
                label: inProgress != null ? 'Continue' : 'Start here',
                glyph: AyreGlyph.forward,
                onPressed: () => openLesson(context, current, resume: true),
              ),
            const SizedBox(height: 14),
            for (var i = 0; i < lessons.length; i++)
              _TrailStop(
                lesson: lessons[i],
                done: library.explored(lessons[i]),
                current: current?.id == lessons[i].id,
                number: i + 1,
                first: i == 0,
                last: i == lessons.length - 1,
              ),
          ],
          if (next != null) ...[
            const LearnHeading('Next path'),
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
    required this.number,
    required this.first,
    required this.last,
  });

  final Lesson lesson;
  final bool done;
  final bool current;
  final int number;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final indent = (number % 4 == 2
        ? 12.0
        : number % 4 == 0
        ? 0.0
        : 6.0);
    return Stack(
      children: [
        PositionedDirectional(
          start: 23,
          top: first ? 30 : 0,
          bottom: last ? null : 0,
          height: last ? (first ? 0 : 30) : null,
          child: Container(width: 2, color: c.line),
        ),
        PositionedDirectional(
          start: indent,
          top: 12,
          child: ExcludeSemantics(
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? c.forest
                    : current
                    ? c.sage
                    : c.paper,
                border: Border.all(
                  color: current || done ? c.forest : c.line,
                  width: current ? 2.5 : 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: FittedBox(
                child: Text(
                  '$number',
                  style: c.label.copyWith(
                    color: done
                        ? c.paper
                        : current
                        ? c.forest
                        : c.muted,
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 52),
          child: Semantics(
            label:
                'Lesson $number, ${done
                    ? "complete"
                    : current
                    ? "up next"
                    : "upcoming"}',
            child: LessonRow(lesson: lesson),
          ),
        ),
      ],
    );
  }
}

class BrowseLessons extends StatelessWidget {
  const BrowseLessons({super.key, this.labs = false, this.calculators = false});

  final bool labs;
  final bool calculators;

  static const _calculatorKeys = {
    'loss_recovery',
    'position_size',
    'risk_win_rate',
    'cost_drag',
    'compounding',
    'option_payoff',
    'leverage_lots',
  };

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final items = <Widget>[];
    for (final subject in library.collections) {
      final lessons = library
          .inSubject(subject)
          .where(
            (lesson) =>
                (!labs || lesson.hasLab) &&
                (!calculators ||
                    lesson.pages.any(
                      (page) => page.blocks.any(
                        (block) => _calculatorKeys.contains(block.widgetKey),
                      ),
                    )),
          );
      if (lessons.isEmpty) continue;
      items.add(
        LearnHeading(
          subject.title,
          action: 'View path',
          onTap: () => showLearnPage(context, SubjectScreen(subject: subject)),
        ),
      );
      for (final lesson in lessons) {
        items.add(LessonRow(lesson: lesson, lab: labs || calculators));
      }
    }
    return LearnPage(
      title: calculators
          ? 'Calculators'
          : labs
          ? 'Learn by doing'
          : 'All lessons',
      actions: [
        IconButton(
          tooltip: 'Search Learn',
          onPressed: () => showLearnPage(context, const LearningSearch()),
          icon: const AyreIcon(AyreGlyph.search),
        ),
      ],
      child: LearnList(children: items),
    );
  }
}

List<Widget> toolRows(BuildContext context) {
  final library = LearningScope.of(context);
  final c = LearnColors.of(context);
  return [
    for (final (key, label, icon) in const [
      ('trade_journal', 'Personal journal', AyreGlyph.edit),
      ('pretrade_checklist', 'Review checklist', AyreGlyph.check),
    ])
      if (library.find(key) case final tool?)
        LearnRow(
          title: label,
          leading: AyreIcon(icon, color: c.forest),
          onTap: () => showLearnPage(context, ReflectionTool(lesson: tool)),
        ),
    LearnRow(
      title: 'Practice',
      leading: AyreIcon(AyreGlyph.refresh, color: c.forest),
      onTap: () => showLearnPage(context, const PracticeScreen()),
    ),
    LearnRow(
      title: 'Educational calculators',
      leading: AyreIcon(AyreGlyph.sliders, color: c.forest),
      onTap: () =>
          showLearnPage(context, const BrowseLessons(calculators: true)),
    ),
    LearnRow(
      title: 'Saved notes',
      leading: AyreIcon(AyreGlyph.document, color: c.forest),
      onTap: () => showLearnPage(context, const SavedLibrary(notesOnly: true)),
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
          Text(lesson.course.body, style: LearnColors.of(context).reading),
          const SizedBox(height: 20),
          buildBehaviorLab(lesson.key)!,
        ],
      ),
    );
  }
}

class SavedLibrary extends StatelessWidget {
  const SavedLibrary({super.key, this.notesOnly = false});

  final bool notesOnly;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final progress = library.progress;
    final c = LearnColors.of(context);
    final saved = progress.bookmarks
        .toList()
        .reversed
        .map(library.find)
        .whereType<Lesson>();
    final terms = glossaryTerms.where(
      (term) => progress.savedTerms.contains(term.name),
    );
    final recent = progress.recent.map(library.find).whereType<Lesson>();
    return LearnPage(
      title: notesOnly ? 'Saved notes' : 'Your library',
      child: LearnList(
        children: [
          Text(
            'Lessons, notes, reviews and lab answers stay on this device for your account. They don’t sync across devices.',
            style: c.meta,
          ),
          if (!notesOnly) ...[
            const LearnHeading('Saved lessons'),
            if (saved.isEmpty)
              Text(
                'Use the bookmark at the top of a lesson to save it here.',
                style: c.reading,
              ),
            for (final lesson in saved)
              LessonRow(lesson: lesson, showSubject: true),
            const LearnHeading('Saved terms'),
            if (terms.isEmpty)
              Text('Open a definition to save a term.', style: c.reading),
            for (final term in terms)
              LearnRow(
                title: term.label,
                subtitle: term.definition,
                onTap: () => showDefinition(context, term),
              ),
          ],
          if (!notesOnly) const LearnHeading('Lesson notes'),
          if (progress.notes.isEmpty)
            Text(
              'Use the note icon in a lesson to write down an idea.',
              style: c.reading,
            ),
          for (final entry in progress.notes.entries)
            if (library.find(entry.key) case final lesson?)
              LessonRow(lesson: lesson, note: entry.value)
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(entry.value, style: c.reading),
              ),
          if (!notesOnly && recent.isNotEmpty) ...[
            const LearnHeading('Recently opened'),
            for (final lesson in recent)
              LessonRow(lesson: lesson, showSubject: true),
          ],
        ],
      ),
    );
  }
}

class LearningSearch extends StatefulWidget {
  const LearningSearch({super.key});

  @override
  State<LearningSearch> createState() => _LearningSearchState();
}

class _LearningSearchState extends State<LearningSearch> {
  String _query = '';

  String _normal(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[-_/\s]+'), ' ').trim();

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
        LearnRow(
          title: 'Browse the glossary',
          onTap: () => showLearnPage(context, const GlossaryScreen()),
        ),
      );
      results.add(
        LearnRow(
          title: 'Explore interactive labs',
          onTap: () => showLearnPage(context, const BrowseLessons(labs: true)),
        ),
      );
      results.addAll(toolRows(context));
    } else {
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

      final lessons =
          library.all
              .where(
                (lesson) =>
                    direct.contains(lesson.key) || matches(lesson.searchText),
              )
              .toList()
            ..sort((a, b) {
              final rank = priority(a).compareTo(priority(b));
              return rank == 0 ? a.title.compareTo(b.title) : rank;
            });
      final collections = library.collections.where(
        (s) => matches([s.title, ...s.aliases].join(' ')),
      );
      for (final subject in collections) {
        results.add(
          LearnRow(
            title: subject.title,
            subtitle: 'Learning path',
            onTap: () =>
                showLearnPage(context, SubjectScreen(subject: subject)),
          ),
        );
      }
      if (terms.isNotEmpty) {
        results.add(const LearnHeading('Definitions'));
        for (final term in terms.take(4)) {
          results.add(
            LearnRow(
              title: term.label,
              subtitle: term.definition,
              onTap: () => showDefinition(context, term),
            ),
          );
        }
      }
      if (lessons.isNotEmpty) {
        results.add(const LearnHeading('Lessons and tools'));
        for (final lesson in lessons) {
          results.add(LessonRow(lesson: lesson, showSubject: true));
        }
      }
      if (terms.length > 4) {
        results.add(const LearnHeading('More definitions'));
        for (final term in terms.skip(4)) {
          results.add(
            LearnRow(
              title: term.label,
              onTap: () => showDefinition(context, term),
            ),
          );
        }
      }
      if (results.isEmpty) {
        results.add(
          Text(
            'No matches. Try a shorter term or a path name.',
            style: c.reading,
          ),
        );
      }
    }

    return LearnPage(
      title: 'Search Learn',
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.gutterOf(context),
              8,
              AppSpace.gutterOf(context),
              12,
            ),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Lessons, labs and terms',
                prefixIcon: AyreIcon(AyreGlyph.search),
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
