part of 'lesson_screen.dart';

// Keep the page delegate and the continuous column stable while changing
// steps. Only the two pages gaining or losing activity need an update.
class _ActiveStep extends InheritedModel<int> {
  const _ActiveStep({required this.index, required super.child});

  final int index;

  static bool includes(BuildContext context, int index) =>
      InheritedModel.inheritFrom<_ActiveStep>(context, aspect: index)!.index ==
      index;

  @override
  bool updateShouldNotify(_ActiveStep oldWidget) => oldWidget.index != index;

  @override
  bool updateShouldNotifyDependent(_ActiveStep oldWidget, Set<int> aspects) =>
      aspects.contains(index) || aspects.contains(oldWidget.index);
}

class _StoryPage extends StatefulWidget {
  const _StoryPage({
    super.key,
    required this.page,
    required this.index,
    required this.continuous,
    required this.seen,
    required this.lesson,
    required this.initialFraction,
    required this.onScroll,
    required this.onSaveNote,
    required this.terms,
  });

  final LessonPage page;
  final bool continuous;
  final int index;
  final Map<LessonBlock, Set<String>> seen;
  final Lesson lesson;
  final double initialFraction;
  final ValueChanged<double> onScroll;
  final ValueChanged<String> onSaveNote;
  final List<GlossaryTerm> terms;

