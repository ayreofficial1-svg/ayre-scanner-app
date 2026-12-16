import 'package:flutter/material.dart';

import '../screens/lesson_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_sheet.dart';
import 'learn_design.dart';
import 'learning_repository.dart';

enum LearnContext {
  recommendations('Understanding recommendations', {
    'levels':
        'See how the entry price, stop and exit price change the planned '
        'loss and possible gain.',
    'potential_return':
        'The percentage measures the distance to the exit price. '
        'It cannot tell you how likely that move is.',
    'rationale':
        'Find the reasons behind a recommendation and the assumptions '
        'it depends on.',
    'recommendation_card': 'Explore the details of a fictional recommendation.',
  }),
  reports('How to read this report', {
    'weekly_report_card':
        'The outcome shows which level the report records '
        'as reached. Returns and rupee amounts use the report’s assumptions.',
    'personal_results':
        'Different fills, quantities and costs can produce a '
        'different personal result.',
    'option_label':
        'On an options label, the month, strike and CE or PE '
        'describe the contract.',
  }),
  registration('How to verify a registration', {
    'verify_registration':
        'Compare the name, registration number, category '
        'and contact information with SEBI’s official register.',
  }),
  updates('Understanding research alerts', {
    'exit_updates':
        'An update records a change to a recommendation. An exit '
        'update closes it in the research record.',
    'potential_return':
        'The percentage on a recommendation measures the '
        'distance from entry to the published exit price.',
  });

  const LearnContext(this.title, this.topics);

  final String title;
  final Map<String, String> topics;
}

/// A card has one direct lesson link. The separate section help still lets
/// readers browse related lessons. The lesson uses fictional data only.
class CardLessonLink extends StatelessWidget {
  const CardLessonLink.recommendation({super.key})
    : _lessonKey = 'recommendation_card';
  const CardLessonLink.report({super.key}) : _lessonKey = 'weekly_report_card';

  final String _lessonKey;

  @override
  Widget build(BuildContext context) {
    final lesson = LearningScope.maybeOf(context)?.find(_lessonKey);
    if (lesson == null) return const SizedBox.shrink();

    final t = context.tokens;
    void open() => showLearnPage(context, LessonScreen(lesson: lesson));
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        container: true,
        button: true,
        label: 'What is this? Open the lesson “${lesson.title}”',
        onTap: open,
        excludeSemantics: true,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            backgroundColor: t.accentSoft,
            foregroundColor: t.textPrimary,
            textStyle: AppTypo.chip(t),
            minimumSize: const Size(AppSpace.minTarget, 36),
            tapTargetSize: MaterialTapTargetSize.padded,
            shape: const StadiumBorder(),
          ),
          icon: AyreIcon(AyreGlyph.learn, size: 16, color: t.accentInk),
          label: const Text('What is this?'),
          onPressed: open,
        ),
      ),
    );
  }
}

/// One entry point for a whole group of results, even on long lists.
class ContextualLearning extends StatelessWidget {
  const ContextualLearning(this.topic, {super.key, this.iconOnly = false});

  final LearnContext topic;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.maybeOf(context);
    if (library == null) return const SizedBox.shrink();

    void open() {
      showAyreSheet<void>(
        context: context,
        builder: (sheetContext) => AyreSheet(
          title: topic.title,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in topic.topics.entries)
                if (library.find(item.key) case final lesson?)
                  LearnRow(
                    title: lesson.title,
                    subtitle: item.value,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      if (!context.mounted) return;
                      showLearnPage(context, LessonScreen(lesson: lesson));
                    },
                  ),
            ],
          ),
        ),
      );
    }

    const size = Size.square(AppSpace.minTarget);
    final ink = context.tokens.foregroundMuted;
    final icon = AyreIcon(AyreGlyph.about, size: 18, color: ink);
    if (iconOnly) {
      return IconButton(
        tooltip: topic.title,
        style: IconButton.styleFrom(minimumSize: size, foregroundColor: ink),
        onPressed: open,
        icon: icon,
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        style: TextButton.styleFrom(
          minimumSize: size,
          foregroundColor: ink,
          padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
        ),
        onPressed: open,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: AppSpace.xs),
            Flexible(
              child: Text(
                topic.title,
                style: AppTypo.bodyStrong(context.tokens, color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
