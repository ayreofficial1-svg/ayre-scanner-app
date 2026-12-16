import 'dart:async';

import 'package:flutter/material.dart';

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
    final step = next == null ? 0 : library.stepOf(next);
    final resume = next != null && library.resume?.id == next.id;
    final hero = resume ? next : daily ?? next;
    if (hero == null) return const SizedBox.shrink();
    void today() => showLearnPage(
      context,
      DailyConceptScreen(
        day: DateUtils.isSameDay(day, DateTime.now()) ? null : day,
      ),
    );
    final fullLesson = resume || daily == null;
    final title = fullLesson ? hero.title : concept.titleFor(hero);
    return AyreCard(
      featured: true,
      notch: true,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () =>
                fullLesson ? openLesson(context, hero, resume: true) : today(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resume
                      ? 'Continue  ·  Step ${step == 0 ? 1 : step} of ${hero.pages.length}'
                      : fullLesson
                      ? 'Up next'
                      : 'Today’s concept  ·  1 min',
                  style: c.meta,
                ),
                const SizedBox(height: 10),
                Text(title, style: c.title(25)),
                if (fullLesson) ...[
                  const SizedBox(height: 6),
                  Text(hero.metadata, style: c.meta),
                ],
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  height: 148,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.tint(hero.subject.id),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: _ConceptArt(hero),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (resume) ...[
                      ProgressRing(
                        value: library.fractionOf(hero),
                        size: 36,
                        thickness: 4,
                        showPercent: false,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(
                        resume
                            ? 'Continue lesson'
                            : fullLesson
                            ? 'Open lesson'
                            : 'Explore today’s concept',
                        style: c.label,
                      ),
                    ),
                    AyreIcon(AyreGlyph.forward, color: c.forest, size: 18),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          if (resume && daily != null)
            LearnRow(
              title: 'Today’s concept',
              subtitle: concept.titleFor(daily),
              onTap: today,
            )
          else if (next != null && daily != null)
            LearnRow(
              title: library.progress.completed.isEmpty
                  ? 'Start here'
                  : 'Up next',
              subtitle: '${next.title}\n${next.metadata}',
              leading: ProgressRing(
                value: library.fractionOf(next),
                size: 38,
                thickness: 3,
                showPercent: false,
                label: AyreIcon(AyreGlyph.learn, color: c.forest, size: 18),
              ),
              onTap: () => openLesson(context, next, resume: true),
            ),
        ],
      ),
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
      title: 'Daily concept',
      actions: [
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
          Text('$localDate · ${lesson.subject.title}', style: c.meta),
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
              child: _ConceptArt(lesson),
            ),
          ),
          if (preview.situation case final situation?) ...[
            const SizedBox(height: 14),
            Text(situation, style: c.label),
          ],
          if (example != null) ...[
            const SizedBox(height: 16),
            Text(
              example.contains(RegExp(r'\d')) ? 'In numbers' : 'Example',
              style: c.meta,
            ),
            const SizedBox(height: 5),
            Text(example, style: c.reading),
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
            title: lesson.title == headline ? 'Explore further' : lesson.title,
            subtitle: 'Full lesson · ${lesson.metadata}',
            onTap: () =>
                openLesson(context, lesson, resume: !library.explored(lesson)),
          ),
          if (lesson.questions.isNotEmpty)
            LearnRow(
              title: 'Practise this concept',
              subtitle: 'Optional flashcards and scheduled reviews',
              leading: AyreIcon(AyreGlyph.refresh, color: c.forest),
              onTap: () =>
                  showLearnPage(context, PracticeScreen(topic: lesson.key)),
            ),
          Text(
            'Fictional examples for learning only. Published research figures are dated in the lesson.',
            style: c.meta,
          ),
          if (widget.day == null)
            LearnRow(
              leading: AyreIcon(AyreGlyph.history, color: c.forest),
              title: 'Past concepts',
              onTap: () => showLearnPage(context, _Archive(today: _today)),
            ),
        ],
      ),
    );
  }
}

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
        color: c.surface,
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
                        style: c.label,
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
