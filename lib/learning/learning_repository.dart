import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/auth_service.dart';
import '../services/market_data_service.dart';
import '../services/market_models.dart';
import 'learning_catalog.dart';
import 'lesson_models.dart';
import 'lesson_progress.dart';
import 'lesson_pages.dart';
import 'practice_questions.dart';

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

class LearningScope extends StatelessWidget {
  const LearningScope({
    super.key,
    required this.repository,
    required this.child,
    this.openInLearn,
  });

  final LearningRepository repository;
  final Widget child;

  /// The shell owns the tab navigators. A contextual link can cross tabs
  /// without losing the source card's scroll position or navigation history.
  final ValueChanged<Widget>? openInLearn;

  static ValueChanged<Widget>? navigatorOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_LibraryView>()?.openInLearn;

  static LearningRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_LibraryView>(
        aspect: _Watch.catalogue,
      )
      ?.repository;

  static LearningRepository catalogueOf(BuildContext context) =>
      maybeOf(context)!;

  static LearningRepository readerOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_LibraryView>(aspect: _Watch.reader)!
      .repository;

  // A covered library page gets the latest progress when its route becomes
  // current again. It needn't rebuild its rows on every step in the reader.
  static LearningRepository of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_LibraryView>(
        aspect: ModalRoute.of(context) ?? _Watch.all,
      )!
      .repository;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: repository,
    child: child,
    builder: (context, child) => _LibraryView(
      repository: repository,
      openInLearn: openInLearn,
      child: child!,
    ),
  );
}

enum _Watch { catalogue, reader, all }

class _LibraryView extends InheritedModel<Object> {
  _LibraryView({
    required this.repository,
    required this.openInLearn,
    required super.child,
  }) : catalogue = (repository._catalogueVersion, repository.hydrated),
       reader = (
         repository._readerVersion,
         repository.progress.completed.length,
         repository.historyNotice,
       ),
       revision = repository._revision,
       delayed = repository.delayed;

  final LearningRepository repository;
  final ValueChanged<Widget>? openInLearn;
  final (int, bool) catalogue;
  final (int, int, String?) reader;
  final int revision;
  final bool delayed;

  @override
  bool updateShouldNotify(_LibraryView old) =>
      repository != old.repository ||
      catalogue != old.catalogue ||
      reader != old.reader ||
      revision != old.revision ||
      delayed != old.delayed;

  @override
  bool updateShouldNotifyDependent(_LibraryView old, Set<Object> aspects) =>
      repository != old.repository ||
      catalogue != old.catalogue ||
      (aspects.contains(_Watch.reader) && reader != old.reader) ||
      aspects.contains(_Watch.all) ||
      aspects.any((aspect) => aspect is ModalRoute && aspect.isCurrent);
}

class _ProgressBatch {
  final edits = <void Function(LessonProgressSnapshot)>[];
  bool readerChanged = false;
  late final Future<void> saved;
}

/// Learning content is shared by the tab, contextual links and notifications.
/// The injected market service already persists the last good online catalogue.
class LearningRepository extends ChangeNotifier {
  LearningRepository(this._market, {required this.openProduct}) {
    AuthService.instance.user.addListener(_changeAccount);
    _changeAccount();
  }

  final ValueChanged<bool> openProduct;
  final MarketDataService _market;
  final _byId = <String, Lesson>{};
  final _bySubject = <String, List<Lesson>>{};
  final _aliases = <String, String>{};
  String? _uid;
  String? get reader => _uid;
  bool _disposed = false;
  int _request = 0;
  int _revision = 0;
  int _catalogueVersion = 0;
  int _readerVersion = 0;
  _ProgressBatch? _pendingEdits;
  bool _requested = false;
  bool delayed = false;
  bool hydrated = false;
  bool _saveFailed = false;
  String? get historyNotice {
    if (_uid == null) return 'Sign in to keep reading progress on this device.';
    return _saveFailed
        ? 'Couldn’t save your reading position on this device.'
        : null;
  }

  LessonProgressSnapshot progress = LessonProgressSnapshot();