  @override
  State<_StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<_StoryPage>
    with AutomaticKeepAliveClientMixin {
  final _scroll = ScrollController(keepScrollOffset: false);
  // LabFields handles changes to activity. Preserve each block's widget
  // identity during a page turn, including its glossary and lab subtree.
  late final _blocks = [
    for (final block in widget.page.blocks)
      _BlockView(
        block: block,
        lesson: widget.lesson,
        seen: widget.seen[block] ?? const {},
      ),
  ];
  int _reset = 0;

  void scrollToStart() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (!widget.continuous && widget.initialFraction > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) {
          _scroll.jumpTo(
            _scroll.position.maxScrollExtent * widget.initialFraction,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final active = _ActiveStep.includes(context, widget.index);
    final c = LearnColors.of(context);
    final lesson = widget.lesson;
    final page = widget.page;
    final gutter = AppSpace.gutterOf(context);
    final guide = lesson.revised ? null : lesson.guide;
    final showReset =
        !lesson.isTool &&
        !lesson.opensWithLab &&
        page.blocks.any(
          (block) =>
              block.kind == BlockKind.lab ||
              block.kind == BlockKind.illustration && guide != null,
        );
    final refs = {
      for (final block in page.blocks) ?block.reference?.url: ?block.reference,
    };
    final opening = page == lesson.pages.first;
    final last = page == lesson.pages.last;
    final historyNotice = opening || last
        ? LearningScope.readerOf(context).historyNotice
        : null;
    final library = opening ? LearningScope.catalogueOf(context) : null;
    final previous = library?.prerequisite(lesson);
    final check = page == lesson.recallPage;
    final showTitle = !opening && !(guide != null && last && check);
    // A publisher can mix instruction and a summary on the last page.
    // Place recall after the teaching and before any closing takeaways.
    var checkAt = page.blocks.length;
    while (checkAt > 0) {
      final kind = page.blocks[checkAt - 1].kind;
      if (kind != BlockKind.takeaway && kind != BlockKind.reference) break;
      checkAt--;
    }
    Widget quickCheck() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (checkAt > 0 || opening || showTitle) const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(switch (lesson.usesGuideQuestions ? guide?.key : null) {
            'recommendation_card' => 'Check the reasoning',
            'weekly_report_card' => 'Compare the dates',
            'levels' => 'Calculate the ratio',
            _ => 'Quick check · Optional',
          }, style: c.sectionTitle),
        ),
        const SizedBox(height: 10),
        LessonQuickCheck(lesson: lesson),
      ],
    );
    final scene = guide != null && opening && page.id == 'play';
    final reset = TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: c.forest,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      icon: AyreIcon(AyreGlyph.refresh, color: c.forest, size: 17),
      label: const Text('Reset'),
      onPressed: () {
        LabMemory.reset(context, page.id);
        setState(() => _reset++);
      },
    );
    final historical =
        lesson.key == 'sebi_derivatives' || lesson.key == 'sebi_behaviour';
    final content = Padding(
      padding: EdgeInsets.fromLTRB(
        gutter,
        widget.continuous && !opening ? 0 : 12,
        gutter,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.continuous && !opening) ...[
            Divider(height: 1, color: c.line),
            const SizedBox(height: 16),
          ],
          if (opening) ...[
            _LessonCover(
              lesson: lesson,
              art:
                  page.heroKey ??
                  page.blocks.firstOrNull?.art ??
                  lesson.heroKey,
            ),
            if (historyNotice case final message?) ...[
              const SizedBox(height: 12),
              Text(message, style: c.meta),
            ],
            if (showReset && !scene)
              Align(alignment: AlignmentDirectional.centerEnd, child: reset),
          ] else ...[
            if (!widget.continuous) ...[
              AyreText(
                lesson.opensWithLab && check
                    ? 'Lesson ${guide!.number} · Optional check'
                    : lesson.title,
                style: c.meta,
              ),
              const SizedBox(height: 8),
            ],
            if (showTitle)
              OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: AppSpace.s8,
                children: [
                  Semantics(
                    header: true,
                    child: AyreText(
                      page.label,
                      style: c.sectionTitle.copyWith(
                        fontSize: 21,
                        height: 1.25,
                      ),
                    ),
                  ),
                  if (showReset) reset,
                ],
              ),
          ],
          if (!opening && page.heroKey != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: MediaQuery.sizeOf(context).height < 640 ? 80 : 144,
              child: LearnArt(
                subject: lesson.subject.id,
                concept: page.heroKey,
              ),
            ),
          ],
          for (final (index, block) in page.blocks.indexed) ...[
            if (check && index == checkAt) quickCheck(),
            if (block.kind != BlockKind.reference) ...[
              SizedBox(
                height: switch (block.kind) {
                  BlockKind.formula => 4,
                  BlockKind.hook || BlockKind.idea || BlockKind.pitfall => 12,
                  BlockKind.illustration || BlockKind.lab when !opening => 8,
                  _
                      when index > 0 &&
                          page.blocks[index - 1].kind == BlockKind.heading =>
                    6,
                  _ => 16,
                },
              ),
              LabFields(
                key: ValueKey((index, _reset)),
                prefix: page.fieldPrefix(index),
                active: active,
                child: _blocks[index],
              ),
            ],
          ],
          if (check && checkAt == page.blocks.length) quickCheck(),
          if (widget.terms.isNotEmpty &&
              !page.blocks.any((block) => block.kind == BlockKind.lab))
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: AyreIcon(AyreGlyph.learn, size: 18, color: c.forest),
                label: Text(
                  'Key terms · ${widget.terms.length}',
                  style: c.linkLabel,
                ),
                onPressed: () => showAyreSheet<void>(
                  context: context,
                  builder: (_) => AyreSheet(
                    title: 'Key terms',
                    child: _DefinitionRows(terms: widget.terms, lesson: lesson),
                  ),
                ),
              ),
            ),
          if (historical && guide != null && !last)
            for (final source in lesson.course.references)
              _ReferenceLink(reference: source),
          if (previous != null && !library!.explored(previous)) ...[
            const SizedBox(height: 16),
            LearnRow(
              title: 'Recommended first',
              subtitle: previous.title,
              leading: AyreIcon(AyreGlyph.learn, color: c.forest),
              onTap: () => openLesson(context, previous, resume: true),
            ),
          ],
          if (last) ...[
            const SizedBox(height: 12),
            LearnDisclosure(
              title: 'Notes and journal',
              child: Column(
                children: [
                  LearnRow(
                    title: lesson.usesGuide
                        ? 'Save recap to notes'
                        : 'Save summary to notes',
                    leading: AyreIcon(AyreGlyph.copy, color: c.forest),
                    onTap: () => widget.onSaveNote(lesson.summary),
                  ),
                  LearnRow(
                    title: 'Write a journal entry',
                    leading: AyreIcon(AyreGlyph.edit, color: c.forest),
                    onTap: () => saveLessonTakeaway(
                      context,
                      lesson.title,
                      lesson.summary,
                    ),
                  ),
                ],
              ),
            ),
            if (!opening && historyNotice != null)
              Semantics(
                liveRegion: true,
                child: Text(historyNotice, style: c.meta),
              ),
          ],
          if (refs.isNotEmpty)
            LearnDisclosure(
              title: 'Sources',
              child: Column(
                children: [
                  for (final ref in refs.values) _ReferenceLink(reference: ref),
                ],
              ),
            ),
          if (last) ...[
            const SizedBox(height: 16),
            Text(
              historical
                  ? 'These figures describe the study period only.'
                  : 'Examples are for learning. Actual results may differ.',
              style: c.meta,
            ),
            _Related(lesson: lesson),
          ],
        ],
      ),
    );
    if (widget.continuous) return RepaintBoundary(child: content);
    final scroller = NotificationListener<ScrollEndNotification>(
      onNotification: (event) {
        if (event.depth == 0 &&
            event.metrics.axis == Axis.vertical &&
            event.metrics.maxScrollExtent > 0) {
          widget.onScroll(
            (event.metrics.pixels / event.metrics.maxScrollExtent)
                .clamp(0.0, 1.0)
                .toDouble(),
          );
        }
        return false;
      },
      child: SingleChildScrollView(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: content,
      ),
    );
    return TickerMode(
      enabled: active,
      child: ExcludeFocus(excluding: !active, child: scroller),
    );
  }
}

