import 'package:flutter/material.dart';

import '../services/market_models.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import 'lesson_models.dart';

class LessonQuiz extends StatefulWidget {
  const LessonQuiz({super.key, required this.course});

  final Course course;

  @override
  State<LessonQuiz> createState() => _LessonQuizState();
}

class _LessonQuizState extends State<LessonQuiz> {
  final _questionTop = GlobalKey();
  late List<LessonQuestion> _questions;
  late bool _isReview;
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _checked = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  @override
  void didUpdateWidget(covariant LessonQuiz oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.course != widget.course) _loadQuestions();
  }

  void _loadQuestions() {
    final course = widget.course;
    final published = course.questions
        .where(
          (question) =>
              question.options.length >= 2 &&
              question.answer >= 0 &&
              question.answer < question.options.length,
        )
        .take(5)
        .toList();
    _isReview = published.length < 3;
    _questions = [
      ...published,
      if (_isReview) ..._reviewQuestions(course.title).take(3 - published.length),
    ];
    _reset();
  }

  void _reset() {
    _index = 0;
    _score = 0;
    _selected = null;
    _checked = false;
    _finished = false;
  }

  void _check() {
    if (_selected == null || _checked) return;
    setState(() {
      _checked = true;
      if (_selected == _questions[_index].answer) _score++;
    });
  }

  void _next() {
    if (!_checked) return;
    setState(() {
      if (_index + 1 == _questions.length) {
        _finished = true;
      } else {
        _index++;
        _selected = null;
        _checked = false;
      }
    });
    _revealQuestion();
  }

  void _revealQuestion() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _questionTop.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.fast,
      );
    });
  }

  void _restart() {
    setState(_reset);
    _revealQuestion();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final question = _questions[_index];
    final correct = _selected == question.answer;
    final total = _questions.length;
    return InkPanel(
      key: _questionTop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              _isReview ? 'Lesson review' : 'Lesson quiz',
              style: AppTypo.sectionTitle(t),
            ),
          ),
          if (_isReview) ...[
            const SizedBox(height: AppSpace.xxs),
            Text(
              'This quiz includes general questions about how to review a lesson.',
              style: AppTypo.body(t),
            ),
          ],
          const SizedBox(height: AppSpace.s13),
          if (_finished) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                'You answered $_score of $total correctly.',
                style: AppTypo.bodyStrong(t),
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            AyreButton(label: 'Try again', onPressed: _restart),
          ] else ...[
            Semantics(
              liveRegion: true,
              child: Text('Question ${_index + 1} of $total', style: AppTypo.meta(t)),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(question.prompt, style: AppTypo.reading(t)),
            const SizedBox(height: AppSpace.s13),
            for (final (i, option) in question.options.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpace.xxs),
              Semantics(
                selected: _selected == i,
                child: AyreButton(
                  label: option,
                  kind: _selected == i
                      ? AyreButtonKind.primary
                      : AyreButtonKind.outline,
                  onPressed: _checked ? null : () => setState(() => _selected = i),
                ),
              ),
            ],
            const SizedBox(height: AppSpace.s13),
            if (_checked) ...[
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      correct
                          ? 'That’s right'
                          : 'Correct answer · ${question.options[question.answer]}',
                      style: AppTypo.bodyStrong(t),
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    Text(question.explanation, style: AppTypo.reading(t)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: _index + 1 == total ? 'See score' : 'Next question',
                onPressed: _next,
              ),
            ] else
              AyreButton(
                label: 'Check answer',
                onPressed: _selected == null ? null : _check,
              ),
          ],
        ],
      ),
    );
  }
}

List<LessonQuestion> _reviewQuestions(String title) => [
  LessonQuestion(
    'After reading “$title”, how can you check that the main idea made sense?',
    const [
      'Copy the title into a note.',
      'Explain the main idea in your own words.',
      'Skip the idea that felt hardest.',
    ],
    1,
    'A simple explanation helps you notice which parts you understand and which parts need another look.',
  ),
  const LessonQuestion(
    'What is useful to do if a word or idea in a lesson is unclear?',
    [
      'Look up the term and reread the sentence.',
      'Assume it matches a familiar word.',
      'Memorise the sentence without understanding it.',
    ],
    0,
    'Reading the definition in context can make the rest of the explanation easier to follow.',
  ),
  const LessonQuestion(
    'What helps you remember a lesson later?',
    [
      'Read the title as fast as possible.',
      'Remember the layout of the page.',
      'Write down a takeaway and a question to revisit.',
    ],
    2,
    'A takeaway records what you learned. A question gives you somewhere to start when you review.',
  ),
];
