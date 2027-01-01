import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/core/device/device_info.dart';
import 'package:ayre_scanner/features/learning/daily_concepts.dart';
import 'package:ayre_scanner/features/learning/lessons/worked_example.dart';
import 'package:ayre_scanner/features/learning/illustrations/learn_art.dart';
import 'package:ayre_scanner/features/learning/labs/lab_widgets.dart';
import 'package:ayre_scanner/features/learning/library/learning_library.dart';
import 'package:ayre_scanner/features/learning/practice/practice_screen.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/features/notifications/push_service.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart'
    show formatDisplayDate;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

extension on DailyConcept {
  Lesson? lessonIn(LearningRepository library) => library.find('guide/$topic');

  String titleFor(Lesson lesson) => lesson.revised ? lesson.title : headline;
}

Future<void> showDailyLessonReminder(BuildContext context) async {
  await showAyreSheet<void>(
    context: context,
    builder: (_) => const _ReminderSheet(),
  );
}

class DailyConceptHero extends StatelessWidget {
  const DailyConceptHero({super.key, required this.day, this.featuredLessonId});

  final DateTime day;
  final String? featuredLessonId;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final concept = conceptFor(day);
    final daily = concept.lessonIn(LearningScope.of(context));
    if (daily == null) return const SizedBox.shrink();
    final sameLesson = daily.id == featuredLessonId;
    final showArt = MediaQuery.textScalerOf(context).scale(16) <= 20;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppShape.field,
        onTap: () => showLearnPage(
          context,
          DailyConceptScreen(
            day: DateUtils.isSameDay(day, DateTime.now()) ? null : day,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              if (showArt) ...[
                SizedBox.square(
                  dimension: 40,
                  child: LearnArt(
                    subject: daily.subject.id,
                    concept: daily.heroKey,
                    compact: true,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AyreText(
                      'Today’s concept · 1 min',
                      style: c.meta.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    AyreText(
                      sameLesson ? 'Preview this lesson' : concept.titleFor(daily),
                      semanticsLabel: sameLesson ? 'Preview this lesson. ${daily.title}' : null,
                      style: c.label,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AyreIcon(AyreGlyph.forward, color: c.link, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class DailyConceptScreen extends StatefulWidget {
  const DailyConceptScreen({super.key, this.day});

  final DateTime? day;

  @override
  State<DailyConceptScreen> createState() => _DailyConceptScreenState();
}

class _DailyConceptScreenState extends State<DailyConceptScreen>
    with WidgetsBindingObserver {
  DateTime _today = DateTime.now();
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleNextDay();
  }

  void _scheduleNextDay() {
    _midnight?.cancel();
    if (widget.day != null) return;
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now), _refreshDay);
  }

  void _refreshDay() {
    final now = DateTime.now();
    if (!DateUtils.isSameDay(now, _today)) setState(() => _today = now);
    _scheduleNextDay();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshDay();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final date = widget.day ?? _today;
    final concept = conceptFor(date);
    final lesson = concept.lessonIn(library);
    if (lesson == null) {
      return const LearnPage(
        title: 'Daily concept',
        child: Center(child: Text('This concept is currently unavailable.')),
      );
    }
    final localDate = formatDisplayDate(date);
    final headline = concept.titleFor(lesson);
    final preview = lesson.dailyPreview;
    final example = preview.example;
    final summary = lesson.summary;
    final done = library.explored(lesson);
    final step = library.stepOf(lesson);
    final cards = lesson.questions.length;
    void readLesson() => openLesson(context, lesson, resume: !done);
    return LearnPage(
      title: widget.day == null ? 'Today’s concept' : localDate,
      actions: [
        IconButton(
          tooltip: 'About daily concepts',
          icon: AyreIcon(AyreGlyph.about, color: c.forest),
          onPressed: () => showSectionInfo(
            context: context,
            title: 'Daily concept',
            message:
                'A different lesson appears here each day. Reading this '
                'preview keeps your place in the full lesson.',
            onLearnMore: readLesson,
          ),
        ),
        if (PushService.instance.dailyReminderAvailable)
          IconButton(
            tooltip: 'Daily lesson reminder',
            icon: const AyreIcon(AyreGlyph.bell),
            onPressed: () => showDailyLessonReminder(context),
          ),
      ],
      child: LearnList(
        key: ValueKey(date),
        children: [
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AyreText(
                  widget.day == null
                      ? '$localDate · ${lesson.subject.title}'
                      : 'Archive · ${lesson.subject.title}',
                  style: c.kicker.copyWith(
                    color: c.chapterInk(lesson.subject.id),
                  ),
                ),
              ),
              if (MediaQuery.textScalerOf(context).scale(16) < 21) ...[
                const SizedBox(width: 10),
                SizedBox(
                  width: 84,
                  height: 48,
                  child: LearnArt(
                    subject: lesson.subject.id,
                    concept: lesson.heroKey,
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
              headline,
              style: c.pageTitle.copyWith(fontSize: 26, height: 1.22),
            ),
          ),
          if (preview.situation case final situation?) ...[
            const SizedBox(height: 14),
            AyreText(situation, style: c.label),
          ],
          if (example != null) ...[
            const SizedBox(height: 16),
            // Reuse the lesson’s actual ledgers and paths. A revised lesson
            // must continue to use its own published figures.
            if (lesson.usesGuide &&
                (lesson.key == 'cost_drag' ||
                    lesson.key == 'candlesticks')) ...[
              LearnCanvas(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Worked example', style: c.kicker),
                    WorkedExample(
                      study: lesson.guide!.study,
                      topic: lesson.key,
                      embedded: true,
                    ),
                  ],
                ),
              ),
            ] else ...[
              Text('Worked example', style: c.kicker),
              const SizedBox(height: 6),
              AyreText(example, style: c.reading),
            ],
          ],
          if (summary != headline &&
              summary != example &&
              summary != preview.situation) ...[
            const SizedBox(height: 14),
            _Reveal(
              key: ValueKey((lesson.id, lesson.course.version)),
              summary: summary,
            ),
          ],
          const SizedBox(height: 12),
          AyreCard(
            radius: AppRadius.control,
            color: c.dark ? context.tokens.mastLearn.fill : c.accent,
            borderColor: c.dark ? context.tokens.featuredBorder : c.accent,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
            onTap: readLesson,
            child: Row(
              children: [
                AyreIcon(AyreGlyph.play, color: c.dark ? c.ink : c.onAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      AyreText(
                        done
                            ? 'Review lesson'
                            : step > 0
                            ? 'Resume lesson'
                            : 'Start lesson',
                        style: c.label.copyWith(color: c.dark ? c.ink : c.onAccent),
                      ),
                      AyreText(
                        [
                          if (!done && step > 0) 'Step $step of ${lesson.pages.length}',
                          if (lesson.number case final number?) 'Lesson $number',
                          '${lesson.minutes} min',
                        ].join(' · '),
                        style: c.meta.copyWith(
                          color: c.dark ? context.tokens.mastLearn.muted : c.onAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (cards > 0)
            LearnRow(
              title: 'Practise this lesson',
              subtitle: '$cards ${cards == 1 ? 'flashcard' : 'flashcards'}',
              leading: AyreIcon(AyreGlyph.refresh, color: c.forest),
              onTap: () => showLearnPage(context, PracticeScreen(topic: lesson.key)),
            ),
          if (widget.day == null)
            LearnRow(
              leading: AyreIcon(AyreGlyph.history, color: c.forest),
              title: 'Archive',
              subtitle: 'Revisit earlier questions',
              onTap: () => showLearnPage(context, _Archive(today: _today)),
            ),
          const SizedBox(height: 18),
          Text(_aboutExamples, style: c.meta),
        ],
      ),
    );
  }
}

const _aboutExamples =
    'The examples here are made up and only meant for learning. '
    'Any published research figures come with their dates in the lesson.';

class _Reveal extends StatefulWidget {
  const _Reveal({super.key, required this.summary});
  final String summary;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.controlChange;
    return Semantics(
      expanded: _expanded,
      button: true,
      child: Material(
        color: c.sage,
        borderRadius: AppShape.field,
        child: InkWell(
          onTap: () {
            setState(() => _expanded = !_expanded);
            if (_expanded) unawaited(LearningScope.of(context).markDay());
          },
          borderRadius: AppShape.field,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _expanded ? 'Hide takeaway' : 'Show takeaway',
                        style: c.label.copyWith(color: c.forest),
                      ),
                    ),
                    AnimatedRotation(
                      duration: duration,
                      curve: AppMotion.easeInOut,
                      turns: _expanded ? 0.5 : 0,
                      child: AyreIcon(AyreGlyph.down, color: c.forest),
                    ),
                  ],
                ),
                AppMotion.resize(
                  context,
                  alignment: Alignment.topLeft,
                  duration: AppMotion.controlChange,
                  curve: AppMotion.ease,
                  child: _expanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Semantics(
                            liveRegion: true,
                            child: AyreText(widget.summary, style: c.reading),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Archive extends StatelessWidget {
  const _Archive({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final gutter = AppSpace.gutterOf(context);
    return LearnPage(
      title: 'Archive',
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(
          gutter,
          12,
          gutter,
          12 + LearnPage.bottomInsetOf(context),
        ),
        itemCount: dailyConcepts.length - 1,
        itemBuilder: (context, index) {
          final day = DateTime(today.year, today.month, today.day - index - 1);
          final concept = conceptFor(day);
          final lesson = concept.lessonIn(library);
          if (lesson == null) return const SizedBox.shrink();
          return LearnRow(
            title: concept.titleFor(lesson),
            subtitle: '${formatDisplayDate(day)} · ${lesson.subject.title}',
            leading: SizedBox(
              width: 48,
              height: 48,
              child: LearnArt(
                subject: lesson.subject.id,
                concept: lesson.heroKey,
                compact: true,
              ),
            ),
            onTap: () => showLearnPage(context, DailyConceptScreen(day: day)),
          );
        },
      ),
    );
  }
}

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet();

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet>
    with WidgetsBindingObserver {
  TimeOfDay? _time;
  bool _loading = true;
  bool _busy = false;
  bool _cancelling = false;
  bool _failed = false;
  TimeOfDay? _attempted;
  int _request = 0;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) unawaited(_load());
  }

  Future<void> _load() async {
    final request = ++_request;
    final time = await PushService.instance.getDailyReminderTime();
    if (mounted && request == _request && !_busy) {
      setState(() {
        _time = time;
        _loading = false;
      });
    }
  }

  Future<void> _settings() async {
    try {
      if (await DeviceInfo.channel.invokeMethod<bool>(
            'openNotificationSettings',
          ) ==
          true) {
        return;
      }
    } catch (_) {
      // Some devices restrict access to system settings.
    }
    if (mounted) {
      setState(
        () => _message = 'Open your phone’s Settings to manage notifications, then retry saving.',
      );
    }
  }

  Future<void> _chooseTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 19, minute: 0),
    );
    if (mounted && time != null) await _save(time);
  }

  Future<void> _save(TimeOfDay? time) async {
    if (_busy) return;
    // Ignore any earlier schedule lookup that completes after this change.
    _request++;
    setState(() {
      _busy = true;
      _cancelling = time == null;
      _attempted = time;
      _message = null;
    });
    final saved = time == null
        ? await PushService.instance.cancelDailyReminder()
        : await PushService.instance.setDailyReminderTime(time);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = !saved;
      if (saved) _time = time;
      _message = switch ((saved, _cancelling)) {
        (true, true) => 'Daily lesson reminder turned off',
        (true, false) => 'Daily lesson reminder saved',
        (false, true) => 'Couldn’t turn off the reminder. Try again.',
        (false, false) => 'Couldn’t save the reminder. Check notification permissions and try again.',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final time = _time;
    final c = LearnColors.of(context);
    return AyreSheet(
      title: 'Daily lesson reminder',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AyreText(
            _loading
                ? 'Checking your reminder…'
                : time == null
                ? 'Off · Choose a reminder time on this device.'
                : 'On · Around ${time.format(context)} local time.',
            style: c.reading,
          ),
          const SizedBox(height: 16),
          AyreButton(
            label: time == null ? 'Set a reminder' : 'Change time',
            onPressed: _busy || _loading ? null : _chooseTime,
            busy: _busy && !_cancelling,
          ),
          if (time != null) ...[
            const SizedBox(height: AppSpace.s8),
            AyreButton(
              label: 'Turn off reminder',
              kind: AyreButtonKind.outline,
              busy: _busy && _cancelling,
              onPressed: _busy ? null : () => _save(null),
            ),
          ],
          if (_message case final message?) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: AyreText(
                message,
                style: _failed ? c.meta.copyWith(color: c.loss) : c.meta,
              ),
            ),
            if (_failed)
              Wrap(
                spacing: AppSpace.s8,
                children: [
                  TextButton(
                    onPressed: _busy ? null : () => _save(_attempted),
                    child: const Text('Retry'),
                  ),
                  if (!_cancelling)
                    TextButton(
                      onPressed: _busy ? null : _settings,
                      child: const Text('Open device settings'),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