class _LessonCover extends StatelessWidget {
  const _LessonCover({required this.lesson, required this.art});

  final Lesson lesson;
  final String art;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (lesson.usesGuide || art == lesson.key) {
          // Keep the title on a full line. Art shares the metadata row and
          // never takes the place of the worked illustration.
          final scale = MediaQuery.textScalerOf(context).scale(16);
          final showArt =
              constraints.maxWidth >= scale * 17 &&
              MediaQuery.sizeOf(context).height >= 520;
          final width = constraints.maxWidth;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: _Title(lesson: lesson, metadataOnly: true)),
                  if (showArt) ...[
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 84,
                      height: 48,
                      child: LearnArt(
                        subject: lesson.subject.id,
                        concept: art,
                        compact: true,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Semantics(
                header: true,
                child: AyreText(
                  lesson.title,
                  style: c.pageTitle.copyWith(
                    fontSize: width < 320 || scale > 20 ? 23 : 26,
                    letterSpacing: -.45,
                    height: 1.22,
                  ),
                ),
              ),
            ],
          );
        }
        final wide =
            constraints.maxWidth >= 490 &&
            MediaQuery.textScalerOf(context).scale(16) < 22;
        final short =
            MediaQuery.sizeOf(context).height < 640 ||
            MediaQuery.textScalerOf(context).scale(16) > 20;
        final picture = Container(
          height: short ? 76 : (wide ? 136 : 108),
          width: wide ? 164 : double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: c.sunken,
            borderRadius: AppShape.field,
          ),
          child: LearnArt(subject: lesson.subject.id, concept: art),
        );
        final title = _Title(lesson: lesson);
        if (wide) {
          return Row(
            children: [
              Expanded(child: title),
              const SizedBox(width: 18),
              picture,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [title, const SizedBox(height: 16), picture],
        );
      },
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.lesson, this.metadataOnly = false});

  final bool metadataOnly;

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final number = lesson.guide?.number;
    final course = lesson.course;
    final reviewed = DateTime.tryParse(course.reviewedOn ?? '');
    final historical =
        lesson.key == 'sebi_derivatives' || lesson.key == 'sebi_behaviour';
    final india =
        lesson.subject.id == 'safety' ||
        const {
          'trading_day',
          'order_types',
          'demat',
          'exchange',
          'shares',
          'liquidity',
          'long_short',
          'tax_basics',
          'disclosures',
          'index_investing',
        }.contains(lesson.key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!metadataOnly) ...[
          Semantics(
            header: true,
            child: AyreText(lesson.title, style: c.pageTitle),
          ),
          const SizedBox(height: 8),
        ],
        Wrap(
          alignment: WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            if (number != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: c.sage,
                  borderRadius: AppShape.field,
                ),
                child: AyreText(
                  'Lesson $number',
                  style: c.meta.copyWith(color: c.forest),
                ),
              ),
            AyreText(
              [
                '${lesson.minutes} min',
                if (india || historical) 'India',
                if (!metadataOnly) lesson.subject.level,
              ].join(' · '),
              style: c.meta,
            ),
          ],
        ),
        if (reviewed != null || historical) ...[
          const SizedBox(height: 5),
          AyreText(
            [
              if (historical) 'Historical research',
              if (historical && lesson.usesGuide) 'SEBI · 20 Aug 2026',
              if (reviewed != null)
                'Last checked ${formatDisplayDate(reviewed)}',
            ].join(' · '),
            style: c.meta,
          ),
        ],
      ],
    );
  }
}
