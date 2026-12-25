import 'lesson_models.dart';
import 'learning_repository.dart';

/// Author new online content as ordered steps (LessonPage). The guide
/// template and the two legacy article layouts are input adapters only.
/// Navigation, progress and both reader layouts share a single list of steps.
/// Older published articles keep their body and can opt into richer blocks.
List<LessonPage> lessonPages(Lesson lesson) {
  final course = lesson.course;
  final guide = lesson.revised ? null : lesson.guide;
  final sourceLinks = [
    for (final ref in course.references)
      LessonBlock(kind: BlockKind.reference, reference: ref),
  ];
  if (course.pages.isNotEmpty) {
    final pages = <LessonPage>[];
    for (final page in course.pages) {
      final blocks = <LessonBlock>[];
      // The opening cover already fills the hero slot. Promote a leading
      // illustration to that slot rather than drawing the same art twice.
      final hero =
          page.heroKey ??
          (pages.isEmpty
              ? page.blocks.firstOrNull?.art ?? course.heroKey
              : null);
      final promoteRecap = page.id == 'takeaway' &&
          !page.blocks.any(
            (block) => block.kind == BlockKind.takeaway && block.body.isNotEmpty,
          );
      for (final block in page.blocks) {
        if (block.reference case final source?) {
          sourceLinks.add(
            LessonBlock(kind: BlockKind.reference, reference: source),
          );
        }
        if (block.body.isNotEmpty || block.art != null) {
          if (block.art != null &&
              block.kind != BlockKind.illustration &&
              block.art != hero) {
            blocks.add(
              LessonBlock(kind: BlockKind.illustration, art: block.art),
            );
          }
          final covered =
              block.kind == BlockKind.illustration &&
              hero != null &&
              (block.art == null || block.art == hero);
          if (block.body.isNotEmpty ||
              (block.kind == BlockKind.illustration && !covered)) {
            blocks.add(
              LessonBlock(
                kind: switch (block.kind) {
                  BlockKind.illustration when covered => BlockKind.paragraph,
                  BlockKind.paragraph when promoteRecap => BlockKind.takeaway,
                  BlockKind.lab || BlockKind.reference => BlockKind.paragraph,
                  _ => block.kind,
                },
                body: block.body,
                art: block.art,
              ),
            );
          }
        }
        if (block.widgetKey case final key?) {
          blocks.add(
            LessonBlock(id: block.id, kind: BlockKind.lab, widgetKey: key),
          );
        }
      }
      if (blocks.isNotEmpty ||
          page.heroKey != null ||
          page.blocks.firstOrNull?.art != null) {
        pages.add(
          LessonPage(
            page.id,
            page.label,
            blocks,
            heroKey: hero,
            simple: page.simple,
            deeper: page.deeper,
          ),
        );
      }
    }
    if (pages.isNotEmpty) {
      final last = pages.last;
      final hasTakeaway = last.blocks.any(
        (b) => b.kind == BlockKind.takeaway && b.body.trim().isNotEmpty,
      );
      if (pages.length > 1 && (last.id == 'takeaway' || hasTakeaway)) {
        pages[pages.length - 1] = LessonPage(
          last.id,
          last.label,
          [
            ...last.blocks,
            // Appending preserves storage keys for unnamed interactive blocks.
            if (!hasTakeaway && lesson.summary.trim().isNotEmpty)
              LessonBlock(kind: BlockKind.takeaway, body: lesson.summary),
            ...sourceLinks,
          ],
          heroKey: last.heroKey,
          simple: last.simple,
          deeper: last.deeper,
        );
      } else {
        var id = 'takeaway';
        while (pages.any((p) => p.id == id)) {
          id = '_$id';
        }
        pages.add(
          LessonPage(id, 'Recap', [
            LessonBlock(kind: BlockKind.takeaway, body: lesson.summary),
            ...sourceLinks,
          ]),
        );
      }
      return pages;
    }
  }
  if (guide != null) {
    final key = course.widgetKey;
    return [
      LessonPage(
        'opening',
        'Introduction',
        [LessonBlock(kind: BlockKind.hook, body: guide.hook)],
        heroKey: lesson.heroKey,
        simple: guide.simple,
        deeper: guide.explanation,
      ),
      LessonPage(
        'idea',
        'Key idea',
        [LessonBlock(kind: BlockKind.idea, body: guide.explanation)],
        simple: guide.simple,
        deeper: guide.deeper,
      ),
      LessonPage(
        'play',
        guide.activityTitle,
        [
          if (key != null || lesson.isTool)
            LessonBlock(kind: BlockKind.lab, widgetKey: key ?? lesson.key)
          else
            const LessonBlock(kind: BlockKind.illustration),
        ],
        simple: guide.simple,
        deeper: guide.example,
      ),
      LessonPage(
        'example',
        'Worked example',
        [
          LessonBlock(kind: BlockKind.example, body: guide.example),
          if (guide.formula case final formula?)
            LessonBlock(kind: BlockKind.formula, body: formula),
          // Keep the limitation next to the worked result it qualifies.
          LessonBlock(kind: BlockKind.pitfall, body: guide.pitfall),
        ],
        simple: guide.takeaway,
        deeper: guide.deeper,
      ),
      LessonPage(
        'takeaway',
        'Recap',
        [
          LessonBlock(kind: BlockKind.takeaway, body: guide.takeaway),
          ...sourceLinks,
        ],
        simple: guide.simple,
        deeper: guide.pitfall,
      ),
    ];
  }

  final intro = <LessonBlock>[];
  final idea = <LessonBlock>[];
  final play = <LessonBlock>[];
  final playKeys = <String>{};
  final pitfalls = <LessonBlock>[];
  final takeaway = <LessonBlock>[];
  if (course.body.isNotEmpty) idea.add(LessonBlock(body: course.body));
  if (course.widgetKey case final key?) {
    playKeys.add(key);
    play.add(LessonBlock(kind: BlockKind.lab, widgetKey: key));
  }
  for (final block in course.blocks) {
    final destination = switch (block.kind) {
      BlockKind.hook => intro,
      BlockKind.idea => idea,
      BlockKind.play || BlockKind.lab || BlockKind.illustration => play,
      BlockKind.pitfall => pitfalls,
      BlockKind.takeaway => takeaway,
      BlockKind.reference => sourceLinks,
      _ => idea,
    };
    if (block.art != null &&
        block.kind != BlockKind.hook &&
        block.kind != BlockKind.illustration) {
      destination.add(
        LessonBlock(kind: BlockKind.illustration, art: block.art),
      );
    }
    if (block.body.isNotEmpty ||
        (block.art != null &&
            (block.kind == BlockKind.hook ||
                block.kind == BlockKind.illustration))) {
      destination.add(
        LessonBlock(
          kind: switch (block.kind) {
            BlockKind.lab || BlockKind.reference => BlockKind.paragraph,
            _ => block.kind,
          },
          body: block.body,
          art: block.art,
        ),
      );
    }
    if (block.widgetKey case final key?) {
      if (playKeys.add(key)) {
        play.add(
          LessonBlock(id: block.id, kind: BlockKind.lab, widgetKey: key),
        );
      }
    }
    if (block.reference case final ref?) {
      sourceLinks.add(LessonBlock(kind: BlockKind.reference, reference: ref));
    }
  }
  return [
    if (intro.isNotEmpty || idea.isEmpty)
      LessonPage('opening', 'Introduction', intro, heroKey: course.heroKey),
    if (idea.isNotEmpty) LessonPage('idea', 'Key idea', idea),
    if (play.isNotEmpty) LessonPage('play', 'Activity', play),
    if (pitfalls.isNotEmpty)
      LessonPage('pitfall', 'What to watch for', pitfalls),
    LessonPage('takeaway', 'Recap', [
      ...takeaway,
      if (!takeaway.any(
        (b) => b.kind == BlockKind.takeaway && b.body.trim().isNotEmpty,
      ))
        LessonBlock(kind: BlockKind.takeaway, body: lesson.summary),
      ...sourceLinks,
    ]),
  ];
}
