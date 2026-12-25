import 'package:flutter/material.dart';

import '../screens/lesson_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import 'learn_design.dart';
import 'learning_repository.dart';

enum LearnContext {
  recommendations(
    'Understanding recommendations',
    'Entry is the starting price.\n\n'
    'The target is where the analyst hopes the price will go.\n\n'
    'A stop loss is a plan to exit if it falls. The actual sale price can differ.',
    'recommendation_card',
    related: {
      'levels': 'Compare planned loss and gain',
      'potential_return': 'Distance to the target',
      'rationale': 'Reasons and assumptions',
    },
  ),
  reports(
    'How to read this report',
    'The outcome shows whether the analyst reported a target or stop loss hit. '
        'An unclassified outcome means a return is available without that label.\n\n'
        'The percentage shows the change from entry. The rupee amount shows '
        'the gain or loss per share before costs.\n\n'
        'Unavailable means the report didn’t supply that detail. The week ending '
        'date isn’t necessarily the date the stock was sold.',
    'weekly_report_card',
    related: {
      'personal_results': "Compare prices, sizes and costs",
      'option_label': 'Read an options contract',
    },
  ),
  registration(
    'How to verify a registration',
    'Compare the name, registration number, category and contact details '
    'with SEBI’s official register.',
    'verify_registration',
  ),
  updates(
    'Understanding recommendation alerts',
    'An exit update means the analyst has closed the recommendation. '
    'If you own the shares, you decide whether to exit (sell).',
    'exit_updates',
    related: {
      'potential_return': 'From entry to target',
    },
  );

  const LearnContext(this.title, this.summary, this.key, {this.related = const {}});
  final String title;
  final String summary;
  final String key;

  // Keep the extra explanations beside their lesson links, outside quick help.
  final Map<String, String> related;
}

class CardLessonLink extends StatelessWidget {
  const CardLessonLink.recommendation({super.key})
    : topic = LearnContext.recommendations;
  const CardLessonLink.report({super.key}) : topic = LearnContext.reports;
  final LearnContext topic;

  @override
  Widget build(BuildContext context) {
    if (topic != LearnContext.reports &&
        LearningScope.maybeOf(context)?.find(topic.key) == null) {
      return const SizedBox.shrink();
    }
    final c = LearnColors.of(context);
    final ink = c.link;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        style:
            TextButton.styleFrom(
              backgroundColor: c.dark ? c.ink.withValues(alpha: .08) : c.sage,
              foregroundColor: ink,
              textStyle: c.label,
              minimumSize: const Size.square(48),
              tapTargetSize: MaterialTapTargetSize.padded,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: const RoundedRectangleBorder(borderRadius: AppShape.field),
            ).copyWith(
              side: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.focused)) {
                  return BorderSide(color: c.focusRing, width: 2);
                }
                return c.dark ? BorderSide(color: c.line) : null;
              }),
            ),
        icon: AyreIcon(AyreGlyph.about, size: 18, color: ink),
        label: Text(
          topic == LearnContext.reports
              ? 'How to read this report'
              : 'How to read this',
          style: c.linkLabel,
        ),
        onPressed: () => showLearnGuide(context, topic),
      ),
    );
  }
}

class ContextualLearning extends StatelessWidget {
  const ContextualLearning(this.topic, {super.key, this.iconOnly = false});

  final LearnContext topic;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    if (LearningScope.maybeOf(context) == null) return const SizedBox.shrink();
    final c = LearnColors.of(context);
    final ink = iconOnly ? c.forest : c.link;
    void open() => showLearnGuide(context, topic);
    final icon = AyreIcon(AyreGlyph.about, size: 20, color: ink);
    if (iconOnly) {
      return IconButton(
        tooltip: topic.title,
        style: IconButton.styleFrom(minimumSize: const Size.square(48)),
        onPressed: open,
        icon: icon,
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: open,
        style: TextButton.styleFrom(
          minimumSize: const Size.square(48),
          padding: const EdgeInsets.symmetric(vertical: 8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 8),
            Flexible(child: Text(topic.title, style: c.linkLabel)),
          ],
        ),
      ),
    );
  }
}

void showLearnGuide(BuildContext context, LearnContext topic) {
  final lesson = LearningScope.maybeOf(context)?.find(topic.key);
  showSectionInfo(
    context: context,
    title: topic.title,
    message: topic.summary,
    strongTerms: topic == LearnContext.recommendations
        ? const ['Entry', 'target', 'stop loss']
        : const [],
    onLearnMore: lesson == null
        ? null
        : () => openLearnLesson(context, lesson, lab: lesson.hasLab),
  );
}

/// Open a lesson in its own tab. Standalone Learn views may have just one
/// navigator, in which case the current route stack is already the right one.
void openLearnLesson(BuildContext context, Lesson lesson, {bool lab = false}) {
  final page = LessonScreen(lesson: lesson, lab: lab);
  final open = LearningScope.navigatorOf(context);
  if (open != null) {
    open(page);
  } else {
    showLearnPage(context, page);
  }
}
