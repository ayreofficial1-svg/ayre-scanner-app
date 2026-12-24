import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_icons.dart';
import 'learn_design.dart';
import 'lesson_models.dart';

/// A null response means the question is open. A response with no choice
/// means the reader asked for the answer without attempting the question.
typedef QuestionResponse = ({int? choice});

/// The same choices and explanation appear in the reader and in flashcards.
/// Only the flashcard session is responsible for scheduling another review.
class QuestionPanel extends StatefulWidget {
  const QuestionPanel({
    super.key,
    required this.question,
    required this.response,
    required this.onAnswer,
    this.onRetry,
  });

  final LessonQuestion question;
  final QuestionResponse? response;
  final ValueChanged<QuestionResponse> onAnswer;
  final VoidCallback? onRetry;

  @override
  State<QuestionPanel> createState() => _QuestionPanelState();
}

class _QuestionPanelState extends State<QuestionPanel> {
  final _answer = GlobalKey();
  bool _answeredHere = false;

  @override
  void didUpdateWidget(QuestionPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.response != null || widget.response == null) return;
    _answeredHere = true;
    // With enlarged type the final option can be a full screen below the
    // prompt. Keep the feedback in view when it replaces the options.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final anchor = _answer.currentContext;
      final box = anchor?.findRenderObject();
      if (anchor == null || box == null || !box.attached) return;
      Scrollable.maybeOf(anchor, axis: Axis.vertical)?.position.ensureVisible(
        box,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        duration: MediaQuery.disableAnimationsOf(anchor)
            ? Duration.zero
            : AppMotion.controlChange,
        curve: AppMotion.ease,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final q = widget.question;
    final choice = widget.response?.choice;
    final right = choice == q.answer;
    final outcome = choice == null
        ? 'Answer'
        : right
        ? 'Correct'
        : 'Correct answer';
    return LearnCanvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Semantics(
            header: true,
            child: AyreText(plainLessonText(q.prompt), style: c.label),
          ),
          if (widget.response == null) ...[
            for (final (i, option) in q.options.indexed)
              FilledButton(
                style: FilledButton.styleFrom(
                  foregroundColor: c.ink,
                  backgroundColor: c.track,
                  minimumSize: const Size(48, 48),
                  alignment: AlignmentDirectional.centerStart,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: AppShape.field),
                ).copyWith(side: c.optionFocus()),
                onPressed: () => widget.onAnswer((choice: i)),
                child: Row(
                  children: [
                    Text(
                      String.fromCharCode(65 + i),
                      style: c.label.copyWith(color: c.forest),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AyreText(plainLessonText(option), style: c.reading),
                    ),
                  ],
                ),
              ),
            TextButton(
              onPressed: () => widget.onAnswer((choice: null)),
              child: const Text('Show answer'),
            ),
          ] else ...[
            Semantics(
              key: _answer,
              container: true,
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  if (choice != null && !right)
                    AyreText(
                      'Your answer · ${plainLessonText(q.options[choice])}',
                      style: c.meta,
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(
                          begin: _answeredHere ? .75 : 1,
                          end: 1,
                        ),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : AppMotion.buttonPress,
                        curve: AppMotion.ease,
                        builder: (_, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: AyreIcon(
                          right ? AyreGlyph.check : AyreGlyph.insights,
                          color: c.forest,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AyreText(
                          '$outcome · ${plainLessonText(q.options[q.answer])}',
                          style: c.label.copyWith(color: c.forest),
                        ),
                      ),
                    ],
                  ),
                  AyreText(plainLessonText(q.explanation), style: c.reading),
                ],
              ),
            ),
            if (widget.onRetry != null)
              TextButton(
                onPressed: widget.onRetry,
                child: const Text('Try again'),
              ),
          ],
        ],
      ),
    );
  }
}