  Iterable<Lesson> get all => _byId.values;
  Iterable<Lesson> get articles => all;
  Iterable<LearningSubject> get collections =>
      subjects.where((subject) => _bySubject.containsKey(subject.id));

  Lesson? find(String key) =>
      _byId[_aliases[key] ?? key] ?? _byId['guide/$key'];
  List<Lesson> inSubject(LearningSubject subject) =>
      _bySubject[subject.id] ?? const [];

  int stepOf(Lesson lesson) {
    final place = progress.places[lesson.id];
    if (place != null) {
      final index = lesson.pageIndex(place.block);
      if (index >= 0) return index + 1;
    }
    // Older published courses may only have a completed/total counter.
    // Approximate the next unread step until an exact place is available.
    final fraction = lesson.course.progress ?? 0;
    if (fraction <= 0 || fraction >= 1) return 0;
    return (fraction * lesson.pages.length).floor() + 1;
  }

  double fractionOf(Lesson lesson) {
    if (explored(lesson)) return 1;
    final step = stepOf(lesson);
    // Reaching a step leaves it in progress, including the last one.
    return step > 0 ? (step - 1) / lesson.pages.length : 0;
  }

  Lesson? get resume {
    for (final key in progress.recent) {
      final lesson = find(key);
      if (lesson != null && !explored(lesson)) return lesson;
    }
    // Reading places outlive the bounded list of recent lessons.
    return articles
        .where((lesson) => !explored(lesson) && stepOf(lesson) > 0)
        .firstOrNull;
  }

  Lesson? neighbour(Lesson lesson, int direction) {
    final path = inSubject(lesson.subject);
    final index = path.indexWhere((item) => item.id == lesson.id);
    final target = index + direction;
    if (index < 0 || target < 0 || target >= path.length) return null;
    return path[target];
  }

  Lesson? prerequisite(Lesson lesson) {
    const before = {
      'levels': 'order_types',
      'recommendation_card': 'potential_return',
      'weekly_report_card': 'recommendation_card',
      'futures_options': 'long_short',
      'sebi_derivatives': 'cost_drag',
      'verify_registration': 'match_roles',
    };
    final key = before[lesson.key];
    // Other lessons can stand alone. A preceding entry in the path is
    // not necessarily a prerequisite for a reader arriving from search.
    return key == null ? null : find(key);
  }

  // Choose a path first, then use the same sequence on Courses, the path
  // outline and the lesson completion sheet.
  Lesson? get upNext {
    final paths = {
      for (final key in progress.recent) ?find(key)?.subject,
      ?resume?.subject,
      ...collections,
    };
    for (final path in paths) {
      final next = upNextIn(path);
      if (next != null) return next;
    }
    return null;
  }

  Lesson? upNextIn(LearningSubject subject) {
    final lessons = inSubject(subject);
    final latest = progress.recent
        .map(find)
        .whereType<Lesson>()
        .where((lesson) => lesson.subject.id == subject.id)
        .firstOrNull;
    if (latest != null) {
      if (!explored(latest)) return latest;
      // Keep going in order after a finish. Once at the end, offer any
      // lessons skipped earlier in the path.
      final after = lessons.indexOf(latest) + 1;
      for (final lesson in lessons.skip(after)) {
        if (!explored(lesson)) return lesson;
      }
    }
    final remaining = lessons.where((lesson) => !explored(lesson));
    return remaining.where((lesson) => stepOf(lesson) > 0).firstOrNull ??
        remaining.firstOrNull;
  }

  bool explored(Lesson lesson) =>
      progress.completed.contains(lesson.id) ||
      (lesson.course.progress ?? 0) >= 1;

