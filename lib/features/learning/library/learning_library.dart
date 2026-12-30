import 'dart:async' show Timer, unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/catalog/learning_catalog.dart';
import 'package:ayre_scanner/features/learning/glossary/learning_glossary.dart';
import 'package:ayre_scanner/features/learning/illustrations/learn_art.dart';
import 'package:ayre_scanner/features/learning/labs/behavior_labs.dart';
import 'package:ayre_scanner/features/learning/lessons/lesson_screen.dart';
import 'package:ayre_scanner/features/learning/models/lesson_models.dart'
    show LessonPage;
import 'package:ayre_scanner/features/learning/practice/practice_screen.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/components/ayre_charts.dart'
    show ProgressRing;
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart'
    show AyreBusyIndicator;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

part 'learning_search.dart';
part 'subject_screen.dart';
part 'browse_lessons.dart';
part 'saved_library.dart';

void openLesson(
  BuildContext context,
  Lesson lesson, {
  bool resume = false,
  bool lab = false,
  String? initialStep,
}) {
  final path = context.findAncestorWidgetOfExactType<SubjectScreen>();
  showLearnPage(
    context,
    LessonScreen(
      lesson: lesson,
      resume: resume,
      lab: lab,
      initialStep: initialStep,
      fromPath: path?.subject.id == lesson.subject.id,
    ),
  );
}

String _pathAction(LearningRepository library, Lesson lesson) {
  if (library.stepOf(lesson) > 0) return 'Resume lesson';
  final started = library.inSubject(lesson.subject).any(library.explored);
  return started ? 'Next lesson' : 'Start lesson';
}

/// Courses and each path offer a single entry with the same reading position.
class LessonEntryCard extends StatelessWidget {
  const LessonEntryCard({
    super.key,
    required this.lesson,
    this.showSubject = false,
  });

  final Lesson lesson;
  final bool showSubject;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final step = library.stepOf(lesson);
    final action = _pathAction(library, lesson);
    final details = [
      if (showSubject) lesson.subject.title,
      if (lesson.number case final n?) 'Lesson $n',
      '${lesson.minutes} min',
    ].join(' · ');
    return AyreCard(
      radius: AppRadius.control,
      color: c.dark ? context.tokens.mastLearn.fill : c.accent,
      borderColor: c.dark ? context.tokens.featuredBorder : c.accent,
      padding: const EdgeInsets.all(16),
      onTap: () => openLesson(context, lesson, resume: true),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AyreText(
                  step > 0
                      ? 'Resume · ${lesson.pages[step - 1].label}'
                      : action,
                  style: c.kicker.copyWith(color: c.dark ? c.ink : c.onAccent),
                ),
                const SizedBox(height: 6),
                AyreText(
                  lesson.title,
                  style: c.sectionTitle.copyWith(
                    color: c.dark ? c.ink : c.onAccent,
                  ),
                ),
                const SizedBox(height: 6),
                AyreText(
                  details,
                  style: c.meta.copyWith(
                    color: c.dark ? context.tokens.mastLearn.muted : c.onAccent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: c.surface,
                shape: BoxShape.circle,
              ),
              child: ProgressRing(
                value: library.fractionOf(lesson),
                size: 40,
                thickness: 3,
                label: AyreIcon(AyreGlyph.play, color: c.forest, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// A guide's illustrated experiment is interactive even when it doesn't
// use a simulator. Published lessons must supply an actual supported lab.
LessonPage? _activityFor(Lesson lesson) {
  if (lesson.isTool) return null;
  if (!lesson.usesGuide) return lesson.labPage;
  return lesson.pages.where((page) => page.id == 'play').firstOrNull;
}

class LessonRow extends StatelessWidget {
  const LessonRow({
    super.key,
    required this.lesson,
    this.showSubject = false,
    this.resume = false,
    this.lab = false,
    this.note,
  });

  final Lesson lesson;
  final bool showSubject;
  final bool resume;
  final bool lab;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final explored = library.explored(lesson);
    final step = library.stepOf(lesson);
    final activity = lab ? _activityFor(lesson) : null;
    final metadata = [
      if (activity != null)
        'Opens step ${lesson.pages.indexOf(activity) + 1} of ${lesson.pages.length}'
      else if (explored)
        'Complete'
      else if (step > 0)
        'Step $step of ${lesson.pages.length}',
      if (lesson.number case final number?)
        'Lesson $number'
      else if (showSubject)
        'Lesson',
      if (showSubject) lesson.subject.title,
      if (activity == null) '${lesson.minutes} min',
    ].join(' · ');
    return LearnRow(
      title: activity != null && lesson.usesGuide
          ? activity.label
          : lesson.title,
      subtitle: note == null ? metadata : textPreview(note!, words: 24),
      leading: MediaQuery.textScalerOf(context).scale(16) > 20
          ? null
          : Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: c.tint(lesson.subject.id),
                borderRadius: AppShape.field,
              ),
              child: LearnArt(
                subject: lesson.subject.id,
                concept: lesson.heroKey,
                compact: true,
              ),
            ),
      trailing: library.progress.bookmarks.contains(lesson.id)
          ? AyreIcon(
              AyreGlyph.bookmark,
              filled: true,
              size: 20,
              color: c.forest,
              semanticLabel: 'Saved',
            )
          : null,
      onTap: () => openLesson(
        context,
        lesson,
        initialStep: activity?.id,
        resume: activity == null && (resume || (step > 0 && !explored)),
      ),
    );
  }
}
