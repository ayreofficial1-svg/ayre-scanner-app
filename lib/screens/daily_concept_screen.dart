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
import 'learning_library.dart';

extension on DailyConcept {
  Lesson lessonIn(LearningRepository library) => library.find('guide/$topic')!;

  String titleFor(Lesson lesson) => lesson.revised ? lesson.title : headline;
}

class DailyConceptHero extends StatelessWidget {
  const DailyConceptHero({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final concept = conceptFor(day);
    final lesson = concept.lessonIn(LearningScope.of(context));
    return Material(
      color: colors.sage,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: () => showLearnPage(
          context,
          DailyConceptScreen(
            day: DateUtils.isSameDay(day, DateTime.now()) ? null : day,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 520 &&
                  constraints.maxWidth >= MediaQuery.textScalerOf(context).scale(16) * 32;
              final headline = Text(
                concept.titleFor(lesson),
                style: colors.title(wide ? 32 : 29),
              );
              final art = _ConceptArt(lesson);
              final link = Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Explore the concept', style: colors.label),
                  Icon(Icons.arrow_forward, size: 20, color: colors.forest),
                ],
              );
              final content = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Today’s concept · 1 min read', style: colors.meta),
                  const SizedBox(height: 10),
                  headline,
                  if (!wide) ...[
                    const SizedBox(height: 12),
                    art,
                  ],
                  const SizedBox(height: 16),
                  link,
                ],
              );
              if (!wide) return content;
              return Row(
                children: [
                  Expanded(flex: 6, child: content),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: art),
                ],
              );
            },
          ),
        ),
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
          child: LearnArt(subject: lesson.subject.id, concept: lesson.key),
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
    final localDate = MaterialLocalizations.of(context).formatMediumDate(date);
    final headline = concept.titleFor(lesson);
    final example = lesson.revised ? null : concept.example;
    final explanation = lesson.course.body.split('\n').first;
    final summary = lesson.summary;
    return LearnPage(
      title: 'Daily concept',
      actions: [
        if (PushService.instance.dailyReminderAvailable)
          IconButton(
            tooltip: 'Daily reminder',
            icon: const Icon(Icons.notifications_none_outlined),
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
              color: c.sage,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _ConceptArt(lesson),
            ),
          ),
          if (example != null) ...[
            const SizedBox(height: 16),
            Text('Illustrative example', style: c.meta),
            const SizedBox(height: 5),
            Text(example, style: c.reading),
          ] else if (explanation.isNotEmpty && explanation != summary) ...[
            const SizedBox(height: 16),
            Text(explanation, style: c.reading),
          ],
          if (summary != headline) ...[
            const SizedBox(height: 14),
            _Reveal(
              key: ValueKey(concept.topic),
              summary: summary,
              label: lesson.revised ? 'Read the idea' : 'Reveal the takeaway',
            ),
          ],
          const SizedBox(height: 12),
          LearnRow(
            title: lesson.title == headline ? 'Explore further' : lesson.title,
            subtitle: 'Full lesson · ${lesson.minutes} min',
            onTap: () => openLesson(context, lesson),
          ),
          if (widget.day == null)
            LearnRow(
              leading: Icon(Icons.history, color: c.forest),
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
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(_expanded ? 'The idea' : widget.label, style: c.label),
                    ),
                    AnimatedRotation(
                      duration: duration,
                      turns: _expanded ? 0.5 : 0,
                      child: Icon(Icons.expand_more, color: c.forest),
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
          return LearnRow(
            title: concept.titleFor(lesson),
            subtitle: '${dates.formatMediumDate(day)} · ${lesson.subject.title}',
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