  void _setCatalogue(List<Course> published) {
    final previous = Map.of(_byId);
    _byId.clear();
    _aliases.clear();
    final local = {for (final guide in guides) guide.key: guide};
    // Bare bundled keys were used before the guide/ namespace existed.
    _aliases.addAll({for (final key in local.keys) key: 'guide/$key'});
    for (final subject in subjects) {
      for (final key in subject.order) {
        final guide = local[key]!;
        final item = Lesson(guide.toCourse(subject), subject, guide: guide);
        _byId[item.id] = item;
      }
    }
    for (final course in published) {
      final rawId = course.learningKey;
      final id = local.containsKey(rawId) ? 'guide/$rawId' : rawId;
      if (id != rawId) _aliases[rawId] = id;
      final match = _byId[id];
      final prior = previous[id];
      if (match != null && match.course.version > course.version) continue;
      if (prior != null && prior.course.version > course.version) {
        _byId[id] = prior;
        continue;
      }
      // A progress-only refresh can follow a step-based edition. Merge
      // metadata into the newest available text, not the bundled fallback.
      final base =
          prior != null &&
              (match == null ||
                  prior.course.version > match.course.version ||
                  (prior.revised &&
                      match.usesGuide &&
                      !course.hasLessonContent))
          ? prior
          : match;
      if (base != null && base.guide != null) {
        if (base.isTool) continue;
        _byId[id] = Lesson(
          base.course.withPublishedDetails(course),
          base.subject,
          guide: base.guide,
        );
      } else if (base != null &&
          !course.hasLessonContent &&
          course.widgetKey == null) {
        _byId[id] = Lesson(
          base.course.withPublishedDetails(course),
          base.subject,
        );
      } else if (course.hasLessonContent || course.widgetKey != null) {
        _byId[id] = Lesson(course, Lesson.subjectFor(course));
      }
      if (course.id == null) _aliases[course.legacyKey] = id;
    }
    _bySubject.clear();
    for (final lesson in _byId.values) {
      (_bySubject[lesson.subject.id] ??= []).add(lesson);
    }
    _bySubject.updateAll((_, lessons) => List<Lesson>.unmodifiable(lessons));
    _catalogueVersion++;
    progress.migrateKeys(_aliases);
  }

