import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/learning/catalog/learning_catalog.dart';
import 'package:ayre_scanner/features/learning/daily_concepts.dart';
import 'package:ayre_scanner/features/learning/glossary/learning_glossary.dart';
import 'package:ayre_scanner/features/learning/models/lesson_models.dart';
import 'package:ayre_scanner/features/learning/practice/practice_questions.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/repositories/lesson_progress.dart';

void main() {
  final byKey = {for (final g in guides) g.key: g};
  final order = subjects.expand((s) => s.order).toList();

  test('every lesson is reachable once, with a daily concept and practice', () {
    expect(byKey, hasLength(guides.length));
    expect(order, unorderedEquals(byKey.keys));
    expect(dailyConcepts.map((c) => c.topic), unorderedEquals(order));
    expect(practiceQuestions.keys, unorderedEquals(order));
    expect(order.indexOf('order_types'), lessThan(order.indexOf('levels')));
    expect(order.indexOf('revenue'), lessThan(order.indexOf('results')));
    expect(
      order.indexOf('gap_stop'),
      lessThan(order.indexOf('recommendation_card')),
    );
    for (final subject in subjects) {
      for (final key in subject.order) {
        final guide = byKey[key]!;
        final lesson = Lesson(guide.toCourse(subject), subject, guide: guide);
        final scene = guide.scene != null;
        expect(lesson.pages.map((page) => page.id), [
          if (!scene && !guide.opensWithLab) 'opening',
          'play',
          'takeaway',
        ], reason: key);
        final play = lesson.pages[lesson.pageIndex('play')];
        expect(play.label, guide.activityTitle, reason: key);
        expect(play.fieldPrefix(0), 'play/0/', reason: key);
        if (guide.opensWithLab) {
          expect(lesson.labPage, same(lesson.pages.first), reason: key);
          expect(play.blocks.first.widgetKey, key);
          expect(play.blocks.first.body, guide.explanation);
        }
        for (final id in ['opening', 'idea', 'example']) {
          expect(lesson.pageIndex(id), 0, reason: '$key/$id');
        }
        expect(lesson.pageIndex('pitfall'), lesson.pageIndex('play'));
        expect(play.blocks.last.kind, BlockKind.pitfall);
        expect(play.blocks.last.body, guide.pitfall, reason: key);
        expect(guide.study.rows, isNotEmpty, reason: key);
        if (guide.study.layout == StudyLayout.scale) {
          expect(guide.study.values, hasLength(guide.study.rows.length));
        }
        if (guide.study.layout == StudyLayout.compare) {
          expect(guide.study.rows, hasLength(2), reason: key);
        }
        for (final page in lesson.pages) {
          expect(page.simple, isNotEmpty, reason: '$key/${page.id}');
          expect(page.deeper, isNotEmpty, reason: '$key/${page.id}');
        }
        expect(lesson.dailyPreview.situation, guide.hook, reason: key);
        expect(lesson.dailyPreview.example, guide.example, reason: key);
        expect(lessonDefinitions(key), isNotEmpty, reason: key);
        expect(lesson.recallPage, same(lesson.pages.last), reason: key);
        expect(lesson.interactive, isTrue, reason: key);
        expect(lesson.hasLab, supportedLabs.contains(key), reason: key);
        expect(guide.example, contains('₹'), reason: key);
        expect(guide.title, endsWith('?'));
        expect(byKey, contains(guide.related));
        if (guide.checkedOn != null) {
          expect(DateTime.tryParse(guide.checkedOn!), isNotNull);
          expect(guide.sources, isNotEmpty);
        }
        expect(practiceQuestions[key], hasLength(3));
        for (final question in practiceQuestions[key]!) {
          expect(LessonQuestion.tryParse(question.toJson()), isNotNull);
          expect(question.options.toSet(), hasLength(question.options.length));
        }
      }
    }
  });

  test('the daily rotation follows local dates across year boundaries', () {
    final cycle = [
      for (var i = 0; i < guides.length; i++)
        conceptFor(DateTime(2026, 12, 31 + i, 23, 30)).topic,
    ];
    expect(cycle, unorderedEquals(order));
    expect(
      conceptFor(DateTime(2026, 12, 31 + guides.length)).topic,
      cycle.first,
    );
  });

  test('worked comparisons use the same numbers as the examples', () {
    final returns = byKey['absolute_return']!.study.rows;
    expect(returns.first.$2, endsWith('${50 * 100 ~/ 500}%'));
    expect(returns.last.$2, endsWith('${50 * 100 ~/ 1000}%'));
    final results = byKey['results']!.study.rows;
    expect(results.first.$2, endsWith('₹${1000 - 900} profit'));
    expect(results.last.$2, endsWith('₹${1200 - 1140} profit'));
    final pe = byKey['pe']!;
    expect(pe.study.rows.last.$2, contains('= ${200 ~/ 10} times earnings'));
    expect(pe.activity, contains('from 20 to ${200 ~/ 5}'));
    final comparison = byKey['personal_results']!.study;
    expect(comparison.values.last, closeTo((110 - 105) / 105 * 100, .005));
    expect(comparison.rows.last.$2, '${comparison.values.last}%');
  });

  test('migration preserves newer notes and collapses duplicate visits', () {
    final state = LessonProgressSnapshot.decode(
      jsonEncode({
        'recent': ['shares', 'guide/shares'],
        'completed': ['shares'],
        'notes': {'shares': 'old', 'guide/shares': 'edited'},
        'places': {
          'shares': {'block': 'example', 'fraction': 1.2},
        },
        'labs': {
          'shares': {'units': 5},
        },
        'reviews': {
          'shares/guide/2': {'due': 120, 'interval': 3},
        },
        'unknownOldPreference': true,
        'readingMode': true,
      }),
    );
    state.migrateKeys({'shares': 'guide/shares'});
    final restored = LessonProgressSnapshot.decode(jsonEncode(state.toJson()));
    expect(restored.recent, ['guide/shares']);
    expect(restored.completed, contains('guide/shares'));
    expect(restored.notes['guide/shares'], 'edited');
    expect(restored.places['guide/shares']?.fraction, 1);
    expect(restored.labValues['guide/shares']?['units'], 5);
    expect(restored.reviews['guide/shares/guide/2']?.due, 120);
    expect(restored.readingMode, isTrue);
    expect(restored.toJson(), isNot(contains('unknownOldPreference')));
  });

  test('newer published steps survive caching and replace the local story', () {
    final guide = byKey['shares']!;
    final base = guide.toCourse(subjects.first);
    final online = Course.tryParse({
      'id': 'shares',
      'title': 'New story',
      'version': 3,
      'hero_key': 'equity',
      'steps': [
        {
          'id': 'intro',
          'hero_key': 'shares',
          'text': 'One piece',
          'simple': 'A slice',
          'deeper': 'One unit of ownership',
        },
        {'id': 'lab', 'interaction': 'levels'},
        {'id': 'unknown', 'interaction': 'unsupported'},
        {'id': 'intro', 'text': 'Duplicate'},
        {'id': 'takeaway', 'text': 'My recap'},
      ],
    })!;
    final cached = Course.tryParse(online.toJson())!;
    final merged = base.withPublishedDetails(cached);
    final lesson = Lesson(merged, subjects.first, guide: guide);
    expect(lesson.id, base.learningKey);
    expect(lesson.pages.map((p) => p.id), ['intro', 'lab', 'takeaway']);
    expect(lesson.pages.first.heroKey, 'shares');
    expect(lesson.pages.first.simple, 'A slice');
    expect(lesson.pages.first.deeper, 'One unit of ownership');
    expect(lesson.pages[1].blocks.single.widgetKey, 'levels');
    expect(lesson.pages.last.blocks.first.kind, BlockKind.takeaway);
    expect(lesson.summary, 'My recap');
    expect(merged.withPublishedDetails(base).title, 'New story');
  });

  test('a published story supersedes stale article and lab metadata', () {
    final guide = byKey['gap_stop']!;
    final original = guide.toCourse(subjects[1]);
    final revised = original.withPublishedDetails(
      Course.tryParse({
        'title': 'Two new steps',
        'version': 4,
        'widget': 'gap_stop',
        'steps': [
          {'id': 'first', 'type': 'callout', 'text': 'Example'},
          {'id': 'final', 'type': 'takeaway', 'text': 'Recap'},
        ],
      })!,
    );
    final lesson = Lesson(revised, subjects[1], guide: guide);
    expect(lesson.hasLab, isFalse);
    expect(lesson.questions, isEmpty);
    expect(lesson.recallPage, isNull);
    expect(lesson.summary, 'Recap');
    expect(lesson.pages, hasLength(2));
    expect(lesson.pages.first.blocks.single.kind, BlockKind.callout);
  });

  test('the daily card and lab shortcut follow the published steps', () {
    final guide = byKey['shares']!;
    final updated = guide
        .toCourse(subjects.first)
        .withPublishedDetails(
          Course.tryParse({
            'title': 'Revised lesson',
            'body': 'Old article body',
            'version': 5,
            'steps': [
              {
                'id': 'opening',
                'blocks': [
                  {'type': 'illustration', 'art': 'orders'},
                  {'type': 'hook', 'body': 'How much for a {{Share|share}}?'},
                ],
              },
              {
                'id': 'picture',
                'blocks': [
                  {'type': 'illustration', 'art': 'shares'},
                ],
              },
              {'id': 'example', 'text': 'One costs ₹100.'},
              {
                'id': 'market',
                'blocks': [
                  {'id': 'book', 'interaction': 'order_types'},
                ],
              },
              {
                'id': 'takeaway',
                'blocks': ['Find the last match.'],
              },
            ],
          })!,
        );
    final lesson = Lesson(updated, subjects.first, guide: guide);
    expect(lesson.dailyPreview.situation, 'How much for a share?');
    expect(lesson.dailyPreview.example, 'One costs ₹100.');
    expect(lesson.summary, 'Find the last match.');
    expect(lesson.searchText, isNot(contains('old article body')));
    expect(lesson.pages.first.blocks, hasLength(1));
    expect(lesson.pages.first.heroKey, 'orders');
    expect(lesson.labPage?.id, 'market');
    expect(lesson.labPage?.fieldPrefix(0), 'market/id-book/');
    expect(lesson.pages.last.blocks.single.kind, BlockKind.takeaway);
  });

  test('metadata updates retain the last story and replace invalid dates', () {
    final article = Course.tryParse({
      'title': 'Article',
      'version': 5,
      'checked_on': '2026-06-08T12:15:00Z',
      'steps': [],
      'pages': [
        {'id': 'idea', 'text': 'Read this first.'},
      ],
    })!;
    final counters = Course.tryParse({
      'title': 'Statistics',
      'version': 5,
      'lessons': 6,
      'completed': 2,
    })!;
    final revised = article.withPublishedDetails(counters);
    expect(revised.reviewedOn, '2026-06-08');
    expect(revised.pages.single.blocks.single.body, 'Read this first.');
    expect(revised.progress, closeTo(1 / 3, .0001));
    expect(lessonDate('2026-02-31'), isNull);
    expect(lessonDate('unknown'), isNull);
    final replacement = Course.tryParse({
      'title': 'Replacement',
      'version': 6,
      'body': 'New article',
    })!;
    expect(revised.withPublishedDetails(replacement).reviewedOn, isNull);
  });

  test('legacy articles and unknown interaction keys retain their text', () {
    final legacy = Course.tryParse({
      'title': 'Article',
      'body': 'Still available',
      'widget': 'untrusted',
    })!;
    final lesson = Lesson(legacy, subjects.last);
    expect(lesson.hasLab, isFalse);
    expect(
      lesson.pages.expand((p) => p.blocks).map((b) => b.body),
      contains('Still available'),
    );
  });

  test('glossary matches aliases and respects ambiguous words', () {
    expect(lessonDefinitions('order_types').map((term) => term.name), [
      'Market order',
      'Limit order',
      'Fill',
    ]);
    expect(lessonDefinitions('levels').map((term) => term.label), [
      'Entry price',
      'Stop loss',
      'Target',
    ]);
    final names = glossaryTerms.map((term) => term.name).toSet();
    expect(names, hasLength(glossaryTerms.length));
    for (final term in glossaryTerms) {
      expect(byKey, contains(term.lessonKey), reason: term.label);
      expect(term.example, isNotEmpty);
    }
    expect(
      glossaryMatches(
        annotateLesson('corporate_actions', 'A stock split and a split.'),
      ),
      contains('Split'),
    );
    expect(
      glossaryMatches(annotateLesson('shares', 'Put the receipt here.')),
      isNot(contains('Put option')),
    );
    expect(
      glossaryMatches(annotateLesson('call_put', 'Call or put?')),
      containsAll(['Call option', 'Put option']),
    );
  });
}
