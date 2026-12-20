import 'dart:async';

import 'package:flutter/material.dart';

import '../learning/contextual_learning.dart';
import '../learning/daily_concepts.dart';
import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_repository.dart';
import '../services/push_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_sheet.dart';
import '../widgets/ayre_charts.dart';
import '../widgets/ayre_icons.dart';
import 'learning_library.dart';
import 'practice_screen.dart';

extension on DailyConcept {
  Lesson? lessonIn(LearningRepository library) => library.find('guide/$topic');

  String titleFor(Lesson lesson) => lesson.revised ? lesson.title : headline;
}

class DailyConceptHero extends StatelessWidget {
  const DailyConceptHero({super.key, required this.day, this.suggestion});

  final DateTime day;
  final Lesson? suggestion;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final concept = conceptFor(day);
    final daily = concept.lessonIn(library);
    final next = suggestion;
    if (daily == null && next == null) return const SizedBox.shrink();
    final resume = next != null && library.resume?.id == next.id;
    final step = next == null ? 0 : library.stepOf(next);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (daily != null)
          AyreCard(
            color: c.tint(daily.subject.id),
            borderColor: c.chapterInk(daily.subject.id).withValues(alpha: .22),
            padding: const EdgeInsets.all(18),
            onTap: () => showLearnPage(
              context,
              DailyConceptScreen(
                day: DateUtils.isSameDay(day, DateTime.now()) ? null : day,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final accent = c.chapterInk(daily.subject.id);
                final room = bounds.maxWidth >=
                    MediaQuery.textScalerOf(context).scale(16) * 17;
                final question = Text(
                  concept.titleFor(daily),
                  style: c.title(24),
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Today’s concept  ·  1 min',
                      style: c.kicker.copyWith(color: accent),
                    ),
                    const SizedBox(height: 10),
                    if (room)
                      Row(
                        children: [
                          Expanded(child: question),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: bounds.maxWidth * .32,
                            height: 94,
                            child: LearnArt(
                              subject: daily.subject.id,
                              concept: daily.heroKey,
                              compact: true,
                            ),
                          ),
                        ],
                      )
                    else
                      question,
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Explore today’s concept',
                            style: c.label.copyWith(fontSize: 15, color: accent),
                          ),
                        ),
                        AyreIcon(AyreGlyph.forward, color: accent, size: 18),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        if (next != null && (resume || next.id != daily?.id))
          LearnRow(
            title: resume
                ? 'Continue lesson  ·  Step ${step == 0 ? 1 : step} of ${next.pages.length}'
                : library.progress.completed.isEmpty
                ? 'Start here'
                : 'Up next',
            subtitle: next.title,
            leading: ProgressRing(
              value: library.fractionOf(next),
              size: 40,
              thickness: 3,
              showPercent: false,
              label: AyreIcon(
                resume ? AyreGlyph.play : AyreGlyph.learn,
                color: c.forest,
                size: 18,
              ),
            ),
            onTap: () => openLesson(context, next, resume: true),
          ),
      ],
    );
  }
}

