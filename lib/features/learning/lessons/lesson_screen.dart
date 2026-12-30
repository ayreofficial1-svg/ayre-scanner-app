import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/glossary/learning_glossary.dart';
import 'package:ayre_scanner/features/learning/illustrations/learn_art.dart';
import 'package:ayre_scanner/features/learning/illustrations/reading_illustrations.dart';
import 'package:ayre_scanner/features/learning/journal/learning_journal.dart';
import 'package:ayre_scanner/features/learning/labs/behavior_labs.dart';
import 'package:ayre_scanner/features/learning/labs/derivatives_labs.dart';
import 'package:ayre_scanner/features/learning/labs/lab_memory.dart';
import 'package:ayre_scanner/features/learning/labs/lab_widgets.dart';
import 'package:ayre_scanner/features/learning/labs/lesson_stage.dart';
import 'package:ayre_scanner/features/learning/labs/levels/levels_labs.dart';
import 'package:ayre_scanner/features/learning/labs/math/math_labs.dart';
import 'package:ayre_scanner/features/learning/labs/mechanics/mechanics_labs.dart';
import 'package:ayre_scanner/features/learning/library/learning_library.dart';
import 'package:ayre_scanner/features/learning/models/learn_context.dart'
    show LearnContext;
import 'package:ayre_scanner/features/learning/models/lesson_models.dart';
import 'package:ayre_scanner/features/learning/practice/practice_screen.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/repositories/lesson_progress.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/features/learning/widgets/learning_confirmation.dart';
import 'package:ayre_scanner/features/legal/screens/grievance_screen.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart'
    show AyreButton;
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/feedback/device_action.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart'
    show AyreBusyIndicator;
import 'package:ayre_scanner/shared/formatting/figure.dart'
    show formatDisplayDate;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'interactive_example.dart';
import 'worked_example.dart';

part 'lesson_controls.dart';
part 'lesson_sheets.dart';
part 'story_page.dart';
part 'lesson_blocks.dart';
part 'lesson_notes.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.lesson,
    this.resume = false,
    this.lab = false,
    this.initialStep,
    this.fromPath = false,
    this.sourceLabel,
  });

  final Lesson lesson;
  final bool resume;
  final bool lab;
  final String? initialStep;
  final bool fromPath;
  final String? sourceLabel;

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
    terms: _termsFor(_pages[index]),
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

  // Offer the same definitions as the dotted links, including published
  // steps with no bundled glossary. Reuse the result on repeated builds.
  final _terms = <LessonPage, List<GlossaryTerm>>{};
  List<GlossaryTerm> _termsFor(LessonPage page) => _terms.putIfAbsent(page, () {
    final lesson = widget.lesson;
    final names = <String>{};
    for (final block in page.blocks) {
      if (block.kind == BlockKind.illustration ||
          block.kind == BlockKind.formula ||
          block.kind == BlockKind.reference ||
          block.kind == BlockKind.definition) {
        continue;
      }
      if (block.kind == BlockKind.example && lesson.usesGuide) {
        final study = lesson.guide!.study;
        names.addAll(
          glossaryMatches(
            annotateLesson(lesson.key, [?study.intro, study.insight].join(' ')),
          ),
        );
      } else {
        names.addAll(glossaryMatches(annotateLesson(lesson.key, block.body)));
      }
    }
    return <GlossaryTerm>{
      if (lesson.usesGuide) ...lessonDefinitions(lesson.key),
      ...glossaryTerms.where((term) => names.contains(term.name)),
    }.toList();
  });

  bool _canExplain(LessonPage page) =>
      page.simple != null || page.deeper != null || _termsFor(page).isNotEmpty;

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
        onExplain: !_canExplain(_pages[_index])
            ? null
            : () {
                Navigator.pop(sheetContext);
                _explain();
              },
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
      builder: (_) => _ExplanationSheet(
        page: page,
        lesson: widget.lesson,
        terms: _termsFor(page),
      ),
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
    openLessonNote(context, widget.lesson, excerpt: excerpt);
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
      title: widget.sourceLabel == null
          ? lesson.subject.title
          : 'Back to Reports',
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
                  if (widget.sourceLabel case final source? when showControls)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpace.gutterOf(context),
                        6,
                        AppSpace.gutterOf(context),
                        0,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AyreText(
                          '${lesson.subject.title} · $source',
                          style: c.meta,
                        ),
                      ),
                    ),
                  if (showControls)
                    _StepBar(
                      pages: _pages,
                      index: _index,
                      onContents: _contents,
                      onExplain: _canExplain(current) ? _explain : null,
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
                      onNote: _index == 0 && !_finishing ? _note : null,
                      hasNote: _library.progress.notes.containsKey(lesson.id),
                      onNext: _finishing ? null : advance,
                    ),
                ],
              ),
            ),
    );
  }
}
