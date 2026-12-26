import 'dart:async';

import 'package:flutter/material.dart';

import '../learning/behavior_labs.dart';
import '../learning/contextual_learning.dart' show LearnContext;
import '../learning/derivatives_labs.dart';
import '../learning/interactive_example.dart';
import '../learning/lab_memory.dart';
import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_glossary.dart';
import '../learning/learning_journal.dart';
import '../learning/learning_repository.dart';
import '../learning/lesson_models.dart';
import '../learning/lesson_progress.dart';
import '../learning/lesson_stage.dart';
import '../learning/levels_labs.dart';
import '../learning/math_labs.dart';
import '../learning/mechanics_labs.dart';
import '../learning/reading_illustrations.dart';
import '../learning/worked_example.dart';
import '../theme/app_theme.dart';
import '../widgets/app_haptics.dart';
import '../widgets/ayre_components.dart' show AyreButton;
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_sheet.dart';
import '../widgets/device_action.dart';
import '../widgets/figure.dart' show formatDisplayDate;
import '../widgets/state_views.dart' show AyreBusyIndicator;
import 'grievance_screen.dart';
import 'learning_library.dart';
import 'practice_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.lesson,
    this.resume = false,
    this.lab = false,
    this.initialStep,
    this.fromPath = false,
  });

  final Lesson lesson;
  final bool resume;
  final bool lab;
  final String? initialStep;
  final bool fromPath;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen>
    with WidgetsBindingObserver {
  late final _pages = widget.lesson.pages;
  late final _anchors = List.generate(_pages.length, (_) => GlobalKey());
  late final _pagedKeys = List.generate(
    _pages.length,
    (_) => GlobalKey<_StoryPageState>(),
  );
  Widget? _readerBody;
  final _reading = ScrollController(keepScrollOffset: false);
  final _viewport = GlobalKey();
  bool _continuous = false;
  bool _restoring = false;

  // A step can be opened directly from search, Contents or a saved place.
  // Link each term at its first mention on that step, including on resume.
  Map<LessonBlock, Set<String>> _firstMentions(int index) {
    final seen = <LessonBlock, Set<String>>{};
    var encountered = <String>{};
    for (final block in _pages[index].blocks) {
      if (block.body.isEmpty ||
          const {
            BlockKind.illustration,
            BlockKind.formula,
            BlockKind.reference,
            BlockKind.definition,
          }.contains(block.kind)) {
        continue;
      }
      seen[block] = encountered;
      // Only prose in a case carries links. Never suppress an explanation's
      // first definition just because a table label used that word.
      if (block.kind == BlockKind.example && widget.lesson.usesGuide) {
        final study = widget.lesson.guide!.study;
        encountered = {
          ...encountered,
          ...glossaryMatches(
            annotateLesson(
              widget.lesson.key,
              [?study.intro, study.insight].join(' '),
            ),
          ),
        };
        continue;
      }
      final terms = glossaryMatches(
        annotateLesson(widget.lesson.key, block.body),
      );
      encountered = {...encountered, ...terms};
    }
    return seen;
  }

  final _time = Stopwatch();
  late LearningRepository _library;
  PageController? _controller;
  int _index = 0;
  int? _shortcutStep;
  final _fractions = <int, double>{};
  int _reportedSeconds = 0;
  (String?, int, double, DateTime)? _lastRecorded;
  bool _saving = false;
  bool _finishing = false;
  // The completion sheet may be reopened after practice. Keep this state
  // scoped to the reader who actually finished, including a guest visit.
  ({String? reader})? _finishVisit;
  bool get _finishedHere => _finishVisit == (reader: _library.reader);
  bool _turning = false;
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
    _library = LearningScope.readerOf(context);
    _library.ensureLoaded();
    _visible =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (_controller == null && _library.hydrated) {
      final lesson = widget.lesson;
      final requested =
          widget.initialStep ?? (widget.lab ? lesson.labPage?.id : null);
      final target = lesson.pageIndex(requested);
      if (target >= 0) {
        _index = target;
        if (_library.stepOf(lesson) > 0) _shortcutStep = target;
      } else if (widget.resume) {
        final step = _library.stepOf(lesson);
        _index = step > 0 ? step - 1 : 0;
        final saved = _library.progress.places[lesson.id];
        if (saved != null && step > 0) {
          if (saved.block == 'pitfall' && _pages[_index].id != 'pitfall') {
            _fractions[_index] = 1;
          } else if (_pages[_index].id == saved.block) {
            _fractions[_index] = saved.fraction;
          }
        }
      }
      _continuous = _library.progress.readingMode;
      _controller = PageController(initialPage: _index, keepPage: false);
      if (_continuous) _restoreReading();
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
      _lastRecorded = null;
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
    // A calculator or activity visit should leave an existing reading
    // place intact until the reader actually moves on in the lesson.
    if (_shortcutStep == _index) return;
    _shortcutStep = null;
    final fraction = _fractions[_index] ?? 0.0;
    // Restoring a scroll offset or ending a drag can report the same
    // position twice. A new visit, day, or failed write must still record.
    final place = (
      _library.reader,
      _index,
      fraction,
      DateUtils.dateOnly(DateTime.now()),
    );
    if (_lastRecorded == place && _library.historyNotice == null) return;
    _lastRecorded = place;
    unawaited(
      _library.record(
        widget.lesson.id,
        place: ReadingPlace(_pages[_index].id, fraction),
      ),
    );
  }

  void _viewPath() {
    final navigator = Navigator.of(context);
    if (widget.fromPath && navigator.canPop()) {
      navigator.pop();
      return;
    }
    navigator.pushReplacement<void, void>(
      terminalRoute<void>(
        builder: (_) => SubjectScreen(subject: widget.lesson.subject),
      ),
    );
  }

  void _nextLesson(Lesson next) {
    Navigator.of(context).pushReplacement<void, void>(
      terminalRoute<void>(
        builder: (_) => LessonScreen(
          lesson: next,
          resume: !_library.explored(next),
          fromPath: widget.fromPath,
        ),
      ),
    );
  }

  void _practice() {
    final lesson = widget.lesson;
    showLearnPage(
      context,
      PracticeScreen(
        topic: lesson.key,
        afterCheck: LessonQuickCheck.responseOf(context, lesson) != null,
      ),
    );
  }

  Future<void> _finish() async {
    if (_finishing || _turning || _index != _pages.length - 1) return;
    _shortcutStep = null;
    final lesson = widget.lesson;
    final reader = _library.reader;
    final completed = _library.explored(lesson);
    setState(() => _finishing = true);
    _saveTime();
    try {
      if (!_finishedHere) {
        await _library.record(
          lesson.id,
          place: ReadingPlace(_pages.last.id, _fractions[_index] ?? 0),
          end: true,
        );
        if (!mounted || !_visible || reader != _library.reader) return;
        if (reader != null && !_library.explored(lesson)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Couldn’t save completion. Please try again.'),
            ),
            snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
          );
          return;
        }
        _finishVisit = (reader: reader);
        if (!completed) AppHaptics.success(context);
      }
      final next = reader == null
          ? _library.neighbour(lesson, 1)
          : _library.upNextIn(lesson.subject);
      final action = await showAyreSheet<_AfterLesson>(
        context: context,
        builder: (_) => _LessonComplete(
          lesson: lesson,
          next: next,
          resumeStep: next == null ? 0 : _library.stepOf(next),
          notice: _library.historyNotice,
        ),
      );
      if (!mounted || reader != _library.reader) return;
      switch (action) {
        case _AfterLesson.next:
          if (next != null) _nextLesson(next);
        case _AfterLesson.practice:
          _practice();
        case _AfterLesson.path:
          _viewPath();
        case null:
          break;
      }
    } finally {
      if (mounted) setState(() => _finishing = false);
    }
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
      if (!mounted || !_reading.hasClients) {
        _restoring = false;
        return;
      }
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
    });
  }

  bool _readScroll(ScrollNotification event) {
    if (!_visible ||
        _restoring ||
        event.depth != 0 ||
        event.metrics.axis != Axis.vertical) {
      return false;
    }
    if (event is! ScrollEndNotification && event is! ScrollUpdateNotification) {
      return false;
    }
    final metrics = event.metrics;
    final threshold = metrics.viewportDimension * .30;
    // Most updates stay inside one section. Only walk past adjacent
    // anchors when the reader has actually crossed their boundaries.
    var visible = _index;
    double? distance;
    if (metrics.extentBefore < 1) {
      visible = 0;
      distance = _distance(visible);
    } else if (metrics.extentAfter < 1) {
      visible = _pages.length - 1;
      distance = _distance(visible);
    } else {
      distance = _distance(visible);
      while (visible > 0 && (distance ?? double.infinity) > threshold) {
        distance = _distance(--visible);
      }
      while (visible + 1 < _pages.length) {
        final next = _distance(visible + 1);
        if (next == null || next > threshold) break;
        visible++;
        distance = next;
      }
    }
    final height = _anchors[visible].currentContext?.size?.height ?? 0;
    final room = height - metrics.viewportDimension;
    _fractions[visible] = room > 0
        ? (-(distance ?? 0) / room).clamp(0.0, 1.0)
        : 0;
    final changed = _index != visible;
    if (changed) setState(() => _index = visible);
    if (changed || event is ScrollEndNotification) _remember();
    return false;
  }

  Future<void> _changeMode() async {
    setState(() {
      _readerBody = null;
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
          snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
        );
      }
    }
  }

  Widget _section(int index) => _StoryPage(
    key: _continuous ? _anchors[index] : _pagedKeys[index],
    page: _pages[index],
    lesson: widget.lesson,
    seen: _firstMentions(index),
    continuous: _continuous,
    index: index,
    initialFraction: _fractions[index] ?? 0,
    onScroll: (fraction) {
      if (!_visible) return;
      _fractions[index] = fraction;
      if (index == _index) _remember();
    },
    onSaveNote: _note,
  );

  Widget _steps() => PageView.builder(
    controller: _controller,
    itemCount: _pages.length,
    onPageChanged: (value) {
      setState(() => _index = value);
      _saveTime();
      _remember();
    },
    itemBuilder: (_, index) => _section(index),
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

  Future<void> _go(int index, {bool restart = false}) async {
    if (_turning ||
        _finishing ||
        _restoring ||
        index < 0 ||
        index >= _pages.length) {
      return;
    }
    FocusScope.of(context).unfocus();
    // In continuous mode, return to the section heading even if the
    // reader has just scrolled past the end of that section.
    if (restart || _continuous) _fractions[index] = 0;
    if (_continuous) {
      _saveTime();
      setState(() => _index = index);
      _restoreReading();
      _remember();
      return;
    }
    final controller = _controller;
    if (controller == null || !controller.hasClients) return;
    if (restart) _pagedKeys[index].currentState?.scrollToStart();
    if (index == _index) {
      if (restart) _remember();
      return;
    }
    if (MediaQuery.disableAnimationsOf(context) || (index - _index).abs() > 1) {
      // Jump over unvisited pages without briefly starting their exercises.
      controller.jumpToPage(index);
      return;
    }
    _turning = true;
    try {
      await controller.animateToPage(
        index,
        duration: AppMotion.controlChange,
        curve: AppMotion.ease,
      );
    } finally {
      _turning = false;
    }
  }

  void _contents() {
    _remember();
    final lesson = widget.lesson;
    FocusScope.of(context).unfocus();
    showAyreSheet<void>(
      context: context,
      builder: (sheetContext) => _LessonContents(
        lesson: lesson,
        selected: _index,
        continuous: _continuous,
        hasNote: _library.progress.notes.containsKey(lesson.id),
        onNote: () {
          Navigator.pop(sheetContext);
          _note();
        },
        onStep: (index) {
          Navigator.pop(sheetContext);
          _go(index, restart: true);
        },
        onChangeMode: () {
          Navigator.pop(sheetContext);
          _changeMode();
        },
        onPractice: () {
          Navigator.pop(sheetContext);
          _practice();
        },
        onPath: () {
          Navigator.pop(sheetContext);
          _viewPath();
        },
      ),
    );
  }

  void _explain() {
    _remember();
    final page = _pages[_index];
    showAyreSheet<void>(
      context: context,
      builder: (_) => _ExplanationSheet(page: page, lesson: widget.lesson),
    );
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
    final reader = _library.reader;
    setState(() => _saving = true);
    try {
      await _library.toggleBookmark(widget.lesson.id);
      if (mounted && reader == _library.reader) AppHaptics.selection(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Couldn’t update your library. Try again.'),
          ),
          snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _note([String? excerpt]) {
    _remember();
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
    final destination =
        widget.initialStep ??
        (widget.resume && !widget.lab
            ? _library.progress.places[lesson.id]?.block
            : null);
    final current = _pages[_index];
    final last = _index == _pages.length - 1;
    final c = LearnColors.of(context);
    final showControls = MediaQuery.viewInsetsOf(context).bottom == 0;
    final canGoBack = _index > 0 && !_finishing;
    final VoidCallback advance = last ? _finish : () => _go(_index + 1);
    final nextLabel = switch (last ? null : _pages[_index + 1].id) {
      null => _finishedHere ? 'Next steps' : 'Finish lesson',
      'play' when lesson.usesGuide => lesson.isTool ? 'Try it' : 'Try activity',
      'takeaway' when lesson.usesGuide => 'Check & recap',
      _ => 'Next',
    };

    return LearnPage(
      title: lesson.subject.title,
      actions: [
        IconButton(
          tooltip: saved ? 'Remove bookmark' : 'Save lesson',
          onPressed: _saving || _controller == null ? null : _bookmark,
          icon: LearnBookmarkIcon(
            saved: saved,
            color: _saving || _controller == null
                ? context.tokens.textDisabled
                : c.forest,
          ),
        ),
      ],
      child: _controller == null
          ? const Center(
              child: AyreBusyIndicator(semanticsLabel: 'Loading lesson'),
            )
          : LabMemory(
              key: ValueKey((_library.reader, lesson.id)),
              lessonId: lesson.id,
              library: _library,
              // An older link to the worked answer should still show it,
              // even when the lesson now asks for a prediction first.
              initialFields: {
                if (destination == 'example' &&
                    lesson.usesGuide &&
                    lesson.guide?.scene != null &&
                    _pages.first.id == 'play')
                  '${_pages.first.fieldPrefix(0)}open': true,
              },
              child: Column(
                children: [
                  if (showControls)
                    _StepBar(
                      pages: _pages,
                      index: _index,
                      onContents: _contents,
                      onExplain:
                          current.simple != null || current.deeper != null
                          ? _explain
                          : null,
                    ),
                  Expanded(
                    child: _ActiveStep(
                      index: _index,
                      child: _readerBody ??= _continuous ? _reader() : _steps(),
                    ),
                  ),
                  if (showControls)
                    _StepControls(
                      last: last,
                      label: nextLabel,
                      onPrevious: canGoBack ? () => _go(_index - 1) : null,
                      onNext: _finishing ? null : advance,
                    ),
                ],
              ),
            ),
    );
  }
}

class _StepControls extends StatelessWidget {
  const _StepControls({
    required this.last,
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final bool last;
  final String label;
  final VoidCallback? onPrevious;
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
    required this.next,
    required this.resumeStep,
    required this.notice,
  });

  final Lesson lesson;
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
              AyreIcon(AyreGlyph.check, color: c.forest),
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
              if (onExplain != null)
                if (short)
                  IconButton(
                    tooltip: 'Explain this step',
                    onPressed: onExplain,
                    icon: AyreIcon(AyreGlyph.insights, color: c.forest),
                  )
                else
                  TextButton.icon(
                    onPressed: onExplain,
                    style: TextButton.styleFrom(
                      foregroundColor: c.forest,
                      backgroundColor: c.sage,
                      textStyle: c.meta.copyWith(fontSize: 13),
                      minimumSize: const Size(48, 34),
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    icon: AyreIcon(
                      AyreGlyph.insights,
                      color: c.forest,
                      size: 16,
                    ),
                    label: const Text('Explain'),
                  ),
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

class _LessonContents extends StatelessWidget {
  const _LessonContents({
    required this.lesson,
    required this.selected,
    required this.continuous,
    required this.onStep,
    required this.hasNote,
    required this.onNote,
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
  const _ExplanationSheet({required this.page, required this.lesson});

  final LessonPage page;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final terms = lesson.usesGuide
        ? lessonDefinitions(lesson.key)
        : const <GlossaryTerm>[];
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
          if (terms.isNotEmpty)
            LearnDisclosure(
              title: 'Key terms',
              child: Column(
                children: [
                  for (final term in terms)
                    LearnRow(
                      title: term.label,
                      subtitle: term.definition,
                      onTap: () => showDefinition(
                        context,
                        term,
                        fromExplanation: lesson,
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
  });

  final LessonPage page;
  final bool continuous;
  final int index;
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
          child: Text(
            switch (lesson.usesGuideQuestions ? guide?.key : null) {
              'recommendation_card' => 'Check the reasoning',
              'weekly_report_card' => 'Compare the dates',
              'levels' => 'Calculate the ratio',
              _ => 'Quick check · Optional',
            },
            style: c.sectionTitle,
          ),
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
              LayoutBuilder(
                builder: (context, bounds) {
                  final heading = Semantics(
                    header: true,
                    child: AyreText(
                      page.label,
                      style: c.sectionTitle.copyWith(
                        fontSize: 21,
                        height: 1.25,
                      ),
                    ),
                  );
                  if (!showReset) return heading;
                  if (bounds.maxWidth <
                      MediaQuery.textScalerOf(context).scale(19) * 16) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        heading,
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: reset,
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: heading),
                      const SizedBox(width: 8),
                      reset,
                    ],
                  );
                },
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

class _Related extends StatelessWidget {
  const _Related({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.catalogueOf(context);
    final subject = lesson.subject;
    final sequence = library.inSubject(subject);
    final index = sequence.indexWhere((entry) => entry.id == lesson.id);
    final next = index >= 0 && index + 1 < sequence.length
        ? sequence[index + 1]
        : null;
    final guide = LearnContext.values
        .where((topic) => topic.key == lesson.key)
        .firstOrNull;
    final notes = guide?.related ?? const <String, String>{};
    final suggestions = lesson.course.related
        .map(library.find)
        .whereType<Lesson>()
        .where((item) => item.id != lesson.id && item.id != next?.id)
        .take(2);
    final related = <Lesson>{
      ...suggestions,
      for (final item in notes.keys.map(library.find).whereType<Lesson>())
        if (item.id != lesson.id && item.id != next?.id) item,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lesson.key == 'complaints')
          LearnRow(
            title: 'Make a complaint',
            onTap: () => showLearnPage(context, const GrievanceScreen()),
          ),
        if (lesson.subject.id == 'app')
          LearnRow(
            title:
                lesson.key == 'weekly_report_card' ||
                    lesson.key == 'personal_results'
                ? 'See weekly reports'
                : 'See recommendations',
            leading: const AyreIcon(AyreGlyph.external),
            onTap: () => library.openProduct(
              lesson.key == 'weekly_report_card' ||
                  lesson.key == 'personal_results',
            ),
          ),
        if (related.isNotEmpty)
          LearnDisclosure(
            title: 'Related reading',
            child: Column(
              children: [
                for (final item in related)
                  LessonRow(
                    lesson: item,
                    showSubject: true,
                    note: notes[item.key],
                  ),
              ],
            ),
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
      title: widget.library.progress.notes.containsKey(widget.lesson.id)
          ? 'Edit lesson note'
          : 'Add lesson note',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AyreText(widget.lesson.title, style: c.label),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            maxLength: 2000,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Your note',
              error: _failed
                  ? const LearnFieldError('Couldn’t save your note. Try again.')
                  : null,
            ),
          ),
          Text(
            'This note is saved on this device, for your account. '
            'Please leave out sensitive details. '
            'To remove the note, clear the text and save.',
            style: c.meta,
          ),
          const SizedBox(height: 12),
          AyreButton(label: 'Save note', busy: _busy, onPressed: _save),
        ],
      ),
    );
  }
}

class _ReferenceLink extends StatelessWidget {
  const _ReferenceLink({required this.reference});

  final LessonReference reference;

  @override
  Widget build(BuildContext context) {
    final uri = reference.uri;
    if (uri == null) return const SizedBox.shrink();
    return DeviceAction.link(
      uri,
      builder: (invoke, _) => LearnRow(
        title: reference.label,
        external: true,
        subtitle: [
          if (DateTime.tryParse(reference.asOf ?? '') case final date?)
            'As of ${formatDisplayDate(date)}',
          ?reference.detail,
          uri.host,
        ].join(' · '),
        trailing: const AyreIcon(AyreGlyph.external, size: 18),
        onTap: invoke,
      ),
    );
  }
}
