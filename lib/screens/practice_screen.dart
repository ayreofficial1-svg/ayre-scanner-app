import 'dart:async';

import 'package:flutter/material.dart';

import '../learning/daily_concepts.dart';
import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_repository.dart';
import '../learning/lesson_models.dart';
import '../learning/swipe_stack.dart';
import '../theme/app_text.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import 'learning_library.dart';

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

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key, this.topic});
  final String? topic;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final due = library.progress.reviews;
    final today = _day();
    final focus = library.find(topic ?? conceptFor(DateTime.now()).topic);
    final all = library.articles.expand(_cards).toList();
    final scheduled =
        all.where((card) => (due[card.id]?.due ?? today + 1) <= today).toList()
          ..sort((a, b) => due[a.id]!.due.compareTo(due[b.id]!.due));
    final fresh = [
      for (final card in all)
        if (card.lesson == focus && !due.containsKey(card.id)) card,
      for (final card in all)
        if (card.lesson != focus &&
            library.explored(card.lesson) &&
            !due.containsKey(card.id))
          card,
    ];
    final session = topic != null && focus != null && focus.questions.isNotEmpty
        ? _cards(focus).toList()
        : [...scheduled, ...fresh].take(8).toList();
    void start(Iterable<_Card> cards) {
      if (cards.isNotEmpty) {
        showLearnPage(context, _PracticeDeck(cards: cards.toList()));
      }
    }

    return LearnPage(
      title: 'Practice',
      child: LearnList(
        children: [
          AyreCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (topic != null && focus != null) ...[
                  Text('From this lesson', style: c.kicker),
                  const SizedBox(height: 6),
                  AyreText(focus.title, style: c.sectionTitle),
                ] else
                  Text('Review one concept at a time', style: c.sectionTitle),
                const SizedBox(height: 10),
                Text(
                  'Take one question at a time. Choose an answer or turn the card over to read the explanation. There’s no score. If a concept feels familiar, you’ll see it less often. If you’re unsure, you can review it tomorrow.',
                  style: c.reading,
                ),
                const SizedBox(height: 18),
                if (session.isNotEmpty)
                  AyreButton(
                    label: 'Start · ${session.length} ${session.length == 1 ? "card" : "cards"}',
                    glyph: AyreGlyph.play,
                    onPressed: () => start(session),
                  )
                else
                  Text(
                    'You’re up to date. Choose any path to practise more.',
                    style: c.label,
                  ),
                if (topic == null && scheduled.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  AyreText(
                    scheduled.length == 1
                        ? '1 due for review. You’ll see it first.'
                        : '${scheduled.length} due for review. You’ll see these first.',
                    style: c.meta,
                  ),
                ],
              ],
            ),
          ),
          if (topic == null && focus != null && _cards(focus).isNotEmpty) ...[
            const LearnHeading('Today’s concept'),
            LessonPracticeRow(lesson: focus, onTap: () => start(_cards(focus))),
          ],
          const LearnHeading('Browse by path'),
          for (final subject in library.collections)
            if (library.inSubject(subject).expand(_cards).isNotEmpty)
              LearnDisclosure(
                title: subject.title,
                child: Column(
                  children: [
                    for (final lesson in library.inSubject(subject))
                      if (_cards(lesson).isNotEmpty)
                        LessonPracticeRow(
                          lesson: lesson,
                          onTap: () => start(_cards(lesson)),
                        ),
                  ],
                ),
              ),
          const SizedBox(height: 20),
          Text('Review reminders', style: c.label),
          const SizedBox(height: 6),
          Text(
            'Your review schedule stays on this device. Practice uses made-up examples and real past events, which are labelled.',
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
    subtitle:
        '${lesson.questions.length} ${lesson.questions.length == 1 ? "card" : "cards"} · ${lesson.minutes} min',
    onTap: onTap,
  );
}

class _PracticeDeck extends StatefulWidget {
  const _PracticeDeck({required this.cards});
  final List<_Card> cards;
  @override
  State<_PracticeDeck> createState() => _PracticeDeckState();
}

class _PracticeDeckState extends State<_PracticeDeck> {
  int _index = 0;
  int? _choice;
  bool _open = false;
  final _revisit = <String, Lesson>{};

