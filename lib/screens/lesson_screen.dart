import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:url_launcher/url_launcher.dart';

import '../learning/behavior_labs.dart';
import '../learning/contextual_learning.dart' show LearnContext;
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
import '../widgets/figure.dart' show formatDisplayDate;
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
  late final _pagedKeys = List.generate(
    _pages.length,
    (_) => GlobalKey<_StoryPageState>(),
  );
  final _seen = <LessonBlock, Set<String>>{};
  Set<String> _encountered = const {};
  int _linkedPages = 0;
  Widget? _readerBody;
  final _reading = ScrollController(keepScrollOffset: false);
  final _viewport = GlobalKey();
  bool _continuous = false;
  bool _restoring = false;

  // A jump or resume still resolves links in authored order. Opening the
  // first step needn't scan all the text in the rest of the lesson.
  Map<LessonBlock, Set<String>> _firstMentions(int through) {
    while (_linkedPages <= through) {
      final page = _pages[_linkedPages++];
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
        _seen[block] = _encountered;
        final terms = glossaryMatches(
          annotateLesson(widget.lesson.key, block.body),
        );
        if (terms.any((name) => !_encountered.contains(name))) {
          _encountered = {..._encountered, ...terms};
        }
      }
    }
    return _seen;
  }

  final _time = Stopwatch();
  late LearningRepository _library;
  PageController? _controller;
  int _index = 0;
  final _fractions = <int, double>{};
  int _reportedSeconds = 0;
  (String?, int, double, DateTime)? _lastRecorded;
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
    _library = LearningScope.readerOf(context);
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
    // Most updates stay inside one section. Only walk past adjacent
    // anchors when the reader has actually crossed their boundaries.
    var visible = _index;
    double? distance;
    if (metrics.extentAfter < 1 && metrics.pixels > 0) {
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
      _fractions[index] = fraction;
      if (index == _index && _visible) _remember();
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

  void _go(int index) {
    final controller = _controller;
    if (controller == null || !controller.hasClients) return;
    FocusScope.of(context).unfocus();
    if (MediaQuery.disableAnimationsOf(context) || (index - _index).abs() > 1) {
      // Jump over unvisited pages without briefly starting their exercises.
      controller.jumpToPage(index);
    } else {
      controller.animateToPage(
        index,
        duration: AppMotion.tabFade,
        curve: AppMotion.ease,
      );
    }
  }

  void _jumpToStep(int index) {
    _fractions[index] = 0;
    if (_continuous) {
      _saveTime();
      setState(() => _index = index);
      _restoreReading();
      _remember();
    } else {
      _pagedKeys[index].currentState?.scrollToStart();
      _go(index);
    }
  }

  void _contents() {
    final lesson = widget.lesson;
    FocusScope.of(context).unfocus();
    showAyreSheet<void>(
      context: context,
      builder: (sheetContext) => _LessonContents(
        lesson: lesson,
        selected: _index,
        continuous: _continuous,
        onStep: (index) {
          Navigator.pop(sheetContext);
          _jumpToStep(index);
        },
        onChangeMode: () {
          Navigator.pop(sheetContext);
          _changeMode();
        },
        onPractice: () {
          Navigator.pop(sheetContext);
          showLearnPage(context, PracticeScreen(topic: lesson.key));
        },
        onPath: () {
          Navigator.pop(sheetContext);
          showLearnPage(context, SubjectScreen(subject: lesson.subject));
        },
      ),
    );
  }

  void _explain() {
    final page = _pages[_index];
    showAyreSheet<void>(
      context: context,
      builder: (_) => _ExplanationSheet(
        page: page,
        lesson: widget.lesson,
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
    setState(() => _saving = true);
    try {
      await _library.toggleBookmark(widget.lesson.id);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Couldn’t update your library. Try again.'),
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
    final current = _pages[_index];
    final last = _index == _pages.length - 1;
    final next = last ? _library.neighbour(lesson, 1) : null;
    final previous = !_continuous && _index == 0
        ? _library.neighbour(lesson, -1)
        : null;
    final c = LearnColors.of(context);
    final showControls = MediaQuery.viewInsetsOf(context).bottom == 0;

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
              ? 'Switch back to step-by-step mode.'
              : 'Reading mode: scroll through all the steps in one go.',
          isSelected: _continuous,
          icon: AyreIcon(
            _continuous ? AyreGlyph.course : AyreGlyph.document,
            color: _controller == null ? context.tokens.textDisabled : c.forest,
          ),
          onPressed: _controller == null ? null : _changeMode,
        ),
        IconButton(
          tooltip: hasNote ? 'Edit your note' : 'Add a note',
          onPressed: _controller == null ? null : () => _note(),
          icon: AyreIcon(
            AyreGlyph.edit,
            color: _controller == null
                ? context.tokens.textDisabled
                : hasNote ? c.forest : c.muted,
          ),
        ),
        IconButton(
          tooltip: saved ? 'Remove bookmark' : 'Save lesson',
          onPressed: _saving || _controller == null ? null : _bookmark,
          icon: AyreIcon(
            AyreGlyph.bookmark,
            filled: saved,
            color: _saving || _controller == null
                ? context.tokens.textDisabled
                : c.forest,
          ),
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
                  if (showControls)
                    _StepBar(
                      pages: _pages,
                      index: _index,
                      onContents: _contents,
                      onExplain: current.simple != null || current.deeper != null
                          ? _explain
                          : null,
                    ),
                  Expanded(
                    child: _ActiveStep(
                      index: _index,
                      child: _readerBody ??= _continuous ? _reader() : _steps(),
                    ),
                  ),
                  if (showControls && (!_continuous || last))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 6, 16, 10),
                      child: Row(
                        children: [
                          if (!_continuous && (_index > 0 || previous != null)) ...[
                            IconButton(
                              tooltip: _index > 0
                                  ? 'Previous step'
                                  : 'Previous lesson',
                              onPressed: () {
                                if (_index > 0) {
                                  _go(_index - 1);
                                } else if (previous != null) {
                                  switchLesson(previous);
                                }
                              },
                              icon: AyreIcon(AyreGlyph.back, color: c.forest),
                            ),
                            const SizedBox(width: 8),
                          ],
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
    final short = MediaQuery.textScalerOf(context).scale(14) > 18 ||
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
                  label: '$step · ${pages[index].label}',
                  hint: 'Open lesson contents',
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
                              short ? step : '$step · Contents',
                              style: c.meta.copyWith(color: c.forest, fontSize: 14),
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
                    tooltip: 'Explain it more simply',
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
                    icon: AyreIcon(AyreGlyph.insights, color: c.forest, size: 16),
                    label: const Text('Explain'),
                  ),
            ],
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: (index + 1).toDouble()),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.buttonPress,
            curve: AppMotion.easeInOut,
            builder: (_, progress, _) => Row(
              children: [
                for (var i = 0; i < pages.length; i++)
                  Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: Color.lerp(
                          c.raised,
                          c.progress,
                          (progress - i).clamp(0.0, 1.0).toDouble(),
                        ),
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
    required this.onChangeMode,
    required this.onPractice,
    required this.onPath,
  });

  final Lesson lesson;
  final int selected;
  final bool continuous;
  final ValueChanged<int> onStep;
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
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    child: Row(
                      children: [
                        Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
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
          if (lesson.questions.isNotEmpty)
            LearnRow(
              title: 'Practise this lesson',
              leading: AyreIcon(AyreGlyph.refresh, color: c.forest),
              onTap: onPractice,
            ),
          LearnRow(
            title: continuous ? 'Read step by step' : 'Read on one page',
            subtitle: continuous
                ? 'Swipe or use the arrows'
                : 'Scroll through all steps',
            leading: AyreIcon(
              continuous ? AyreGlyph.course : AyreGlyph.document,
              color: c.forest,
            ),
            onTap: onChangeMode,
          ),
          LearnRow(
            title: 'Explore ${lesson.subject.title}',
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
    final guide = lesson.usesGuide ? lesson.guide : null;
    final terms = guide == null ? const <GlossaryTerm>[] : lessonDefinitions(lesson.key);
    return AyreSheet(
      title: 'Explain it more simply',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (page.simple != null && page.deeper != null) ...[
            Text(
              'Start with the short explanation. If you want to know why '
              'it works or when it might change, take a closer look.',
              style: c.meta,
            ),
            const SizedBox(height: 16),
          ],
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
                  Text('In plain words', style: c.label.copyWith(color: c.forest)),
                  AyreText(plainLessonText(simple), style: c.reading),
                ],
              ),
            ),
          if (page.deeper case final deeper?)
            if (page.simple == null)
              AyreText(plainLessonText(deeper), style: c.reading)
            else
              LearnDisclosure(
                title: page.id == 'idea'
                    ? 'Show the precise definition'
                    : 'Explain it in more depth',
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
                      onTap: () => showDefinition(context, term),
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
    final historyNotice = opening || last
        ? LearningScope.readerOf(context).historyNotice
        : null;
    final library = opening ? LearningScope.catalogueOf(context) : null;
    final previous = library?.prerequisite(lesson);
    final idea = page.id == 'idea' ||
        page.blocks.any((block) => block.kind == BlockKind.idea);
    final activity = page.id == 'play' ? guide : null;
    final standalone = activity != null &&
        InteractiveExample.sceneFor(activity.key) != null;
    final historical = lesson.key == 'sebi_derivatives' ||
        lesson.key == 'sebi_behaviour';
    final content = Padding(
      padding: EdgeInsets.fromLTRB(gutter, widget.continuous && !opening ? 0 : 22, gutter, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.continuous && !opening) ...[
            Divider(height: 1, color: c.line),
            const SizedBox(height: 22),
            AyreText(
              'Step ${widget.index + 1} of ${lesson.pages.length}',
              style: c.meta.copyWith(color: c.forest),
            ),
            const SizedBox(height: 6),
          ],
          if (opening) ...[
            _LessonCover(
              lesson: lesson,
              art: page.heroKey ?? page.blocks.firstOrNull?.art ?? lesson.heroKey,
            ),
            if (historyNotice case final message?) ...[
              const SizedBox(height: 12),
              Text(message, style: c.meta),
            ],
          ] else if (last) ...[
            Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: active ? 1 : 0),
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
                Expanded(
                  child: Semantics(
                    header: true,
                    child: AyreText(page.label, style: c.sectionTitle),
                  ),
                ),
              ],
            ),
          ] else ...[
            if (!widget.continuous) ...[
              AyreText(lesson.title, style: c.meta),
              const SizedBox(height: 8),
            ],
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Semantics(header: true, child: AyreText(page.label, style: c.pageTitle)),
                if (lab)
                  TextButton.icon(
                    icon: AyreIcon(AyreGlyph.refresh, color: c.forest, size: 17),
                    label: const Text('Reset'),
                    onPressed: () {
                      LabMemory.reset(context, page.id);
                      setState(() => _reset++);
                    },
                  ),
              ],
            ),
          ],
          if (activity != null && activity.key != 'levels' && !standalone) ...[
            const SizedBox(height: 12),
            AyreText(
              activity.prediction,
              style: c.reading.copyWith(fontWeight: FontWeight.w600),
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
                  active: active,
                  child: _blocks[index],
                ),
              ),
            ],
          if (idea && guide != null) ...[
            const SizedBox(height: 18),
            IdeaSteps(topic: lesson.key),
          ],
          if (historical && guide != null && (idea || activity != null))
            for (final source in lesson.course.references)
              _ReferenceLink(reference: source),
          if (page == lesson.recallPage && !standalone) ...[
            const SizedBox(height: 12),
            LearnDisclosure(
              title: 'Make a prediction (optional)',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Text(
                    'What do you think will happen next? Take a guess if you '
                    'like, then read the explanation to see why it worked out '
                    'that way.',
                    style: c.meta,
                  ),
                  LabFields(
                    prefix: '${Uri.encodeComponent(page.id)}/predict/',
                    active: active,
                    child: PredictionPrompt(key: ValueKey(_reset), lesson: lesson),
                  ),
                ],
              ),
            ),
          ],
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
            TextButton.icon(
              icon: AyreIcon(AyreGlyph.copy, color: c.forest),
              label: const Text('Save to my notes'),
              onPressed: () => widget.onSaveNote(lesson.summary),
            ),
            if (lesson.questions.isNotEmpty)
              LearnRow(
                title: 'Practise this lesson',
                subtitle: 'Review with flashcards',
                leading: AyreIcon(AyreGlyph.refresh, color: c.forest),
                onTap: () =>
                    showLearnPage(context, PracticeScreen(topic: lesson.key)),
              ),
            LearnRow(
              title: 'Write my takeaway',
              subtitle: 'Save to my journal',
              leading: AyreIcon(AyreGlyph.edit, color: c.forest),
              onTap: () =>
                  saveLessonTakeaway(context, lesson.title, lesson.summary),
            ),
            if (historyNotice case final message?)
              Semantics(liveRegion: true, child: Text(message, style: c.meta)),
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
              'The examples here are made up and only meant for learning. '
              'Historical research is labelled separately.',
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
        final wide = constraints.maxWidth >= 490 &&
            MediaQuery.textScalerOf(context).scale(16) < 22;
        final picture = Container(
          height: wide ? 160 : 136,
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
  const _Title({required this.lesson});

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
        Wrap(
          alignment: WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            if (number != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.sage,
                  borderRadius: AppShape.field,
                ),
                child: AyreText(
                  'Lesson $number',
                  style: c.meta.copyWith(color: c.forest),
                ),
              ),
            AyreText('${lesson.minutes} min · ${lesson.subject.level}', style: c.meta),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(header: true, child: AyreText(lesson.title, style: c.pageTitle)),
        if (reviewed != null || historical || india) ...[
          const SizedBox(height: 12),
          AyreText(
            [
              if (india || historical) 'India',
              if (historical) 'Historical research',
              if (historical && lesson.usesGuide) 'SEBI · 20 Aug 2026',
              if (reviewed != null) 'Last checked ${formatDisplayDate(reviewed)}',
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

  void _showCaution(BuildContext context) {
    final reader = context.findAncestorStateOfType<_LessonScreenState>();
    if (reader == null) return;
    final index = lesson.pages.indexWhere(
      (page) => page.id == 'pitfall' ||
          page.blocks.any((item) => item.kind == BlockKind.pitfall),
    );
    reader._jumpToStep(index < 0 ? lesson.pages.length - 1 : index);
  }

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
        return Container(
          decoration: BoxDecoration(
            color: context.tokens.highlightSoft,
            borderRadius: AppShape.field,
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              AyreIcon(AyreGlyph.flag, color: c.gold, size: 24),
              linked(),
            ],
          ),
        );
      case BlockKind.hook:
        return linked(c.reading);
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
          onLearnMore: () => _showCaution(context),
          walkthrough: InteractiveExample.sceneFor(guide.key) == null
              ? guide.activity
              : null,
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
        return LessonStage(
          onLearnMore: () => _showCaution(context),
          // These two cards already explain each field inside the exercise.
          walkthrough: key == 'recommendation_card' || key == 'weekly_report_card'
              ? null
              : guide?.activity,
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
        if (next != null) ...[
          const LearnHeading('Next concept'),
          LessonRow(lesson: next, note: notes[next.key]),
        ],
        if (related.isNotEmpty) ...[
          const LearnHeading('Related reading'),
          for (final item in related)
            LessonRow(lesson: item, showSubject: true, note: notes[item.key]),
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
        const SnackBar(content: Text('Couldn’t open this source.')),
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
        if (DateTime.tryParse(reference.asOf ?? '') case final date?)
          'As of ${formatDisplayDate(date)}',
        ?reference.detail,
        uri.host,
      ].join(' · '),
      trailing: const AyreIcon(AyreGlyph.external, size: 18),
      onTap: () => _open(context, uri),
    );
  }
}
