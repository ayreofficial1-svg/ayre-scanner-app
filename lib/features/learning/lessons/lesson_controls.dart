part of 'lesson_screen.dart';

class _StepControls extends StatelessWidget {
  const _StepControls({
    required this.last,
    required this.label,
    required this.onPrevious,
    required this.onNote,
    required this.hasNote,
    required this.onNext,
  });

  final bool last;
  final String label;
  final VoidCallback? onPrevious;
  final VoidCallback? onNote;
  final bool hasNote;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final gutter = AppSpace.gutterOf(context);
    final compact =
        MediaQuery.sizeOf(context).height < 480 ||
        MediaQuery.textScalerOf(context).scale(15) > 18 ||
        MediaQuery.sizeOf(context).width < 360;
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 6),
      child: Row(
        children: [
          Expanded(
            flex: compact && onNote == null ? 1 : 4,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: onNote != null
                  ? TextButton(
                      onPressed: onNote,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: c.link,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      child: Text(hasNote ? 'Edit note' : 'Add a note'),
                    )
                  : onPrevious == null
                  ? const SizedBox.shrink()
                  : compact
                  ? IconButton(
                      tooltip: 'Previous step',
                      onPressed: onPrevious,
                      icon: AyreIcon(AyreGlyph.back, color: c.forest),
                    )
                  : TextButton(
                      onPressed: onPrevious,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 38),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        visualDensity: VisualDensity.standard,
                        foregroundColor: c.forest,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        textStyle: c.label.copyWith(fontSize: 15),
                      ),
                      child: const Text(
                        'Previous',
                        textAlign: TextAlign.center,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: compact
                ? 4
                : last
                ? 6
                : 5,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: LearnNextButton(label: label, onPressed: onNext),
            ),
          ),
        ],
      ),
    );
  }
}

enum _AfterLesson { next, practice, path }

class _LessonComplete extends StatelessWidget {
  const _LessonComplete({
    required this.lesson,
    required this.firstCompletion,
    required this.next,
    required this.resumeStep,
    required this.notice,
  });

  final Lesson lesson;
  final bool firstCompletion;
  final Lesson? next;
  final int resumeStep;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return AyreSheet(
      title: 'Lesson complete',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AyreFeedbackIcon(
                animate:
                    firstCompletion &&
                    TickerMode.valuesOf(context).enabled &&
                    ModalRoute.of(context)?.animation?.status ==
                        AnimationStatus.forward,
                child: AyreIcon(AyreGlyph.check, color: c.forest),
              ),
              const SizedBox(width: 12),
              Expanded(child: AyreText(lesson.title, style: c.reading)),
            ],
          ),
          if (notice case final message?) ...[
            const SizedBox(height: 8),
            Text(message, style: c.meta),
          ],
          const SizedBox(height: 12),
          if (next case final upcoming?)
            LearnRow(
              title: resumeStep > 0
                  ? 'Resume at step $resumeStep of ${upcoming.pages.length}'
                  : 'Next lesson',
              subtitle: upcoming.title,
              leading: AyreIcon(AyreGlyph.course, color: c.forest),
              onTap: () => Navigator.pop(context, _AfterLesson.next),
            ),
          if (lesson.questions.isNotEmpty)
            LearnRow(
              title: 'Practise this lesson',
              subtitle: lesson.questions.length == 1
                  ? '1 flashcard'
                  : '${lesson.questions.length} flashcards',
              leading: AyreIcon(AyreGlyph.refresh, color: c.forest),
              onTap: () => Navigator.pop(context, _AfterLesson.practice),
            ),
          LearnRow(
            title: 'View path',
            subtitle: lesson.subject.title,
            leading: AyreIcon(AyreGlyph.learn, color: c.forest),
            onTap: () => Navigator.pop(context, _AfterLesson.path),
          ),
        ],
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({
    required this.pages,
    required this.index,
    required this.onContents,
    required this.onExplain,
  });

  final List<LessonPage> pages;
  final int index;
  final VoidCallback onContents;
  final VoidCallback? onExplain;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final step = 'Step ${index + 1} of ${pages.length}';
    final gutter = AppSpace.gutterOf(context);
    final short =
        MediaQuery.textScalerOf(context).scale(14) > 18 ||
        MediaQuery.sizeOf(context).width < 360;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  button: true,
                  label: 'Contents · $step · ${pages[index].label}',
                  hint: 'Open contents and reading options',
                  onTap: onContents,
                  liveRegion: true,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: onContents,
                    borderRadius: AppShape.field,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          Flexible(
                            child: AyreText(
                              pages.length == 1
                                  ? 'Contents'
                                  : short
                                  ? 'Contents · ${index + 1}/${pages.length}'
                                  : '$step · Contents',
                              style: c.meta.copyWith(
                                color: c.forest,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          AyreIcon(AyreGlyph.down, color: c.forest, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (onExplain != null) ...[
                const SizedBox(width: AppSpace.s8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth:
                        (MediaQuery.sizeOf(context).width - gutter * 2) * .43,
                  ),
                  child: TextButton.icon(
                    onPressed: onExplain,
                    style: TextButton.styleFrom(
                      foregroundColor: c.forest,
                      backgroundColor: c.sage,
                      textStyle: c.meta.copyWith(fontSize: 13),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: const Size(48, 38),
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    icon: short
                        ? null
                        : AyreIcon(
                            AyreGlyph.insights,
                            color: c.forest,
                            size: 16,
                          ),
                    label: const Text('Explain'),
                  ),
                ),
              ],
            ],
          ),
          if (pages.length > 1)
            SizedBox(
              height: 6,
              child: Row(
                children: [
                  for (var i = 0; i < pages.length; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : AppMotion.buttonPress,
                        curve: AppMotion.easeInOut,
                        height: i == index ? 6 : 3,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color: i == index
                              ? c.progress
                              : i < index
                              ? Color.lerp(c.raised, c.progress, .55)
                              : c.raised,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
