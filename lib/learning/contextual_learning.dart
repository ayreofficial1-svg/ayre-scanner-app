import 'package:flutter/material.dart';

import '../screens/lesson_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/recommendation_theme.dart' show RecommendationTheme;
import 'learn_design.dart';
import 'learning_repository.dart';

enum LearnContext {
  recommendations(
    'Understanding recommendations',
    'The analyst suggests an entry range, a target and a stop-loss level. Reading the card won’t place an order.',
    'recommendation_card',
    related: {
      'levels': 'Here you can see how your entry price, your stop and your exit price decide how much you plan to lose and how much you could possibly gain.',
      'potential_return': "The percentage shows how far away the exit price is. It doesn't tell you how likely it is that the price will actually get there.",
      'rationale': 'Find out the reasons behind a recommendation, and the assumptions it depends on.',
    },
  ),
  reports(
    'How to read this report',
    "The outcome tells you which level the report records as reached. The returns and rupee amounts are worked out using the report's own assumptions.",
    'weekly_report_card',
    related: {
      'personal_results': "Your own result can be different, because your fills (the prices your orders actually got executed at), your quantities and your costs may not match the report's.",
      'option_label': 'On an options label, the month, the strike (the price the option is set at) and CE or PE (call or put) together describe which contract it is.',
    },
  ),
  registration(
    'How to verify a registration',
    "Check the name, registration number, category and contact details against SEBI's official register, and see whether they match.",
    'verify_registration',
  ),
  updates(
    'Understanding research alerts',
    'An update records a change made to a recommendation. An exit update closes the recommendation in the research record.',
    'exit_updates',
    related: {
      'potential_return': 'The percentage on a recommendation shows the distance from the entry price to the published exit price.',
    },
  );

  const LearnContext(this.title, this.summary, this.key, {this.related = const {}});
  final String title;
  final String summary;
  final String key;

  // Keep the extra explanations beside their lesson links, outside quick help.
  final Map<String, String> related;
}

// Match Home actions and reserve the board's positive ink for price gains.
Color _guideInk(BuildContext context, LearnContext topic, LearnColors colors) =>
    topic == LearnContext.recommendations && RecommendationTheme.isNight(context)
        ? context.tokens.accentInk
        : colors.forest;

class CardLessonLink extends StatelessWidget {
  const CardLessonLink.recommendation({super.key})
    : topic = LearnContext.recommendations;
  const CardLessonLink.report({super.key}) : topic = LearnContext.reports;
  final LearnContext topic;

  @override
  Widget build(BuildContext context) {
    if (LearningScope.maybeOf(context)?.find(topic.key) == null) {
      return const SizedBox.shrink();
    }
    final c = LearnColors.of(context);
    final ink = _guideInk(context, topic, c);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          backgroundColor: c.sage,
          foregroundColor: ink,
          textStyle: c.label.copyWith(fontSize: 14),
          minimumSize: const Size(48, 40),
          tapTargetSize: MaterialTapTargetSize.padded,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          shape: const StadiumBorder(),
        ),
        icon: AyreIcon(AyreGlyph.about, size: 18, color: ink),
        label: const Text('What is this?'),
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
    final ink = _guideInk(context, topic, c);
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
            Flexible(child: Text(topic.title, style: c.label.copyWith(color: ink, fontSize: 15))),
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
