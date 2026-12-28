import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/lessons/lesson_screen.dart';
import 'package:ayre_scanner/features/learning/models/learn_context.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'learn_design.dart';

export 'package:ayre_scanner/features/learning/models/learn_context.dart';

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
              textStyle: c.label.copyWith(decoration: TextDecoration.none),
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
          topic == LearnContext.reports ? topic.title : 'How to read this',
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
