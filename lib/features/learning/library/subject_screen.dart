part of 'learning_library.dart';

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
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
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
                        74 + math.max(12 * scaled, wordWidth);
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
                            width: 64,
                            height: 60,
                            child: LearnArt(subject: subject.id, compact: true),
                          ),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                AyreText(subject.summary, style: c.reading),
                if (lessons.isNotEmpty) ...[
                  const SizedBox(height: 12),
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
    final item = LearnRow(
      divider: !current,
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
          'Resume · ${lesson.pages[step - 1].label} · Step $step of ${lesson.pages.length}'
        else if (current)
          'Up next'
        else if (step > 0)
          'Step $step of ${lesson.pages.length}',
        '${lesson.minutes} min',
        if (saved) 'Saved',
      ].join(' · '),
      trailing: current
          ? AyreIcon(AyreGlyph.play, color: c.forest)
          : done
          ? AyreIcon(AyreGlyph.check, color: c.forest)
          : null,
      onTap: () => openLesson(context, lesson, resume: !done),
    );
    if (!current) return item;
    return Semantics(
      selected: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: c.sage, borderRadius: AppShape.field),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: item,
        ),
      ),
    );
  }
}
