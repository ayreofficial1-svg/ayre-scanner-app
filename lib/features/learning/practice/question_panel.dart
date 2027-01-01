import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/labs/lab_widgets.dart';
import 'package:ayre_scanner/features/learning/models/lesson_models.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart'
    show AyreFeedbackIcon;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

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
        alignment: .12,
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
    Widget answerTile(int option, {required bool correct}) {
      final answer = plainLessonText(q.options[option]);
      final ink = correct ? c.forest : c.ink;
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: correct ? c.sage : c.raised,
          borderRadius: AppShape.field,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Row(
              children: [
                AyreFeedbackIcon(
                  animate: _answeredHere && correct,
                  child: AyreIcon(
                    correct ? AyreGlyph.check : AyreGlyph.close,
                    color: ink,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    correct
                        ? '$outcome · ${String.fromCharCode(65 + option)}'
                        : 'Your answer · Incorrect',
                    style: c.meta.copyWith(color: ink, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            AyreText(
              answer,
              style: c.label.copyWith(color: ink, fontSize: answer.length < 9 ? 22 : 16),
            ),
          ],
        ),
      );
    }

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
                      child: AyreText(
                        plainLessonText(option),
                        style: c.reading,
                      ),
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
                    LayoutBuilder(
                      builder: (context, bounds) {
                        final sideBySide =
                            bounds.maxWidth >= MediaQuery.textScalerOf(context).scale(16) * 19 &&
                            q.options[choice].length < 16 && q.options[q.answer].length < 16;
                        final chosen = answerTile(choice, correct: false);
                        final solution = answerTile(q.answer, correct: true);
                        if (!sideBySide) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [chosen, solution],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: chosen),
                            const SizedBox(width: 8),
                            Expanded(child: solution),
                          ],
                        );
                      },
                    )
                  else
                    answerTile(q.answer, correct: true),
                  const SizedBox(height: 4),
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
