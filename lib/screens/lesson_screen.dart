import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:url_launcher/url_launcher.dart';

import '../learning/behavior_labs.dart';
import '../learning/derivatives_labs.dart';
import '../learning/idea_steps.dart';
import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_catalog.dart';
import '../learning/learning_glossary.dart';
import '../learning/learning_repository.dart';
import '../learning/lesson_models.dart';
import '../learning/lesson_progress.dart';
import '../learning/levels_labs.dart';
import '../learning/math_labs.dart';
import '../learning/mechanics_labs.dart';
import '../learning/reading_illustrations.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_charts.dart' show ProgressRing;
import '../widgets/ayre_sheet.dart';
import 'grievance_screen.dart';
import 'learning_library.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key, required this.lesson, this.resume = false, this.lab = false,
  });

  final Lesson lesson;
  final bool resume;
  final bool lab;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> with WidgetsBindingObserver {
  late final _pages = _story(widget.lesson);
  final _time = Stopwatch();
  late LearningRepository _library;
  PageController? _controller;
  int _index = 0;
  final _fractions = <int, double>{};
  int _reportedSeconds = 0;
  bool _saving = false;
  bool _finished = false;
  bool _visible = false;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _library = LearningScope.of(context);
    _library.ensureLoaded();
    _visible = TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (_controller == null && _library.hydrated) {
      final saved = widget.resume ? _library.progress.places[widget.lesson.id] : null;
      final index = _pages.indexWhere((page) => widget.lab
          ? page.blocks.any((block) => block.kind == BlockKind.lab)
          : page.id == saved?.block);
      _index = index < 0 ? 0 : index;
      if (!widget.lab && index >= 0 && saved != null) {
        _fractions[index] = saved.fraction;
      }
      _controller = PageController(initialPage: _index, keepPage: false);
      _finished = _library.explored(widget.lesson);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _remember();
      });
    }
    _updateClock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _updateClock();
  }

  void _updateClock() {
    if (_foreground && _visible && _controller != null) {
      _time.start();
    } else {
      _time.stop();
      _saveTime();
    }
  }

  void _saveTime() {
    final elapsed = _time.elapsed.inSeconds;
    final delta = elapsed - _reportedSeconds;
    if (delta <= 0) return;
    _reportedSeconds = elapsed;
    unawaited(_library.addReadingTime(delta));
  }

  void _remember() {
    final fraction = _fractions[_index] ?? 0.0;
    final last = _index == _pages.length - 1;
    if (last && !_finished) {
      _finished = true;
      if (!MediaQuery.disableAnimationsOf(context)) {
        unawaited(HapticFeedback.mediumImpact());
      }
    }
    unawaited(_library.record(
      widget.lesson.id, place: ReadingPlace(_pages[_index].id, fraction), end: last,
    ));
  }

  void _go(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller!.jumpToPage(index);
    } else {
      _controller!.animateToPage(
        index, duration: const Duration(milliseconds: 240), curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _time.stop();
    _saveTime();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _bookmark() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _library.toggleBookmark(widget.lesson.id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update your library. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _note([String? excerpt]) {
    showAyreSheet<void>(
      context: context,
      builder: (_) => _NoteEditor(
        library: _library, lesson: widget.lesson, excerpt: excerpt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final saved = _library.progress.bookmarks.contains(lesson.id);
    final hasNote = _library.progress.notes.containsKey(lesson.id);
    final path = _library.inSubject(lesson.subject);
    final position = path.indexWhere((item) => item.id == lesson.id);
    final next = _library.neighbour(lesson, 1);
    final previous = _library.neighbour(lesson, -1);
    final current = _pages[_index];
    final last = _index == _pages.length - 1;
    final c = LearnColors.of(context);
    final media = MediaQuery.of(context);

    void switchLesson(Lesson target) {
      final resume = !_library.explored(target);
      Navigator.of(context).pushReplacement<void, void>(
        terminalRoute<void>(
          builder: (_) => LessonScreen(lesson: target, resume: resume),
        ),
      );
    }

    return LearnPage(
      title: position < 0 ? lesson.subject.title
          : '${lesson.subject.title} · ${position + 1} of ${path.length}',
      actions: [
        IconButton(
          tooltip: hasNote ? 'Edit your note' : 'Add a note',
          onPressed: _controller == null ? null : () => _note(),
          icon: Icon(hasNote ? Icons.sticky_note_2 : Icons.note_add_outlined),
        ),
        IconButton(
          tooltip: saved ? 'Remove bookmark' : 'Save lesson',
          onPressed: _saving || _controller == null ? null : _bookmark,
          icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
        ),
      ],
      child: _controller == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpace.gutterOf(context)),
                  child: Semantics(
                    label: '${current.label}, page ${_index + 1} of ${_pages.length}',
                    liveRegion: true,
                    child: Row(
                      children: [
                        for (var i = 0; i < _pages.length; i++)
                          Expanded(
                            child: AnimatedContainer(
                              duration: media.disableAnimations
                                  ? Duration.zero : const Duration(milliseconds: 150),
                              height: 4,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: i <= _index ? c.forest : c.line,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (value) {
                      setState(() => _index = value);
                      _saveTime();
                      _remember();
                    },
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return TickerMode(
                        enabled: index == _index,
                        child: _StoryPage(
                          key: ValueKey(page.id),
                          page: page,
                          lesson: lesson,
                          initialFraction: _fractions[index] ?? 0,
                          onScroll: (fraction) {
                            _fractions[index] = fraction;
                            if (index == _index && _visible) _remember();
                          },
                          onSaveNote: _note,
                        ),
                      );
                    },
                  ),
                ),
                if (media.viewInsets.bottom == 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 16, 10),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: _index > 0 ? 'Previous page' : 'Previous lesson',
                          onPressed: _index > 0 ? () => _go(_index - 1)
                              : previous == null ? null : () => switchLesson(previous),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(48, 50),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              foregroundColor: c.paper, backgroundColor: c.forest,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              if (!last) {
                                _go(_index + 1);
                              } else if (next != null) {
                                switchLesson(next);
                              } else {
                                Navigator.of(context).pushReplacement<void, void>(
                                  terminalRoute<void>(
                                    builder: (_) => SubjectScreen(subject: lesson.subject),
                                  ),
                                );
                              }
                            },
                            child: Text(
                              last
                                  ? next == null ? 'View path' : 'Next lesson  →'
                                  : '${_pages[_index + 1].label}  →',
                              semanticsLabel: last && next != null
                                  ? 'Next lesson, ${next.title}' : null,
                              textAlign: TextAlign.center,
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

class _Beat {
  const _Beat(this.id, this.label, this.blocks);

  final String id;
  final String label;
  final List<LessonBlock> blocks;
}

/// The same player accepts an authored story or a legacy article. Published
/// examples only use supported labs and never inherit unrelated local copy.
List<_Beat> _story(Lesson lesson) {
  final course = lesson.course;
  final guide = lesson.revised ? null : lesson.guide;
  final sourceLinks = [
    for (final ref in course.references)
      LessonBlock(kind: BlockKind.reference, reference: ref),
  ];
  if (guide != null && guide.opening != null && guide.pitfall != null) {
    final text = annotateLesson(lesson.key, course.body);
    final key = course.widgetKey;
    return [
      _Beat('opening', 'Introduction', [
        LessonBlock(kind: BlockKind.hook, body: guide.hook, art: guide.key),
        LessonBlock(body: guide.opening!),
      ]),
      _Beat('idea', 'The idea', [
        for (final part in text.split('\n\n'))
          LessonBlock(kind: BlockKind.idea, body: part),
        if (guide.formula case final formula?)
          LessonBlock(kind: BlockKind.formula, body: formula),
      ]),
      _Beat('play', key == null ? 'See an example' : 'Explore', [
        if (key != null)
          LessonBlock(kind: BlockKind.lab, widgetKey: key)
        else
          const LessonBlock(kind: BlockKind.illustration),
      ]),
      _Beat('pitfall', 'Watch out', [
        LessonBlock(kind: BlockKind.pitfall, body: guide.pitfall!),
      ]),
      _Beat('takeaway', 'Takeaway', [
        LessonBlock(kind: BlockKind.takeaway, body: guide.takeaway),
        ...sourceLinks,
      ]),
    ];
  }

  final intro = <LessonBlock>[];
  final idea = <LessonBlock>[];
  final play = <LessonBlock>[];
  final pitfalls = <LessonBlock>[];
  final takeaway = <LessonBlock>[];
  if (course.body.isNotEmpty) idea.add(LessonBlock(body: course.body));
  if (course.widgetKey case final key?) {
    play.add(LessonBlock(kind: BlockKind.lab, widgetKey: key));
  }
  for (final block in course.blocks) {
    final destination = switch (block.kind) {
      BlockKind.hook => intro,
      BlockKind.idea => idea,
      BlockKind.play || BlockKind.lab || BlockKind.illustration => play,
      BlockKind.pitfall => pitfalls,
      BlockKind.takeaway => takeaway,
      BlockKind.reference => sourceLinks,
      _ => idea,
    };
    if (block.art != null && block.kind != BlockKind.hook &&
        block.kind != BlockKind.illustration) {
      destination.add(LessonBlock(kind: BlockKind.illustration, art: block.art));
    }
    if (block.body.isNotEmpty || (block.art != null &&
        (block.kind == BlockKind.hook || block.kind == BlockKind.illustration))) {
      destination.add(LessonBlock(
        kind: switch (block.kind) {
          BlockKind.lab || BlockKind.reference => BlockKind.paragraph,
          _ => block.kind,
        },
        body: block.body,
        art: block.art,
      ));
    }
    if (block.widgetKey case final key?) {
      if (!play.any((item) => item.widgetKey == key)) {
        play.add(LessonBlock(kind: BlockKind.lab, widgetKey: key));
      }
    }
    if (block.reference case final ref?) {
      sourceLinks.add(LessonBlock(kind: BlockKind.reference, reference: ref));
    }
  }
  return [
    _Beat('opening', 'Introduction', intro),
    if (idea.isNotEmpty) _Beat('idea', 'The idea', idea),
    if (play.isNotEmpty) _Beat('play', 'Explore', play),
    if (pitfalls.isNotEmpty) _Beat('pitfall', 'Watch out', pitfalls),
    _Beat('takeaway', takeaway.isEmpty ? 'Finish reading' : 'Takeaway', [
      ...takeaway, ...sourceLinks,
    ]),
  ];
}

class _StoryPage extends StatefulWidget {
  const _StoryPage({
    super.key,
    required this.page,
    required this.lesson,
    required this.initialFraction,
    required this.onScroll,
    required this.onSaveNote,
  });

  final _Beat page;
  final Lesson lesson;
  final double initialFraction;
  final ValueChanged<double> onScroll;
  final ValueChanged<String> onSaveNote;

  @override
  State<_StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<_StoryPage>
    with AutomaticKeepAliveClientMixin {
  final _scroll = ScrollController();
  int _reset = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (widget.initialFraction > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent * widget.initialFraction);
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
    final c = LearnColors.of(context);
    final lesson = widget.lesson;
    final page = widget.page;
    final gutter = AppSpace.gutterOf(context);
    final lab = page.blocks.any((block) => block.kind == BlockKind.lab);
    final opening = page.id == 'opening';
    final last = page.id == 'takeaway';
    final library = LearningScope.of(context);
    final previous = opening ? library.neighbour(lesson, -1) : null;
    return NotificationListener<ScrollEndNotification>(
      onNotification: (event) {
        if (event.depth == 0 && event.metrics.axis == Axis.vertical &&
            event.metrics.maxScrollExtent > 0) {
          widget.onScroll((event.metrics.pixels / event.metrics.maxScrollExtent)
              .clamp(0.0, 1.0).toDouble());
        }
        return false;
      },
      child: ListView(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(gutter, 22, gutter, 28),
        children: [
          if (opening) ...[
            _Title(lesson: lesson),
            if (library.historyNotice case final message?) ...[
              const SizedBox(height: 12),
              Text(message, style: c.meta),
            ],
            const SizedBox(height: 20),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.tint(lesson.subject.id),
                borderRadius: BorderRadius.circular(20),
              ),
              child: SizedBox(
                height: 184,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: LearnArt(
                    subject: lesson.subject.id,
                    concept: page.blocks.firstOrNull?.art ?? lesson.key,
                  ),
                ),
              ),
            ),
          ] else if (last) ...[
            Row(
              children: [
                ProgressRing(
                  value: 1,
                  size: 44,
                  thickness: 4,
                  label: Icon(Icons.done, color: c.forest, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text('${lesson.title} · Explored', style: c.label)),
              ],
            ),
          ] else ...[
            Text(lesson.title, style: c.meta),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(page.label, style: c.title(27)),
                if (lab)
                  TextButton.icon(
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('Reset'),
                    onPressed: () => setState(() => _reset++),
                  ),
              ],
            ),
          ],
          for (final (index, block) in page.blocks.indexed) ...[
            if (last && block.kind == BlockKind.reference &&
                (index == 0 || page.blocks[index - 1].kind != BlockKind.reference))
              const LearnHeading('Sources'),
            if ((block.kind != BlockKind.reference && block.body.isNotEmpty) ||
                block.kind == BlockKind.lab || block.kind == BlockKind.illustration)
              const SizedBox(height: 18),
            KeyedSubtree(
              key: ValueKey((index, _reset)),
              child: _BlockView(block: block, lesson: lesson),
            ),
            if (block.kind == BlockKind.takeaway && block.body.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: const Icon(Icons.note_add_outlined),
                  label: const Text('Save to my notes'),
                  onPressed: () => widget.onSaveNote(block.body),
                ),
              ),
          ],
          if (previous != null && !library.explored(previous)) ...[
            const SizedBox(height: 16),
            LearnRow(
              title: 'Recommended first',
              subtitle: previous.title,
              onTap: () => openLesson(context, previous, resume: true),
            ),
          ],
          if (page.id == 'idea' && lesson.guide != null && !lesson.revised) ...[
            const SizedBox(height: 18),
            IdeaSteps(topic: lesson.key),
          ],
          if (last) ...[
            if (library.historyNotice case final message?)
              Semantics(liveRegion: true, child: Text(message, style: c.meta)),
            _Related(lesson: lesson),
          ],
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final course = lesson.course;
    final reviewed = course.reviewedOn;
    final historical = lesson.key == 'sebi_derivatives';
    final india = lesson.subject.id == 'safety' ||
        const {'trading_day', 'order_types', 'demat', 'exchange', 'shares', 'liquidity',
            'long_short', 'tax_basics', 'disclosures', 'index_investing'}
            .contains(lesson.key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${lesson.subject.level}  ·  ${lesson.minutes} min', style: c.meta),
        const SizedBox(height: 10),
        Semantics(
          header: true,
          child: Text(lesson.title, style: c.title()),
        ),
        if (reviewed != null || historical || india) ...[
          const SizedBox(height: 12),
          Text([
            if (india || historical) 'India',
            if (historical) 'Historical research',
            if (reviewed != null) 'Reviewed $reviewed',
          ].join('  ·  '), style: c.meta),
        ],
      ],
    );
  }
}

class _BlockView extends StatelessWidget {
  const _BlockView({required this.block, required this.lesson});

  final LessonBlock block;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final body = block.body;
    switch (block.kind) {
      case BlockKind.idea:
      case BlockKind.play:
      case BlockKind.paragraph:
        return LessonText(text: body);
      case BlockKind.pitfall:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 4,
              color: c.gold,
            ),
            const SizedBox(height: 18),
            Text(body, style: c.reading),
          ],
        );
      case BlockKind.hook:
      case BlockKind.heading:
        if (body.isEmpty) return const SizedBox.shrink();
        return Semantics(header: true, child: Text(body, style: c.title(22)));
      case BlockKind.illustration:
        if (body.isNotEmpty || block.art != null || lesson.guide == null) {
          return LearnCanvas(
            caption: body.isEmpty ? null : body,
            child: SizedBox(height: 130, child: LearnArt(
              subject: lesson.subject.id, concept: block.art ?? lesson.key,
            )),
          );
        }
        return readingIllustration(lesson.key) ?? _WorkedExample(guide: lesson.guide!);
      case BlockKind.lab:
        final key = block.widgetKey!;
        final lab = buildLevelsLab(key) ?? buildMathLab(key) ??
            buildMechanicsLab(key) ?? buildDerivativesLab(key) ?? buildBehaviorLab(key);
        if (lab == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (key != 'match_roles') ...[
              Text('Illustrative example · Fictional numbers', style: c.meta),
              const SizedBox(height: 10),
            ],
            lab,
          ],
        );
      case BlockKind.formula:
        return LearnCanvas(
          child: Text(body, style: AppTypo.num(
            fontSize: 19, height: 1.5, color: c.forest,
          )),
        );
      case BlockKind.timeline:
      case BlockKind.comparison:
        final parts = body.split('\n').where((part) => part.trim().isNotEmpty);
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
                      Text('${i + 1}.  ', style: c.label)
                    else
                      Icon(Icons.compare_arrows, color: c.forest),
                    const SizedBox(width: 8),
                    Expanded(child: LessonText(text: part)),
                  ],
                ),
            ],
          ),
        );
      case BlockKind.takeaway:
        return Container(
          decoration: BoxDecoration(
            color: c.sage,
            border: BorderDirectional(start: BorderSide(color: c.forest, width: 3)),
          ),
          padding: const EdgeInsets.all(18),
          child: Text(body, style: c.reading.copyWith(fontWeight: FontWeight.w600)),
        );
      case BlockKind.reference:
        final ref = block.reference!;
        return _ReferenceLink(reference: ref);
      case BlockKind.definition:
        final term = glossaryTerms.where(
          (term) => term.names.any((name) => name.toLowerCase() == body.toLowerCase()),
        ).firstOrNull;
        if (term == null) return LessonText(text: body);
        return LearnRow(
          title: term.name,
          subtitle: term.definition,
          onTap: () => showDefinition(context, term),
        );
    }
  }
}

