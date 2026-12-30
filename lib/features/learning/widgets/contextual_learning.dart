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
  const CardLessonLink.recommendation({super.key, this.compact = false})
    : topic = LearnContext.recommendations,
      sourceLabel = null;
  const CardLessonLink.report({
    super.key,
    this.sourceLabel,
    this.compact = false,
  }) : topic = LearnContext.reports;
  final String? sourceLabel;
  final bool compact;
  final LearnContext topic;

  @override
  Widget build(BuildContext context) {
    final label = topic == LearnContext.reports
        ? topic.title
        : 'How to read this';
    void open() => showLearnGuide(context, topic, sourceLabel: sourceLabel);
    if (compact) {
      // Keep the guide available beside a heading even when the full
      // learning repository has not loaded yet.
      final t = context.tokens;
      return TextButton.icon(
        onPressed: open,
        style: TextButton.styleFrom(
          minimumSize: const Size.square(AppSpace.minTarget),
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
          foregroundColor: t.link,
        ),
        icon: AyreIcon(AyreGlyph.about, size: 17, color: t.link),
        label: Text(
          label,
          style: AppTypo.fieldLabel(t, color: t.link).copyWith(
            decoration: TextDecoration.underline,
            decorationColor: t.link,
          ),
        ),
      );
    }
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
        label: Text(label),
        onPressed: open,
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

void showLearnGuide(
  BuildContext context,
  LearnContext topic, {
  String? sourceLabel,
}) {
  final lesson = LearningScope.maybeOf(context)?.find(topic.key);
  showSectionInfo(
    context: context,
    title: topic.title,
    message: topic == LearnContext.recommendations && lesson != null
        ? '${topic.summary}\n\nPractise with a different, fictional example in Learn.'
        : topic.summary,
    actionLabel: topic == LearnContext.recommendations
        ? 'Practise in Learn'
        : 'Learn more',
    strongTerms: topic == LearnContext.recommendations
        ? const ['Entry', 'target', 'stop loss']
        : const [],
    onLearnMore: lesson == null
        ? null
        : () => openLearnLesson(
            context,
            lesson,
            lab: lesson.hasLab,
            sourceLabel: sourceLabel,
          ),
  );
}

/// Open a lesson in its own tab. Standalone Learn views may have just one
/// navigator, in which case the current route stack is already the right one.
void openLearnLesson(
  BuildContext context,
  Lesson lesson, {
  bool lab = false,
  String? sourceLabel,
}) {
  final page = LessonScreen(lesson: lesson, lab: lab, sourceLabel: sourceLabel);
  final open = LearningScope.navigatorOf(context);
  if (open != null) {
    open(page);
  } else {
    showLearnPage(context, page);
  }
}