class _ConceptArt extends StatelessWidget {
  const _ConceptArt(this.lesson);

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: AspectRatio(
          aspectRatio: 1.9,
          child: LearnArt(subject: lesson.subject.id, concept: lesson.heroKey),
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
    final localDate = MaterialLocalizations.of(context).formatMediumDate(date);
    final headline = concept.titleFor(lesson);
    final preview = lesson.dailyPreview;
    final example = preview.example;
    final summary = lesson.summary;
    return LearnPage(
      title: widget.day == null ? 'Today’s concept' : 'Past concept',
      actions: [
        IconButton(
          tooltip: 'About daily concepts',
          icon: AyreIcon(AyreGlyph.about, color: c.forest),
            onPressed: () => showSectionInfo(
            context: context,
              title: 'Daily concept',
              message: 'Read the example, then reveal the takeaway. The full lesson walks you through each step.',
              onLearnMore: () => openLearnLesson(context, lesson),
          ),
        ),
        if (PushService.instance.dailyReminderAvailable)
          IconButton(
            tooltip: 'Daily reminder',
            icon: const AyreIcon(AyreGlyph.bell),
            onPressed: () => showAyreSheet<void>(
              context: context,
              builder: (_) => const _ReminderSheet(),
            ),
          ),
      ],
      child: LearnList(
        key: ValueKey(date),
        children: [
          const SizedBox(height: 10),
          Text(
            '$localDate  ·  ${lesson.subject.title}',
            style: c.kicker.copyWith(color: c.chapterInk(lesson.subject.id)),
          ),
          const SizedBox(height: 12),
          Semantics(header: true, child: Text(headline, style: c.title())),
          const SizedBox(height: 18),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.tint(lesson.subject.id),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(height: 132, child: _ConceptArt(lesson)),
            ),
          ),
          if (preview.situation case final situation?) ...[
            const SizedBox(height: 14),
            Text(situation, style: c.label),
          ],
          if (example != null) ...[
            const SizedBox(height: 16),
            LearnCanvas(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    example.contains(RegExp(r'\d')) ? 'In numbers' : 'Example',
                    style: c.kicker,
                  ),
                  const SizedBox(height: 6),
                  Text(example, style: c.reading),
                  if (example.contains(RegExp(r'\d'))) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Follow the amounts from start to finish. Which number made the biggest difference?',
                      style: c.meta,
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (summary != headline) ...[
            const SizedBox(height: 14),
            _Reveal(
              key: ValueKey((lesson.id, lesson.course.version)),
              summary: summary,
              label: 'Reveal the takeaway',
            ),
          ],
          const SizedBox(height: 12),
          LearnRow(
            title: lesson.title == headline ? 'Open the full lesson' : lesson.title,
            subtitle: [
              if (lesson.number != null) 'Lesson ${lesson.number}',
              lesson.metadata,
            ].join('  ·  '),
            onTap: () =>
                openLesson(context, lesson, resume: !library.explored(lesson)),
          ),
          if (lesson.questions.isNotEmpty)
            LearnRow(
              title: 'Practise this concept',
              subtitle: 'Optional flashcards and reviews that come back on a schedule.',
              leading: AyreIcon(AyreGlyph.refresh, color: c.forest),
              onTap: () =>
                  showLearnPage(context, PracticeScreen(topic: lesson.key)),
            ),
          if (widget.day == null)
            LearnRow(
              leading: AyreIcon(AyreGlyph.history, color: c.forest),
              title: 'Past concepts',
              subtitle: 'Revisit a question you’ve seen before. Try answering it from memory before you look at the example.',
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
  const _Reveal({super.key, required this.label, required this.summary});

  final String label;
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
        : const Duration(milliseconds: 160);
    return Semantics(
      expanded: _expanded,
      button: true,
      child: Material(
        color: c.sage,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () {
            setState(() => _expanded = !_expanded);
            if (_expanded) unawaited(LearningScope.of(context).markDay());
          },
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _expanded ? 'The idea' : widget.label,
                        style: c.label.copyWith(color: c.forest),
                      ),
                    ),
                    AnimatedRotation(
                      duration: duration,
                      turns: _expanded ? 0.5 : 0,
                      child: AyreIcon(AyreGlyph.down, color: c.forest),
                    ),
                  ],
                ),
                AnimatedSize(
                  alignment: Alignment.topLeft,
                  duration: duration,
                  child: _expanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(widget.summary, style: c.reading),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'What’s the one idea you’d want to remember tomorrow?',
                            style: c.meta,
                          ),
                        ),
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
    final dates = MaterialLocalizations.of(context);
    return LearnPage(
      title: 'Past concepts',
      child: ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpace.gutterOf(context),
          vertical: 12,
        ),
        itemCount: dailyConcepts.length - 1,
        itemBuilder: (context, index) {
          final day = DateTime(today.year, today.month, today.day - index - 1);
          final concept = conceptFor(day);
          final lesson = concept.lessonIn(library);
          if (lesson == null) return const SizedBox.shrink();
          return LearnRow(
            title: concept.titleFor(lesson),
            subtitle:
                '${dates.formatMediumDate(day)} · ${lesson.subject.title}',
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
    final time = await PushService.instance.getDailyReminderTime();
    if (mounted && !_busy) {
      setState(() {
        _time = time;
        _loading = false;
      });
    }
  }

  Future<void> _chooseTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 19, minute: 0),
    );
    if (!mounted || time == null || _busy) return;
    setState(() => _busy = true);
    final saved = await PushService.instance.setDailyReminderTime(time);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (saved) _time = time;
      _message = saved
          ? 'Daily reminder saved.'
          : 'Could not save the reminder. Check notification permissions and try again.';
    });
  }

  Future<void> _cancel() async {
    if (_busy) return;
    setState(() => _busy = true);
    final cancelled = await PushService.instance.cancelDailyReminder();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (cancelled) _time = null;
      _message = cancelled
          ? 'Daily reminder turned off.'
          : 'Could not turn off the reminder. Try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final time = _time;
    final c = LearnColors.of(context);
    return AyreSheet(
      title: 'Daily reminder',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _loading
                ? 'Checking your reminder…'
                : time == null
                ? 'Pick a time to receive a reminder on this device.'
                : 'Scheduled around ${time.format(context)} local time.',
            style: c.reading,
          ),
          const SizedBox(height: 16),
          AyreButton(
            label: time == null ? 'Set a reminder' : 'Change time',
            onPressed: _busy || _loading ? null : _chooseTime,
            busy: _busy,
          ),
          if (time != null)
            AyreButton(
              label: 'Turn off reminder',
              kind: AyreButtonKind.outline,
              onPressed: _busy ? null : _cancel,
            ),
          if (_message case final message?) ...[
            const SizedBox(height: 8),
            Semantics(liveRegion: true, child: Text(message, style: c.meta)),
          ],
        ],
      ),
    );
  }
}
