import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/daily_concepts.dart';
import 'package:ayre_scanner/features/learning/illustrations/learn_art.dart';
import 'package:ayre_scanner/features/learning/library/learning_library.dart';
import 'package:ayre_scanner/features/learning/models/lesson_models.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart'
    show AyreBusyIndicator;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'question_panel.dart';

int _day() {
  final now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}

typedef _Card = ({String id, Lesson lesson, LessonQuestion question});

Iterable<_Card> _cards(Lesson lesson) sync* {
  for (final (i, question) in lesson.questions.indexed) {
    yield (
      id: '${lesson.id}/${lesson.usesGuideQuestions ? "guide" : lesson.course.version}/$i',
      lesson: lesson,
      question: question,
    );
  }
}

String _count(int n) => '$n ${n == 1 ? "card" : "cards"}';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key, this.topic, this.afterCheck = false});

  final String? topic;
  final bool afterCheck;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    if (!library.hydrated) {
      return const LearnPage(
        title: 'Flashcards',
        child: Center(
          child: AyreBusyIndicator(semanticsLabel: 'Loading flashcards'),
        ),
      );
    }

    // A lesson link goes straight to its questions. Never silently replace
    // an unavailable lesson with the mixed daily session.
    if (topic case final key?) {
      final lesson = library.find(key);
      if (lesson == null || lesson.questions.isEmpty) {
        return LearnPage(
          title: 'Flashcards',
          child: LearnList(
            children: [
              Text(
                'This lesson has no flashcards available.',
                style: c.reading,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: LearnNextButton(
                  label: 'Go back',
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      }
      final cards = _cards(lesson).toList();
      // The first card also appears in the lesson. Rotate only the display
      // order, preserving each card's original ID and review history.
      if (afterCheck && cards.length > 1) cards.add(cards.removeAt(0));
      return _PracticeDeck(
        key: ValueKey((library.reader, lesson.id, lesson.course.version)),
        cards: cards,
        fromTopic: true,
      );
    }

    final due = library.progress.reviews;
    final today = _day();
    final focus = library.find(conceptFor(DateTime.now()).topic);
    final all = library.articles.expand(_cards).toList();
    final scheduled =
        all.where((card) => (due[card.id]?.due ?? today + 1) <= today).toList()
          ..sort((a, b) => due[a.id]!.due.compareTo(due[b.id]!.due));
    final session = [
      ...scheduled,
      for (final card in all)
        if (card.lesson == focus && !due.containsKey(card.id)) card,
      for (final card in all)
        if (card.lesson != focus &&
            library.explored(card.lesson) &&
            !due.containsKey(card.id))
          card,
    ].take(8).toList();
    void start(Iterable<_Card> cards) {
      showLearnPage(context, _PracticeDeck(cards: cards.toList()));
    }

    return LearnPage(
      title: 'Flashcards',
      child: LearnList(
        children: [
          AyreCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (session.isNotEmpty) ...[
                  AyreText(
                    'Today’s practice · ${_count(session.length)}',
                    style: c.sectionTitle,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Choose an answer or tap Show answer to see the reasoning.',
                    style: c.reading,
                  ),
                  if (scheduled.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    AyreText(
                      scheduled.length == 1
                          ? '1 card due for review'
                          : '${scheduled.length} cards due · Oldest first',
                      style: c.meta,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: LearnNextButton(
                      label: 'Start practice',
                      onPressed: () => start(session),
                    ),
                  ),
                ] else
                  Text(
                    'You’re up to date. Choose a lesson to practise again.',
                    style: c.label,
                  ),
              ],
            ),
          ),
          if (focus != null && focus.questions.isNotEmpty) ...[
            const LearnHeading('Today’s concept'),
            LessonPracticeRow(lesson: focus, onTap: () => start(_cards(focus))),
          ],
          const LearnHeading('Browse by path'),
          for (final subject in library.collections)
            if (library.inSubject(subject).any((l) => l.questions.isNotEmpty))
              LearnDisclosure(
                title: subject.title,
                child: Column(
                  children: [
                    for (final lesson in library.inSubject(subject))
                      if (lesson.questions.isNotEmpty)
                        LessonPracticeRow(
                          lesson: lesson,
                          onTap: () => start(_cards(lesson)),
                        ),
                  ],
                ),
              ),
          const SizedBox(height: 20),
          Text(
            library.reader == null
                ? 'Sign in to keep a review schedule on this device.'
                : 'Reviews are scheduled on this device. Cards return less often as you answer them correctly.',
            style: c.meta,
          ),
        ],
      ),
    );
  }
}

class LessonPracticeRow extends StatelessWidget {
  const LessonPracticeRow({
    super.key,
    required this.lesson,
    required this.onTap,
  });
  final Lesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LearnRow(
    title: lesson.title,
    leading: SizedBox(
      width: 52,
      height: 45,
      child: LearnArt(
        subject: lesson.subject.id,
        concept: lesson.heroKey,
        compact: true,
      ),
    ),
    subtitle: _count(lesson.questions.length),
    onTap: onTap,
  );
}

class _PracticeDeck extends StatefulWidget {
  const _PracticeDeck({super.key, required this.cards, this.fromTopic = false});

  final List<_Card> cards;
  final bool fromTopic;

  @override
  State<_PracticeDeck> createState() => _PracticeDeckState();
}

class _PracticeDeckState extends State<_PracticeDeck>
    with SingleTickerProviderStateMixin {
  // A catalogue refresh during practice must not replace a question while
  // its answer is visible or change the order of the remaining cards.
  late List<_Card> _session = widget.cards;
  final _retry = <_Card>[];
  int _index = 0;
  QuestionResponse? _response;
  bool _tomorrow = false;
  bool _saving = false;
  final _unsaved = <String, ({String reader, int day, bool familiar})>{};
  bool _failedHere = false;

  // The keyed list resets scrolling between questions. Keep the motion
  // outside it so recycling a row never replays the last card change.
  AnimationController? _turn;
  bool _motion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    if (!_motion) _settle();
  }

  void _showCard() {
    if (!_motion || _index >= _session.length) return;
    final turn = _turn ??= AnimationController(
      vsync: this,
      duration: AppMotion.controlChange,
    );
    turn.forward(from: 0);
  }

  void _settle() {
    if (_turn?.isAnimating == true) _turn!.value = 1;
  }

  @override
  void dispose() {
    _turn?.dispose();
    super.dispose();
  }

  Future<void> _advance({bool skipSave = false}) async {
    final response = _response;
    if (_saving || response == null || _index >= _session.length) return;
    final library = LearningScope.of(context);
    final item = _session[_index];
    final right = response.choice == item.question.answer;
    final reader = library.reader;
    if (reader != null && !skipSave) {
      setState(() => _saving = true);
      final day = _day();
      final familiar = right && !_tomorrow;
      try {
        await library.review(item.id, day, familiar: familiar);
        _unsaved.remove(item.id);
      } catch (_) {
        if (!mounted) return;
        _unsaved[item.id] = (reader: reader, day: day, familiar: familiar);
        setState(() {
          _saving = false;
          _failedHere = true;
        });
        return;
      }
      if (!mounted) return;
    }
    setState(() {
      if (!right || _tomorrow) _retry.add(item);
      _failedHere = false;
      _response = null;
      _tomorrow = false;
      _saving = false;
      _index++;
    });
    _showCard();
    if (_index == _session.length && _unsaved.isEmpty) {
      AppHaptics.success(context);
    }
  }

  Future<void> _retryDates() async {
    if (_saving) return;
    final library = LearningScope.of(context);
    setState(() => _saving = true);
    for (final entry in _unsaved.entries.toList()) {
      final review = entry.value;
      if (!mounted || library.reader != review.reader) break;
      try {
        await library.review(entry.key, review.day, familiar: review.familiar);
        _unsaved.remove(entry.key);
      } catch (_) {
        // Retain only unresolved cards, independently of incorrect answers.
      }
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (_unsaved.isEmpty) AppHaptics.success(context);
  }

  Widget _retrySaving() => AyreButton(
    label: 'Retry saving',
    busy: _saving,
    kind: AyreButtonKind.outline,
    onPressed: _failedHere ? _advance : _retryDates,
  );

  void _repeat() {
    setState(() {
      _session = _retry.toList();
      _retry.clear();
      _index = 0;
    });
    _showCard();
  }

  Widget _summary(BuildContext context) {
    final c = LearnColors.of(context);
    final lessons = {for (final card in _retry) card.lesson};
    return LearnPage(
      title: 'Practice complete',
      child: LearnList(
        children: [
          Semantics(
            liveRegion: true,
            child: AyreText(
              '${_count(_session.length)} reviewed',
              style: c.sectionTitle,
            ),
          ),
          if (_unsaved.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s13),
            LearnFieldError(
              'Review dates still unsaved for ${_count(_unsaved.length)}.',
            ),
            const SizedBox(height: AppSpace.s8),
            _retrySaving(),
          ],
          if (_retry.isNotEmpty) ...[
            const SizedBox(height: 10),
            AyreText('${_count(_retry.length)} to revisit', style: c.reading),
          ],
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              if (_retry.isNotEmpty)
                TextButton(
                  onPressed: _saving ? null : _repeat,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(88, 38),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  child: const Text('Try again'),
                ),
              LearnNextButton(
                label: widget.fromTopic ? 'Done' : 'Back to flashcards',
                onPressed: _saving ? null : () => Navigator.pop(context),
              ),
            ],
          ),
          if (!widget.fromTopic && lessons.isNotEmpty) ...[
            const LearnHeading('Review in context'),
            for (final lesson in lessons)
              LessonRow(lesson: lesson, showSubject: true),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_index >= _session.length) return _summary(context);
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final item = _session[_index];
    final right = _response?.choice == item.question.answer;
    final delay = library.reviewDelay(item.id, _day(), familiar: right);
    final index = _index;
    final total = _session.length;
    final position = 'Card ${index + 1} of $total';
    final turn = _turn ?? kAlwaysCompleteAnimation;
    return LearnPage(
      title: 'Flashcards',
      child: LearnList(
        key: ValueKey(item.id),
        children: [
          Semantics(
            liveRegion: true,
            child: AyreText(position, style: c.kicker),
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: AnimatedBuilder(
              animation: turn,
              builder: (_, _) {
                final step = index == 0
                    ? 1.0
                    : AppMotion.ease.transform(turn.value);
                return LinearProgressIndicator(
                  value: (index + step) / total,
                  color: c.progress,
                  backgroundColor: c.raised,
                  borderRadius: BorderRadius.circular(4),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          if (item.lesson.usesGuide &&
              (item.lesson.key == 'sebi_derivatives' ||
                  item.lesson.key == 'sebi_behaviour'))
            Text('Historical research · SEBI', style: c.kicker),
          AyreText(item.lesson.title, style: c.meta),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: turn,
            builder: (_, child) {
              final progress = AppMotion.ease.transform(turn.value);
              return Transform.translate(
                offset: Offset(0, AppMotion.entranceRise * (1 - progress)),
                child: child,
              );
            },
            child: QuestionPanel(
              question: item.question,
              response: _response,
              onAnswer: (answer) {
                _settle();
                setState(() => _response = answer);
              },
            ),
          ),
          if (_response != null) ...[
            Divider(height: 28, color: c.line),
            if (library.reader != null)
              if (delay > 1) ...[
                Text('Next review', style: c.label),
                const SizedBox(height: 8),
                AyreSegmented<bool>(
                  compact: true,
                  segments: [
                    const AyreSegment(value: true, label: 'Tomorrow'),
                    AyreSegment(value: false, label: 'In $delay days'),
                  ],
                  value: _tomorrow,
                  onChanged: _saving || _failedHere
                      ? null
                      : (value) => setState(() => _tomorrow = value),
                ),
              ] else
                Row(
                  children: [
                    AyreIcon(AyreGlyph.history, size: 18, color: c.muted),
                    const SizedBox(width: AppSpace.s8),
                    Expanded(
                      child: Text('Next review tomorrow', style: c.meta),
                    ),
                  ],
                ),
            const SizedBox(height: 10),
            if (_failedHere) ...[
              const LearnFieldError(
                'Couldn’t save this card’s review date. You can retry here or at the end of practice.',
              ),
              const SizedBox(height: AppSpace.s8),
              _retrySaving(),
              TextButton(
                onPressed: _saving ? null : () => _advance(skipSave: true),
                child: const Text('Continue without saving'),
              ),
            ] else
              AyreButton(
                label: _index == _session.length - 1
                    ? 'Finish practice'
                    : 'Next',
                glyph: _index == _session.length - 1
                    ? AyreGlyph.check
                    : AyreGlyph.forward,
                busy: _saving,
                onPressed: _saving ? null : _advance,
              ),
          ],
          if (!widget.fromTopic || _response != null) ...[
            const SizedBox(height: 12),
            LearnRow(
              title: 'Open lesson',
              leading: AyreIcon(AyreGlyph.learn, color: c.forest),
              divider: false,
              onTap: () => openLesson(
                context,
                item.lesson,
                resume: !library.explored(item.lesson),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
