part of 'lesson_screen.dart';

class _LessonContents extends StatelessWidget {
  const _LessonContents({
    required this.lesson,
    required this.selected,
    required this.continuous,
    required this.onStep,
    required this.hasNote,
    required this.onNote,
    required this.onExplain,
    required this.onChangeMode,
    required this.onPractice,
    required this.onPath,
  });

  final Lesson lesson;
  final int selected;
  final bool continuous;
  final ValueChanged<int> onStep;
  final bool hasNote;
  final VoidCallback onNote;
  final VoidCallback? onExplain;
  final VoidCallback onChangeMode;
  final VoidCallback onPractice;
  final VoidCallback onPath;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return AyreSheet(
      title: 'Lesson contents',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AyreText(lesson.title, style: c.sectionTitle),
          const SizedBox(height: 14),
          for (final (i, page) in lesson.pages.indexed)
            Semantics(
              selected: selected == i,
              button: true,
              child: Material(
                color: selected == i ? c.sage : Colors.transparent,
                borderRadius: AppShape.field,
                child: InkWell(
                  borderRadius: AppShape.field,
                  onTap: () => onStep(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 10,
                    ),
                    child: Row(
                      children: [
                        Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          decoration: BoxDecoration(
                            color: selected == i ? c.accent : c.raised,
                            borderRadius: AppShape.field,
                          ),
                          child: AyreText(
                            '${i + 1}',
                            style: c.label.copyWith(
                              color: selected == i ? c.onAccent : c.muted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: AyreText(page.label, style: c.label)),
                        if (i == selected)
                          AyreIcon(AyreGlyph.node, color: c.forest, size: 18)
                        else
                          AyreIcon(AyreGlyph.forward, color: c.muted, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (onExplain case final explain?)
            LearnRow(
              title: 'Explain this step',
              leading: AyreIcon(AyreGlyph.insights, color: c.forest),
              onTap: explain,
            ),
          if (lesson.pages.length > 1)
            LearnRow(
              title: continuous ? 'Read step by step' : 'Read on one page',
              subtitle: continuous
                  ? 'Swipe or use the buttons below each step'
                  : 'Scroll through all steps',
              leading: AyreIcon(
                continuous ? AyreGlyph.course : AyreGlyph.document,
                color: c.forest,
              ),
              onTap: onChangeMode,
            ),
          LearnRow(
            title: hasNote ? 'Edit your note' : 'Add a note',
            leading: AyreIcon(AyreGlyph.edit, color: c.forest),
            onTap: onNote,
          ),
          if (lesson.questions.isNotEmpty)
            LearnRow(
              title: 'Practise this lesson',
              leading: AyreIcon(AyreGlyph.refresh, color: c.forest),
              onTap: onPractice,
            ),
          LearnRow(
            title: 'View path',
            subtitle: lesson.subject.title,
            leading: AyreIcon(AyreGlyph.learn, color: c.forest),
            onTap: onPath,
          ),
        ],
      ),
    );
  }
}

class _ExplanationSheet extends StatelessWidget {
  const _ExplanationSheet({
    required this.page,
    required this.lesson,
    required this.terms,
  });

  final List<GlossaryTerm> terms;

  final LessonPage page;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final (summaryTitle, detailTitle) = switch (page.id) {
      'opening' when lesson.usesGuide => ('In brief', 'More detail'),
      'play' when lesson.usesGuide => ('Key idea', 'Worked example'),
      'takeaway' when lesson.usesGuide => ('In brief', 'More detail'),
      _ => ('In plain words', 'More detail'),
    };
    return AyreSheet(
      title: lesson.opensWithLab ? page.label : 'Explain · ${page.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (page.simple case final simple?)
            Container(
              decoration: BoxDecoration(
                color: c.sage,
                borderRadius: AppShape.field,
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(summaryTitle, style: c.label.copyWith(color: c.forest)),
                  AyreText(plainLessonText(simple), style: c.reading),
                ],
              ),
            ),
          if (page.deeper case final deeper?)
            if (lesson.opensWithLab) ...[
              const SizedBox(height: 16),
              Text(detailTitle, style: c.label),
              const SizedBox(height: 6),
              AyreText(plainLessonText(deeper), style: c.reading),
              const SizedBox(height: 8),
            ] else if (page.simple == null)
              AyreText(plainLessonText(deeper), style: c.reading)
            else if (deeper != page.simple)
              LearnDisclosure(
                title: detailTitle,
                child: AyreText(plainLessonText(deeper), style: c.reading),
              ),
          if (terms.isNotEmpty) ...[
            const LearnHeading('Key terms'),
            _DefinitionRows(terms: terms, lesson: lesson),
          ],
        ],
      ),
    );
  }
}

class _DefinitionRows extends StatelessWidget {
  const _DefinitionRows({required this.terms, required this.lesson});

  final List<GlossaryTerm> terms;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final term in terms)
        LearnRow(
          title: term.label,
          subtitle: term.definition,
          divider: term != terms.last,
          onTap: () => showDefinition(context, term, fromExplanation: lesson),
        ),
    ],
  );
}
