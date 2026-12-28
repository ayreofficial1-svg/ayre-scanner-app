import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/learning/catalog/learning_catalog.dart';
import 'package:ayre_scanner/features/learning/practice/practice_questions.dart';

import 'lesson_models.dart';

part 'lesson_pages.dart';

class Lesson {
  Lesson(this.course, this.subject, {this.guide});

  final Course course;
  final LearningSubject subject;
  final Guide? guide;

  late final String id = course.learningKey;
  String get key => guide?.key ?? id;
  int? get number => guide?.number;
  String get title => course.title;
  late final List<LessonPage> pages = lessonPages(this);

  int pageIndex(String? id) {
    if (id == null) return -1;
    final index = pages.indexWhere((page) => page.id == id);
    if (index >= 0) return index;
    if (!usesGuide) {
      if (id == 'takeaway') return pages.length - 1;
      if (course.pages.isNotEmpty) return -1;
      return switch (id) {
        'opening' || 'idea' => 0,
        'pitfall' => pages.indexWhere(
          (page) => page.blocks.any((b) => b.kind == BlockKind.pitfall),
        ),
        _ => -1,
      };
    }
    // Old bookmarks and links may predate the combined sections.
    return switch (id) {
      'opening' || 'idea' || 'example' => 0,
      'pitfall' => pages.indexWhere((page) => page.id == 'play'),
      _ => -1,
    };
  }

  String get heroKey =>
      course.heroKey ??
      course.pages.firstOrNull?.heroKey ??
      course.pages.firstOrNull?.blocks.firstOrNull?.art ??
      key;
  // Only advertise a simulator that can actually be opened in this story.
  late final LessonPage? labPage = pages
      .where(
        (page) => page.blocks.any(
          (block) =>
              block.kind == BlockKind.lab &&
              supportedLabs.contains(block.widgetKey),
        ),
      )
      .firstOrNull;
  bool get hasLab => labPage != null;
  bool get usesGuide => guide != null && !revised;
  bool get opensWithLab =>
      usesGuide && guide!.opensWithLab && course.widgetKey == key;
  bool get usesGuideQuestions => usesGuide && course.questions.isEmpty;
  List<LessonQuestion> get questions => usesGuideQuestions
      ? practiceQuestions[key] ?? const []
      : course.questions;
  bool get interactive => hasLab || usesGuide || questions.isNotEmpty;
  // A check follows the teaching, including any worked example or activity.
  // Published lessons can use their own IDs for the final step.
  LessonPage? get recallPage => questions.isEmpty ? null : pages.last;

  bool get isTool => guide != null && toolKeys.contains(key);
  bool get revised =>
      guide != null &&
      (course.body != guide!.explanation ||
          course.blocks.isNotEmpty ||
          course.pages.isNotEmpty);

  late final String summary = plainLessonText(_summary());

  String _summary() {
    if (usesGuide) return guide!.takeaway;
    for (final page in course.pages.reversed) {
      for (final block in page.blocks) {
        if (block.kind == BlockKind.takeaway && block.body.isNotEmpty) {
          return block.body;
        }
      }
      if (page.id == 'takeaway') {
        for (final block in page.blocks) {
          if (block.kind == BlockKind.paragraph && block.body.isNotEmpty) {
            return block.body;
          }
        }
      }
    }
    // A body or old blocks may still be present on a revised step-based
    // article. Do not use those to summarise a different edition.
    for (final page in course.pages) {
      for (final block in page.blocks) {
        if (block.kind == BlockKind.idea && block.body.isNotEmpty) {
          return block.body;
        }
      }
    }
    for (final page in course.pages.reversed) {
      for (final block in page.blocks.reversed) {
        if (block.body.isNotEmpty && block.kind != BlockKind.reference) {
          return block.body.split('\n').first;
        }
      }
    }
    for (final block in course.blocks) {
      if (block.kind == BlockKind.takeaway && block.body.isNotEmpty) {
        return block.body;
      }
    }
    if (course.body.isNotEmpty) return course.body.split('\n').first;
    for (final block in course.blocks) {
      if (block.body.isNotEmpty) return block.body;
    }
    return title;
  }

  /// Use the same effective pages as the player, including published steps.
  /// Never borrow a worked amount from a superseded bundled example.
  late final ({String? situation, String? example}) dailyPreview = _preview();

  ({String? situation, String? example}) _preview() {
    if (usesGuide) {
      return (
        situation: plainLessonText(guide!.hook),
        example: plainLessonText(guide!.example),
      );
    }
    String? situation;
    String? example;
    String? opening;
    String? amount;
    for (final page in pages) {
      for (final block in page.blocks) {
        if (block.body.isEmpty ||
            block.kind == BlockKind.reference ||
            block.kind == BlockKind.formula ||
            block.kind == BlockKind.takeaway) {
          continue;
        }
        final line = plainLessonText(block.body.split('\n').first);
        if (line == title || line == summary) continue;
        if (block.kind == BlockKind.hook || page.id == 'opening') {
          situation ??= line;
        }
        if (block.kind == BlockKind.example || page.id == 'example') {
          example ??= line;
        }
        if (line.contains('₹')) amount ??= line;
        opening ??= line;
      }
    }
    situation ??= opening;
    example ??= amount;
    if (example == situation) {
      if (situation == opening && opening == amount) {
        situation = null;
      } else {
        example = null;
      }
    }
    return (situation: situation, example: example);
  }

  String get metadata => [
    '$minutes min',
    subject.level,
    if (interactive) 'Interactive',
  ].join(' · ');

  late final int minutes = course.minutes ?? _readingTime();

  int _readingTime() {
    final words = [
      if (usesGuide && pages.first.id == 'play') ...[
        if (guide!.scene case final scene?) scene.$1,
        ...guide!.study.text,
      ],
      if (usesGuide) guide!.prediction,
      for (final page in pages)
        for (final block in page.blocks)
          if (block.kind != BlockKind.formula &&
              block.kind != BlockKind.reference)
            block.body,
    ].join(' ').trim().split(RegExp(r'\s+')).length;
    // Estimate active reading at 155 words/minute, plus time to try the
    // illustration or simulator. Collapsed reference material is optional.
    final seconds =
        words * 60 / 155 +
        (hasLab || isTool
            ? 105
            : interactive
            ? 40
            : 0);
    return (seconds / 60).ceil().clamp(1, 60);
  }

  late final String searchText = [
    title,
    if (number != null) 'lesson $number',
    key,
    subject.title,
    ...subject.aliases,
    course.category,
    ...course.keywords,
    if (interactive) 'interactive',
    if (hasLab) 'lab simulator',
    if (usesGuide) ...[
      guide!.hook,
      guide!.example,
      if (pages.first.id == 'play') ...guide!.study.text,
      if (guide!.scene case final scene?) scene.$1,
      plainLessonText(guide!.prediction),
      plainLessonText(guide!.activity),
    ],
    for (final question in questions) question.prompt,
    for (final page in pages) ...[
      page.label,
      ?page.simple,
      ?page.deeper,
      for (final block in page.blocks) plainLessonText(block.body),
    ],
  ].join(' ').toLowerCase();

  static LearningSubject subjectFor(Course course) {
    final category = course.category.trim().toLowerCase();
    return subjects.firstWhere(
      (s) => [
        s.id,
        s.title,
        ...s.aliases,
      ].any((name) => name.toLowerCase() == category),
      orElse: () => subjects.last,
    );
  }
}
