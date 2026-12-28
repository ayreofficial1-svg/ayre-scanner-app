part of 'lesson_screen.dart';

class _BlockView extends StatelessWidget {
  const _BlockView({
    required this.block,
    required this.lesson,
    required this.seen,
  });

  final Set<String> seen;
  final LessonBlock block;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final body = block.body;
    Widget linked([TextStyle? style]) => LessonText(
      text: annotateLesson(lesson.key, body),
      style: style,
      seen: seen,
    );
    final guide = lesson.revised ? null : lesson.guide;
    switch (block.kind) {
      case BlockKind.idea:
      case BlockKind.play:
      case BlockKind.paragraph:
        return linked();
      case BlockKind.example:
        if (guide != null) {
          return WorkedExample(
            study: guide.study,
            topic: lesson.key,
            seen: seen,
          );
        }
        return LearnCanvas(child: linked());
      case BlockKind.callout:
        return LearnCanvas(child: linked());
      case BlockKind.pitfall:
        if (lesson.opensWithLab) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AyreIcon(AyreGlyph.about, color: c.muted, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: linked(
                  c.reading.copyWith(
                    fontSize: 14,
                    height: 1.42,
                    color: c.muted,
                  ),
                ),
              ),
            ],
          );
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            color: context.tokens.highlightSoft,
            borderRadius: AppShape.field,
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: AyreIcon(AyreGlyph.flag, color: c.gold, size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Watch for this', style: c.label),
                      ),
                      const SizedBox(height: 4),
                      linked(c.reading.copyWith(fontSize: 15, height: 1.46)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      case BlockKind.hook:
        return linked(c.reading.copyWith(fontWeight: FontWeight.w700));
      case BlockKind.heading:
        if (body.isEmpty) return const SizedBox.shrink();
        return Semantics(header: true, child: linked(c.sectionTitle));
      case BlockKind.illustration:
        if (body.isNotEmpty || block.art != null || guide == null) {
          return LearnCanvas(
            caption: body.isEmpty ? null : body,
            child: SizedBox(
              height: 130,
              child: LearnArt(
                subject: lesson.subject.id,
                concept: block.art ?? lesson.heroKey,
              ),
            ),
          );
        }
        return LessonStage(
          question: guide.scene == null ? guide.prediction : null,
          historical:
              lesson.key == 'sebi_derivatives' ||
              lesson.key == 'sebi_behaviour',
          walkthrough:
              guide.scene != null ||
                  const {
                    'rationale',
                    'exit_updates',
                    'scams',
                    'verify_registration',
                    'account_safety',
                    'sebi_derivatives',
                    'sebi_behaviour',
                  }.contains(lesson.key)
              ? null
              : guide.activity,
          child:
              readingIllustration(lesson.key) ??
              InteractiveExample(guide: guide),
        );
      case BlockKind.lab:
        final key = block.widgetKey!;
        final lab =
            buildLevelsLab(key) ??
            buildMathLab(key) ??
            buildMechanicsLab(key) ??
            buildDerivativesLab(key) ??
            buildBehaviorLab(key);
        if (lab == null) return const SizedBox.shrink();
        if (lesson.opensWithLab) {
          return LabColumn(
            children: [
              linked(c.reading.copyWith(height: 1.4)),
              lab,
            ],
          );
        }
        if (lesson.isTool && guide != null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AyreText(guide.prediction, style: c.label),
              lab,
            ],
          );
        }
        return LessonStage(
          question: key == 'levels' ? null : guide?.prediction,
          // These activities give feedback directly at the point of choice.
          walkthrough: switch (key) {
            'recommendation_card' ||
            'weekly_report_card' ||
            'myth_fact' ||
            'behavior_scenarios' ||
            'match_roles' => null,
            _ => guide?.activity,
          },
          child: lab,
        );
      case BlockKind.formula:
        return LearnDisclosure(
          title: 'Show the maths',
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.sage,
              borderRadius: AppShape.field,
            ),
            child: AyreText(
              body,
              style: c.reading.copyWith(
                color: c.forest,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        );
      case BlockKind.timeline:
      case BlockKind.comparison:
        final encountered = {...seen};
        final parts = <Widget>[];
        for (final line in body.split('\n')) {
          if (line.trim().isEmpty) continue;
          final text = annotateLesson(lesson.key, line);
          parts.add(LessonText(text: text, seen: Set.of(encountered)));
          encountered.addAll(glossaryMatches(text));
        }
        return LearnCanvas(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              for (final (i, part) in parts.indexed)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (block.kind == BlockKind.timeline)
                      AyreText('${i + 1}.  ', style: c.label)
                    else
                      AyreIcon(AyreGlyph.swap, color: c.forest),
                    const SizedBox(width: 8),
                    Expanded(child: part),
                  ],
                ),
            ],
          ),
        );
      case BlockKind.takeaway:
        return Container(
          decoration: BoxDecoration(
            color: c.sage,
            borderRadius: AppShape.field,
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              if (guide != null)
                Semantics(
                  header: true,
                  child: Text('Remember', style: c.kicker),
                ),
              linked(c.reading.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        );
      case BlockKind.reference:
        final ref = block.reference!;
        return _ReferenceLink(reference: ref);
      case BlockKind.definition:
        final term = glossaryTerms
            .where(
              (term) => term.names.any(
                (name) => name.toLowerCase() == body.toLowerCase(),
              ),
            )
            .firstOrNull;
        if (term == null) return LessonText(text: body);
        return LearnRow(
          title: term.label,
          subtitle: term.definition,
          onTap: () => showDefinition(context, term),
        );
    }
  }
}
