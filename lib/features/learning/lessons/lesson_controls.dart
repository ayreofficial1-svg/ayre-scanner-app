part of 'lesson_screen.dart';

class _StepControls extends StatelessWidget {
  const _StepControls({
    required this.last,
    required this.label,
    required this.onPrevious,
    required this.stepLabel,
    required this.onNext,
  });

  final bool last;
  final String label;
  final VoidCallback? onPrevious;
  final String stepLabel;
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
            flex: compact ? 1 : 4,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: onPrevious == null
                  ? (compact ? const SizedBox.shrink() : Text(stepLabel, style: c.meta))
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
    required this.title,
    required this.backLabel,
    required this.pages,
    required this.index,
    required this.onContents,
    required this.onExplain,
    required this.onNote,
    required this.hasNote,
    required this.bookmark,
  });

  final String title;
  final String backLabel;
  final List<LessonPage> pages;
  final int index;
  final VoidCallback onContents;
  final VoidCallback? onExplain;
  final VoidCallback? onNote;
  final bool hasNote;
  final Widget bookmark;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final step = 'Step ${index + 1} of ${pages.length}';
    final gutter = AppSpace.gutterOf(context);
    final compact = MediaQuery.textScalerOf(context).scale(14) > 17 ||
        MediaQuery.sizeOf(context).width < 370;
    final controls = Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (onExplain != null)
          if (compact)
            IconButton(
              tooltip: 'Explain',
              onPressed: onExplain,
              icon: AyreIcon(AyreGlyph.insights, color: c.forest),
            )
          else
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: c.link,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: onExplain,
              child: const Text('Explain'),
            ),
        IconButton(
          tooltip: hasNote ? 'Edit note' : 'Add a note',
          onPressed: onNote,
          icon: AyreIcon(AyreGlyph.edit, color: c.forest),
        ),
        bookmark,
      ],
    );
    final contents = Semantics(
      container: true,
      button: true,
      label: '$title · Contents · $step · ${pages[index].label}',
      hint: 'Open contents and reading options',
      onTap: onContents,
      liveRegion: true,
      excludeSemantics: true,
      child: InkWell(
        onTap: onContents,
        borderRadius: AppShape.field,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AyreText(title, style: c.label),
              Row(
                children: [
                  Flexible(
                    child: AyreText(
                      pages.length == 1 ? 'Contents' : 'Contents · ${index + 1}/${pages.length}',
                      style: c.meta.copyWith(color: c.link),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AyreIcon(AyreGlyph.down, size: 14, color: c.forest),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter - 8, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, bounds) {
                final stack = bounds.maxWidth < 300 ||
                    MediaQuery.textScalerOf(context).scale(16) > 21;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: backLabel,
                          onPressed: () => Navigator.maybePop(context),
                          icon: AyreIcon(AyreGlyph.back, color: c.forest),
                        ),
                        Expanded(child: contents),
                        if (!stack) controls,
                      ],
                    ),
                    if (stack) controls,
                  ],
                );
              },
            ),
            const SizedBox(height: 4),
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
      ),
    );
  }
}