class _WorkedExample extends StatelessWidget {
  const _WorkedExample({required this.guide});

  final Guide guide;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final pair = guide.pair;
    if (guide.example == null) return const SizedBox.shrink();
    String display(double value, String unit) {
      final number = value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
      return unit == '₹' ? '₹$number' : '$number$unit';
    }
    return LearnCanvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Illustrative example', style: c.meta),
          const SizedBox(height: 8),
          if (pair != null) ...[
            LearnBars(items: [
              (label: pair.first, value: pair.a, display: display(pair.a, pair.unit),
                  color: c.forest),
              (label: pair.second, value: pair.b, display: display(pair.b, pair.unit),
                  color: c.gold),
            ]),
            const SizedBox(height: 16),
          ],
          Text(guide.example!, style: c.reading),
        ],
      ),
    );
  }
}

class _Related extends StatelessWidget {
  const _Related({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final subject = lesson.subject;
    final sequence = library.inSubject(subject);
    final index = sequence.indexWhere((entry) => entry.id == lesson.id);
    final next = index >= 0 && index + 1 < sequence.length
        ? sequence[index + 1] : null;
    final related = lesson.course.related.map(library.find)
        .whereType<Lesson>()
        .where((item) => item.id != lesson.id && item.id != next?.id)
        .take(2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lesson.key == 'complaints')
          LearnRow(
            title: 'Open Grievance',
            onTap: () => showLearnPage(context, const GrievanceScreen()),
          ),
        if (lesson.subject.id == 'app')
          LearnRow(
            title: lesson.key == 'weekly_report_card' || lesson.key == 'personal_results'
                ? 'See Weekly Reports' : 'See recommendations',
            leading: const Icon(Icons.open_in_new),
            onTap: () => library.openProduct(
              lesson.key == 'weekly_report_card' || lesson.key == 'personal_results',
            ),
          ),
        if (next != null) ...[
          const LearnHeading('Next concept'),
          LessonRow(lesson: next),
        ],
        if (related.isNotEmpty) ...[
          const LearnHeading('Related reading'),
          for (final item in related) LessonRow(lesson: item, showSubject: true),
        ],
        const SizedBox(height: 16),
        LearnRow(
          title: 'Explore ${subject.title}',
          leading: const Icon(Icons.menu_book_outlined),
          onTap: () => showLearnPage(context, SubjectScreen(subject: subject)),
        ),
      ],
    );
  }
}

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({required this.library, required this.lesson, this.excerpt});

  final String? excerpt;

  final LearningRepository library;
  final Lesson lesson;

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late final _text = TextEditingController(
    text: _draft(),
  );

  String _draft() {
    final existing = widget.library.progress.notes[widget.lesson.id] ?? '';
    final extra = widget.excerpt;
    if (extra == null || existing.contains(extra)) return existing;
    return existing.isEmpty ? extra : '$existing\n\n$extra';
  }

  bool _busy = false;
  bool _failed = false;

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.library.saveNote(widget.lesson.id, _text.text);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return AyreSheet(
      title: widget.lesson.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _text,
            maxLength: 2000,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Your note'),
          ),
          Text('Saved on this device for your account. Leave out sensitive details. '
              'Clear the text and save to remove the note.',
              style: c.meta),
          if (_failed) Text('Could not save your note. Try again.', style: c.reading),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: const Text('Save note'),
          ),
        ],
      ),
    );
  }
}

class _ReferenceLink extends StatelessWidget {
  const _ReferenceLink({required this.reference});

  final LessonReference reference;

  Future<void> _open(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Offer a plain error if an external browser is unavailable.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this source.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uri = reference.uri;
    if (uri == null) return const SizedBox.shrink();
    return LearnRow(
      title: reference.label,
      subtitle: [
        if (reference.asOf case final date?) 'As of $date',
        ?reference.detail,
        uri.host,
      ].join('  ·  '),
      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
      onTap: () => _open(context, uri),
    );
  }
}