  void _changeAccount() {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == _uid && hydrated) return;
    final refreshNeeded = _requested;
    _uid = uid;
    _pendingEdits = null;
    _saveFailed = false;
    _request++;
    _requested = false;
    _byId.clear();
    progress = LessonProgressSnapshot();
    _setCatalogue(const []);
    delayed = false;
    hydrated = uid == null;
    notifyListeners();
    if (uid == null) return;
    unawaited(_restore(uid));
    if (refreshNeeded) unawaited(refresh());
  }

  Future<void> _restore(String uid) async {
    final revision = ++_revision;
    try {
      final restored = await LessonProgress.load(uid);
      if (!_disposed && uid == _uid && revision == _revision) {
        progress = restored..migrateKeys(_aliases);
      }
    } catch (_) {
      // Reading offline lessons is still possible with unavailable storage.
    } finally {
      if (!_disposed && uid == _uid) {
        hydrated = true;
        notifyListeners();
      }
    }
  }

  void ensureLoaded() {
    if (!_requested) unawaited(refresh());
  }

  Future<void> refresh() async {
    final initial = !_requested;
    _requested = true;
    final request = ++_request;
    final source = !initial
        ? _market
        : _market.withPreview<List<Course>>((saved) {
            if (_disposed || request != _request) return;
            _setCatalogue(saved.value!);
            delayed = true;
            notifyListeners();
          });
    final result = await source.getCourses();
    if (_disposed || request != _request) return;
    if (result.invalidatesCache) {
      _byId.clear();
      _setCatalogue(const []);
    } else if (result.isReady) {
      _setCatalogue(result.value ?? const []);
    }
    delayed = result.stale || result.isFailed;
    notifyListeners();
  }

  Future<void> _change(
    void Function(LessonProgressSnapshot) mutate, {
    bool readerChanged = false,
  }) async {
    final uid = _uid;
    if (_disposed ||
        uid == null ||
        uid != AuthService.instance.currentUser?.uid) {
      throw StateError('Sign in to save to your library.');
    }
    // Time and position are reported together during a page turn. Fold
    // pending edits into one ordered preferences write until it starts.
    final pending = _pendingEdits;
    final batch = pending ?? _ProgressBatch();
    batch.edits.add(mutate);
    if (readerChanged) batch.readerChanged = true;
    if (pending != null) return pending.saved;

    _pendingEdits = batch;
    void release() {
      if (identical(_pendingEdits, batch)) _pendingEdits = null;
    }

    batch.saved = LessonProgress.update(
      uid,
      (state) {
        release();
        state.migrateKeys(_aliases);
        for (final edit in batch.edits) {
          edit(state);
        }
      },
      (state) {
        if (_disposed || _uid != uid) return;
        _revision++;
        if (batch.readerChanged) _readerVersion++;
        progress = state;
        hydrated = true;
        notifyListeners();
      },
    ).whenComplete(release);
    return batch.saved;
  }

  Future<void> record(
    String id, {
    ReadingPlace? place,
    bool end = false,
  }) async {
    final account = _uid;
    if (account == null) return;
    var failed = false;
    try {
      await _change((state) {
        state.visit(id);
        if (place != null || end) state.learnToday();
        if (end) state.completed.add(id);
        if (place != null) state.places[id] = place;
      });
    } catch (_) {
      failed = true;
    }
    if (!_disposed && account == _uid && failed != _saveFailed) {
      _saveFailed = failed;
      notifyListeners();
    }
  }

  Future<void> setReadingMode(bool enabled) =>
      _change((state) => state.readingMode = enabled);

  Future<void> markDay() async {
    if (progress.days.contains(
      LessonProgressSnapshot.dateKey(DateTime.now()),
    )) {
      return;
    }
    try {
      await _change((state) => state.learnToday());
    } catch (_) {
      // The concept is still available without local storage.
    }
  }

  Future<void> saveLab(String id, Map<String, Object> fields) =>
      _change((state) {
        if (fields.isEmpty) {
          state.labValues.remove(id);
        } else {
          state.labValues[id] = fields;
        }
      });

  static ({int due, int interval}) _nextReview(
    ({int due, int interval})? old,
    int today, {
    required bool familiar,
  }) {
    if (old != null && old.due > today && familiar) return old;
    final interval = !familiar
        ? 1
        : switch (old?.interval) {
            null => 1,
            1 => 3,
            3 => 7,
            7 => 14,
            _ => 30,
          };
    return (due: today + interval, interval: interval);
  }

  /// Preview the same schedule that will be written when the reader advances.
  int reviewDelay(String key, int today, {required bool familiar}) {
    final next = _nextReview(progress.reviews[key], today, familiar: familiar);
    return next.due - today;
  }

  Future<void> review(String key, int today, {required bool familiar}) =>
      _change((state) {
        state.learnToday();
        state.reviews[key] = _nextReview(
          state.reviews[key],
          today,
          familiar: familiar,
        );
      });

  Future<void> viewTerm(String name) async {
    try {
      await _change((state) {
        state.recentTerms
          ..remove(name)
          ..insert(0, name);
        if (state.recentTerms.length > 8) state.recentTerms.removeLast();
      });
    } catch (_) {
      // Definitions are available without local storage.
    }
  }

  Future<void> addReadingTime(int seconds) async {
    if (seconds <= 0) return;
    try {
      await _change((state) => state.addReadingTime(seconds));
    } catch (_) {
      // Session timing is optional and never sent to the server.
    }
  }

  static void _toggle(Set<String> entries, String key) {
    if (!entries.remove(key)) entries.add(key);
  }

  Future<void> toggleBookmark(String id) =>
      _change((state) => _toggle(state.bookmarks, id), readerChanged: true);

  Future<void> toggleTerm(String name) =>
      _change((state) => _toggle(state.savedTerms, name));

  Future<void> saveNote(String id, String note) => _change((state) {
    if (note.trim().isEmpty) {
      state.notes.remove(id);
    } else {
      state.notes[id] = note.trim();
    }
  }, readerChanged: true);

  @override
  void dispose() {
    _disposed = true;
    AuthService.instance.user.removeListener(_changeAccount);
    super.dispose();
  }
}
