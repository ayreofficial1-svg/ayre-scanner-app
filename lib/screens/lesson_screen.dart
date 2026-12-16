import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:url_launcher/url_launcher.dart';

import '../learning/behavior_labs.dart';
import '../learning/lab_memory.dart';
import '../learning/lesson_stage.dart';
import '../learning/learning_journal.dart';
import '../widgets/ayre_components.dart' show Entrance, AyreButton;
import '../widgets/ayre_icons.dart';
import '../learning/derivatives_labs.dart';
import '../learning/idea_steps.dart';
import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/interactive_example.dart';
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
import 'practice_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.lesson,
    this.resume = false,
    this.lab = false,
  });

  final Lesson lesson;
  final bool resume;
  final bool lab;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen>
    with WidgetsBindingObserver {
  late final _pages = widget.lesson.pages;
  late final _anchors = List.generate(_pages.length, (_) => GlobalKey());
  late final _seen = _firstMentions();
  final _reading = ScrollController(keepScrollOffset: false);
  final _viewport = GlobalKey();
  bool _continuous = false;
  bool _restoring = false;

  // Compute links in authored order, including when resuming halfway through.
  Map<LessonBlock, Set<String>> _firstMentions() {
    final seen = <String>{};
    final before = <LessonBlock, Set<String>>{};
    for (final page in _pages) {
      for (final block in page.blocks) {
        if (block.body.isEmpty ||
            !const {
              BlockKind.hook,
              BlockKind.heading,
              BlockKind.idea,
              BlockKind.play,
              BlockKind.paragraph,
              BlockKind.example,
              BlockKind.timeline,
              BlockKind.comparison,
              BlockKind.callout,
              BlockKind.takeaway,
              BlockKind.pitfall,
            }.contains(block.kind)) {
          continue;
        }
        before[block] = Set.of(seen);
        seen.addAll(
          glossaryMatches(annotateLesson(widget.lesson.key, block.body)),
        );
      }
    }
    return before;
  }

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
    _visible =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (_controller == null && _library.hydrated) {
      final saved = widget.resume
          ? _library.progress.places[widget.lesson.id]
          : null;
      final index = _pages.indexWhere(
        (page) => widget.lab
            ? page == widget.lesson.labPage
            : page.id == saved?.block,
      );
      _index = index < 0 ? 0 : index;
      if (!widget.lab && index >= 0 && saved != null) {
        _fractions[index] = saved.fraction;
      }
      _continuous = _library.progress.readingMode;
      _controller = PageController(initialPage: _index, keepPage: false);
      if (_continuous) _restoreReading();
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
    unawaited(
      _library.record(
        widget.lesson.id,
        place: ReadingPlace(_pages[_index].id, fraction),
        end: last,
      ),
    );
  }

  double? _distance(int index) {
    final section = _anchors[index].currentContext?.findRenderObject();
    final viewport = _viewport.currentContext?.findRenderObject();
    if (section is! RenderBox ||
        viewport is! RenderBox ||
        !section.hasSize ||
        !viewport.hasSize) {
      return null;
    }
    return section.localToGlobal(Offset.zero, ancestor: viewport).dy;
  }

  void _restoreReading() {
    _restoring = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_reading.hasClients) return;
      final delta = _distance(_index);
      final section = _anchors[_index].currentContext?.size;
      if (delta != null && section != null) {
        final room = (section.height - _reading.position.viewportDimension)
            .clamp(0.0, section.height);
        final target =
            _reading.offset + delta + room * (_fractions[_index] ?? 0);
        _reading.jumpTo(target.clamp(0.0, _reading.position.maxScrollExtent));
      }
      _restoring = false;
      // A short published story can fit entirely on a tablet. There is no
      // scroll event to announce that its recap is already in view.
      if (_reading.position.extentAfter < 1 && _index != _pages.length - 1) {
        setState(() => _index = _pages.length - 1);
        _remember();
      }
    });
  }

  bool _readScroll(ScrollNotification event) {
    if (_restoring || event.depth != 0 || event.metrics.axis != Axis.vertical) {
      return false;
    }
    if (event is! ScrollEndNotification && event is! ScrollUpdateNotification) {
      return false;
    }
    final metrics = event.metrics;
    final threshold = metrics.viewportDimension * .30;
    var visible = 0;
    for (var i = 1; i < _pages.length; i++) {
      if ((_distance(i) ?? double.infinity) > threshold) break;
      visible = i;
    }
    if (metrics.extentAfter < 1 && metrics.pixels > 0) {
      visible = _pages.length - 1;
    }
    final height = _anchors[visible].currentContext?.size?.height ?? 0;
    final room = height - metrics.viewportDimension;
    _fractions[visible] = room > 0
        ? (-(_distance(visible) ?? 0) / room).clamp(0.0, 1.0)
        : 0;
    final changed = _index != visible;
    if (changed) setState(() => _index = visible);
    if (changed || event is ScrollEndNotification) _remember();
    return false;
  }

  Future<void> _changeMode() async {
    setState(() {
      _continuous = !_continuous;
      if (_continuous) {
        _restoreReading();
      } else {
        _controller?.dispose();
        _controller = PageController(initialPage: _index, keepPage: false);
      }
    });
    try {
      await _library.setReadingMode(_continuous);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Couldn’t save your reading preference on this device.',
            ),
          ),
        );
      }
    }
  }

  Widget _section(int index) => _StoryPage(
    key: _continuous ? _anchors[index] : ValueKey(_pages[index].id),
    page: _pages[index],
    lesson: widget.lesson,
    seen: _seen,
    continuous: _continuous,
    active: index == _index,
    initialFraction: _fractions[index] ?? 0,
    onScroll: (fraction) {
      _fractions[index] = fraction;
      if (index == _index && _visible) _remember();
    },
    onSaveNote: _note,
  );

  Widget _reader() => NotificationListener<ScrollNotification>(
    onNotification: _readScroll,
    child: SingleChildScrollView(
      key: _viewport,
      controller: _reading,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (var i = 0; i < _pages.length; i++) _section(i)],
      ),
    ),
  );

  void _go(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller!.jumpToPage(index);
    } else {
      _controller!.animateToPage(
        index,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _time.stop();
    _saveTime();
    _reading.dispose();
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
          const SnackBar(
            content: Text('Could not update your library. Try again.'),
          ),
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
        library: _library,
        lesson: widget.lesson,
        excerpt: excerpt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final saved = _library.progress.bookmarks.contains(lesson.id);
    final hasNote = _library.progress.notes.containsKey(lesson.id);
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
      title: lesson.subject.title,
      actions: [
        IconButton(
          tooltip: _continuous
              ? 'Use step-by-step mode'
              : 'Reading mode · scroll all steps',
          isSelected: _continuous,
          icon: AyreIcon(
            _continuous ? AyreGlyph.course : AyreGlyph.document,
            color: c.forest,
          ),
          onPressed: _controller == null ? null : _changeMode,
        ),
        IconButton(
          tooltip: hasNote ? 'Edit your note' : 'Add a note',
          onPressed: _controller == null ? null : () => _note(),
          icon: AyreIcon(AyreGlyph.edit, color: hasNote ? c.forest : c.muted),
        ),
        IconButton(
          tooltip: saved ? 'Remove bookmark' : 'Save lesson',
          onPressed: _saving || _controller == null ? null : _bookmark,
          icon: AyreIcon(AyreGlyph.bookmark, filled: saved, color: c.forest),
        ),
      ],
      child: _controller == null
          ? const Center(child: CircularProgressIndicator())
          : LabMemory(
              key: ValueKey((_library.reader, lesson.id)),
              lessonId: lesson.id,
              library: _library,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpace.gutterOf(context),
                      0,
                      AppSpace.gutterOf(context),
                      8,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'Step ${_index + 1} of ${_pages.length}  ·  ${current.label}',
                        style: c.meta,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpace.gutterOf(context),
                    ),
                    child: Semantics(
                      label:
                          '${current.label}, page ${_index + 1} of ${_pages.length}',
                      liveRegion: true,
                      child: Row(
                        children: [
                          for (var i = 0; i < _pages.length; i++)
                            Expanded(
                              child: AnimatedContainer(
                                duration: media.disableAnimations
                                    ? Duration.zero
                                    : const Duration(milliseconds: 150),
                                height: 4,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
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
                    child: _continuous
                        ? _reader()
                        : PageView.builder(
                            controller: _controller,
                            itemCount: _pages.length,
                            onPageChanged: (value) {
                              setState(() => _index = value);
                              _saveTime();
                              _remember();
                            },
                            itemBuilder: (context, index) {
                              return TickerMode(
                                enabled: index == _index,
                                child: _section(index),
                              );
                            },
                          ),
                  ),
                  if (media.viewInsets.bottom == 0 && (!_continuous || last))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 6, 16, 10),
                      child: Row(
                        children: [
                          if (!_continuous)
                            IconButton(
                              tooltip: _index > 0
                                  ? 'Previous page'
                                  : 'Previous lesson',
                              onPressed: _index > 0
                                  ? () => _go(_index - 1)
                                  : previous == null
                                  ? null
                                  : () => switchLesson(previous),
                              icon: const AyreIcon(AyreGlyph.back),
                            ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AyreButton(
                              label: last
                                  ? next == null
                                        ? 'View path'
                                        : 'Next lesson'
                                  : _pages[_index + 1].label,
                              glyph: AyreGlyph.forward,
                              onPressed: () {
                                if (!last) {
                                  _go(_index + 1);
                                } else if (next != null) {
                                  switchLesson(next);
                                } else {
                                  Navigator.of(
                                    context,
                                  ).pushReplacement<void, void>(
                                    terminalRoute<void>(
                                      builder: (_) => SubjectScreen(
                                        subject: lesson.subject,
                                      ),
                                    ),
                                  );
                                }
                              },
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

class _StoryPage extends StatefulWidget {
  const _StoryPage({
    super.key,
    required this.page,
    required this.active,
    required this.continuous,
    required this.seen,
    required this.lesson,
    required this.initialFraction,
    required this.onScroll,
    required this.onSaveNote,
  });

  final LessonPage page;
  final bool continuous;
  final bool active;
  final Map<LessonBlock, Set<String>> seen;
  final Lesson lesson;
  final double initialFraction;
  final ValueChanged<double> onScroll;
  final ValueChanged<String> onSaveNote;

  @override
  State<_StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<_StoryPage>
    with AutomaticKeepAliveClientMixin {
  final _scroll = ScrollController(keepScrollOffset: false);
  int _reset = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (widget.initialFraction > 0) {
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
    final c = LearnColors.of(context);
    final lesson = widget.lesson;
    final page = widget.page;
    final gutter = AppSpace.gutterOf(context);
    final guide = lesson.revised ? null : lesson.guide;
    final lab =
        !lesson.isTool &&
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
    final library = LearningScope.of(context);
    final previous = opening ? library.prerequisite(lesson) : null;
    final simple = page.simple;
    final deeper = page.deeper;
    final idea =
        page.id == 'idea' ||
        page.blocks.any((block) => block.kind == BlockKind.idea);
    final content = Padding(
      padding: EdgeInsets.fromLTRB(gutter, 22, gutter, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    concept:
                        page.heroKey ??
                        page.blocks.firstOrNull?.art ??
                        lesson.heroKey,
                  ),
                ),
              ),
            ),
          ] else if (last) ...[
            Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: widget.active ? 1 : 0),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 550),
                  curve: Curves.easeOutBack,
                  builder: (_, t, child) =>
                      Transform.scale(scale: .78 + .22 * t, child: child),
                  child: ProgressRing(
                    value: 1,
                    size: 44,
                    thickness: 4,
                    label: AyreIcon(AyreGlyph.check, color: c.forest, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(page.label, style: c.title(23))),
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
                    icon: const AyreIcon(AyreGlyph.refresh),
                    label: const Text('Reset'),
                    onPressed: () {
                      LabMemory.reset(context, page.id);
                      setState(() => _reset++);
                    },
                  ),
              ],
            ),
          ],
          if (!opening && page.heroKey != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 144,
              child: LearnArt(
                subject: lesson.subject.id,
                concept: page.heroKey,
              ),
            ),
          ],
          for (final (index, block) in page.blocks.indexed)
            if (block.kind != BlockKind.reference) ...[
              const SizedBox(height: 18),
              Entrance(
                key: ValueKey((index, _reset)),
                index: index,
                child: LabFields(
                  prefix: page.fieldPrefix(index),
                  active: widget.active,
                  child: _BlockView(
                    block: block,
                    lesson: lesson,
                    seen: widget.seen[block] ?? const {},
                  ),
                ),
              ),
            ],
          if (page == lesson.recallPage &&
              (guide == null ||
                  InteractiveExample.sceneFor(guide.key) == null)) ...[
            const SizedBox(height: 18),
            LabFields(
              prefix: '${Uri.encodeComponent(page.id)}/predict/',
              child: PredictionPrompt(key: ValueKey(_reset), lesson: lesson),
            ),
          ],
          if (simple != null || deeper != null) ...[
            const SizedBox(height: 16),
            if (simple != null)
              LearnDisclosure(
                title: 'Explain it simpler',
                child: Text(plainLessonText(simple), style: c.reading),
              ),
            if (deeper != null)
              LearnDisclosure(
                title: idea
                    ? 'Show the precise definition'
                    : 'Explain it deeper',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    if (idea && guide != null)
                      for (final term in lessonDefinitions(lesson.key))
                        LearnRow(
                          title: term.label,
                          subtitle: term.definition,
                          onTap: () => showDefinition(context, term),
                        ),
                    Text(plainLessonText(deeper), style: c.reading),
                  ],
                ),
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
          if (previous != null && !library.explored(previous)) ...[
            const SizedBox(height: 16),
            LearnRow(
              title: 'Recommended first',
              subtitle: previous.title,
              onTap: () => openLesson(context, previous, resume: true),
            ),
          ],
          if (idea && guide != null) ...[
            const SizedBox(height: 18),
            IdeaSteps(topic: lesson.key),
          ],
          if (last) ...[
            const SizedBox(height: 12),
            Text(
              'Fictional examples for learning only. Historical research is identified separately.',
              style: c.meta,
            ),
            const SizedBox(height: 12),
            LearnRow(
              title: 'Write my takeaway',
              subtitle: 'Save a personal reflection to my journal',
              leading: AyreIcon(AyreGlyph.edit, color: c.forest),
              onTap: () =>
                  saveLessonTakeaway(context, lesson.title, lesson.summary),
            ),
            TextButton.icon(
              icon: AyreIcon(AyreGlyph.copy, color: c.forest),
              label: const Text('Save to my notes'),
              onPressed: () => widget.onSaveNote(lesson.summary),
            ),
            if (lesson.questions.isNotEmpty)
              LearnRow(
                title: 'Practise this lesson',
                subtitle: 'Optional flashcards · no score',
                leading: AyreIcon(AyreGlyph.refresh, color: c.forest),
                onTap: () =>
                    showLearnPage(context, PracticeScreen(topic: lesson.key)),
              ),
            if (library.historyNotice case final message?)
              Semantics(liveRegion: true, child: Text(message, style: c.meta)),
            _Related(lesson: lesson),
          ],
        ],
      ),
    );
    if (widget.continuous) return content;
    return NotificationListener<ScrollEndNotification>(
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
        Text(lesson.metadata, style: c.meta),
        const SizedBox(height: 10),
        Semantics(header: true, child: Text(lesson.title, style: c.title())),
        if (reviewed != null || historical || india) ...[
          const SizedBox(height: 12),
          Text(
            [
              if (india || historical) 'India',
              if (historical) 'Historical research',
              if (reviewed != null) 'Last checked $reviewed',
            ].join('  ·  '),
            style: c.meta,
          ),
        ],
      ],
    );
  }
}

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
      case BlockKind.callout:
      case BlockKind.example:
        return LearnCanvas(child: linked());
      case BlockKind.pitfall:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 56, height: 4, color: c.gold),
            const SizedBox(height: 18),
            linked(),
          ],
        );
      case BlockKind.hook:
      case BlockKind.heading:
        if (body.isEmpty) return const SizedBox.shrink();
        return Semantics(header: true, child: linked(c.title(21)));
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
          caveat: guide.pitfall,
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
        if (lesson.isTool) return lab;
        return LessonStage(caveat: guide?.pitfall, child: lab);
      case BlockKind.formula:
        return LearnDisclosure(
          title: 'Show the maths',
          child: Text(
            body,
            style: AppTypo.num(fontSize: 19, height: 1.5, color: c.forest),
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
                      Text('${i + 1}.  ', style: c.label)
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
            border: BorderDirectional(
              start: BorderSide(color: c.forest, width: 3),
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: linked(c.reading.copyWith(fontWeight: FontWeight.w600)),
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
        ? sequence[index + 1]
        : null;
    final related = lesson.course.related
        .map(library.find)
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
            title:
                lesson.key == 'weekly_report_card' ||
                    lesson.key == 'personal_results'
                ? 'See Weekly Reports'
                : 'See recommendations',
            leading: const AyreIcon(AyreGlyph.external),
            onTap: () => library.openProduct(
              lesson.key == 'weekly_report_card' ||
                  lesson.key == 'personal_results',
            ),
          ),
        if (next != null) ...[
          const LearnHeading('Next concept'),
          LessonRow(lesson: next),
        ],
        if (related.isNotEmpty) ...[
          const LearnHeading('Related reading'),
          for (final item in related)
            LessonRow(lesson: item, showSubject: true),
        ],
        const SizedBox(height: 16),
        LearnRow(
          title: 'Explore ${subject.title}',
          leading: const AyreIcon(AyreGlyph.learn),
          onTap: () => showLearnPage(context, SubjectScreen(subject: subject)),
        ),
      ],
    );
  }
}

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({
    required this.library,
    required this.lesson,
    this.excerpt,
  });

  final String? excerpt;

  final LearningRepository library;
  final Lesson lesson;

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late final _text = TextEditingController(text: _draft());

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
          Text(
            'Saved on this device for your account. Leave out sensitive details. '
            'Clear the text and save to remove the note.',
            style: c.meta,
          ),
          if (_failed)
            Text('Could not save your note. Try again.', style: c.reading),
          const SizedBox(height: 12),
          AyreButton(label: 'Save note', onPressed: _busy ? null : _save),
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
      trailing: const AyreIcon(AyreGlyph.external, size: 18),
      onTap: () => _open(context, uri),
    );
  }
}