  void _turn([int? choice]) {
    if (_open) return;
    setState(() {
      _choice = choice;
      _open = true;
    });
  }

  void _advance(bool familiar) {
    if (!_open || _index >= widget.cards.length) return;
    final library = LearningScope.of(context);
    final item = widget.cards[_index];
    if (!familiar) _revisit[item.lesson.id] = item.lesson;
    unawaited(
      library.review(item.id, _day(), familiar: familiar).catchError((
        Object _,
      ) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Couldn’t save this review schedule.'),
            ),
          );
        }
      }),
    );
    setState(() {
      _open = false;
      _choice = null;
      _index++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    if (_index == widget.cards.length) {
      return LearnPage(
        title: 'Practice',
        child: LearnList(
          children: [
            const SizedBox(height: 32),
            Entrance(
              child: AyreIcon(AyreGlyph.check, color: c.forest, size: 48),
            ),
            const SizedBox(height: 18),
            Text('After a session', style: c.sectionTitle),
            const SizedBox(height: 12),
            Text(
              'This is a good place to pause. You can revisit the lesson behind a tricky question or come back for another short review later.',
              style: c.reading,
            ),
            if (_revisit.isNotEmpty) ...[
              const LearnHeading('Review tomorrow'),
              for (final lesson in _revisit.values)
                LessonRow(lesson: lesson, showSubject: true),
            ],
            const SizedBox(height: 20),
            AyreButton(
              label: 'Back to practice',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    }
    final item = widget.cards[_index];
    final q = item.question;
    return LearnPage(
      title: 'Card ${_index + 1} of ${widget.cards.length}',
      child: LearnList(
        key: ValueKey(item.id),
        children: [
          LinearProgressIndicator(
            value: (_index + 1) / widget.cards.length,
            color: c.progress,
            backgroundColor: c.raised,
            semanticsLabel: 'Card ${_index + 1} of ${widget.cards.length}',
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 14),
          AyreText(item.lesson.title, style: c.meta),
          const SizedBox(height: 14),
          SwipeStack(
            key: ValueKey((item.id, _open)),
            onPrevious: _open ? () => _advance(false) : () => _turn(),
            onNext: _open ? () => _advance(true) : () => _turn(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                if (!_open && MediaQuery.textScalerOf(context).scale(16) < 21)
                  SizedBox(
                    height: 80,
                    child: LearnArt(
                      subject: item.lesson.subject.id,
                      concept: item.lesson.heroKey,
                      compact: true,
                    ),
                  ),
                AyreText(q.prompt, style: c.sectionTitle),
                if (!_open) ...[
                  for (final (i, option) in q.options.indexed)
                    LearnRow(
                      title: option,
                      leading: CircleAvatar(
                        radius: MediaQuery.textScalerOf(context).scale(16) / 2 + 9,
                        backgroundColor: c.tint(item.lesson.subject.id),
                        foregroundColor: c.chapterInk(item.lesson.subject.id),
                        child: Text(String.fromCharCode(65 + i)),
                      ),
                      onTap: () => _turn(i),
                    ),
                  TextButton(
                    onPressed: () => _turn(),
                    child: const Text('Reveal the answer'),
                  ),
                ] else
                  Entrance(
                    child: Semantics(
                      liveRegion: true,
                      child: LearnCanvas(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 10,
                          children: [
                            if (_choice != null && _choice != q.answer)
                              AyreText(
                                'You picked “${q.options[_choice!]}”',
                                style: c.meta,
                              ),
                            Text('Answer ${String.fromCharCode(65 + q.answer)}', style: c.kicker),
                            AyreText(q.options[q.answer], style: c.label),
                            AyreText(q.explanation, style: c.reading),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_open) ...[
            const SizedBox(height: 14),
            AyreButton(label: 'I know this', onPressed: () => _advance(true)),
            TextButton(
              onPressed: () => _advance(false),
              child: const Text('Review tomorrow'),
            ),
            Text(
              'Swipe left for “I know this” or right to review tomorrow.',
              style: c.meta,
            ),
          ] else
            Text('Swipe to turn the card over.', style: c.meta),
          const SizedBox(height: 12),
          LearnRow(
            title: 'See in lesson',
            onTap: () => openLesson(context, item.lesson),
          ),
        ],
      ),
    );
  }
}
