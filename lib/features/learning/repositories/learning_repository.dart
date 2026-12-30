import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/learning/catalog/learning_catalog.dart';
import 'package:ayre_scanner/features/learning/models/lesson.dart';

import 'lesson_progress.dart';

export 'package:ayre_scanner/features/learning/models/lesson.dart' show Lesson;

part 'learning_scope.dart';

class _ProgressBatch {
  final edits = <void Function(LessonProgressSnapshot)>[];
  bool readerChanged = false;
  late final Future<void> saved;
}

/// Learning content is shared by the tab, contextual links and notifications.
/// Lessons ship with the app. Only reading progress varies by account.
class LearningRepository extends ChangeNotifier {
  LearningRepository({required this.openProduct}) {
    AuthService.instance.user.addListener(_changeAccount);
    _changeAccount();
  }

  final ValueChanged<bool> openProduct;
  // Home needs individual help links. Index the bundled guides once and
  // construct only the lessons actually requested by this repository.
  static final _aliases = {
    for (final guide in guides) guide.key: 'guide/${guide.key}',
  };
  static final _catalogue = _indexGuides();
  final _byId = <String, Lesson>{};
  late final _ordered = List<Lesson>.unmodifiable(_catalogue.keys.map(_lesson));
  late final _bySubject = _groupLessons();
  String? _uid;
  String? get reader => _uid;
  bool _disposed = false;
  int _revision = 0;
  int _catalogueVersion = 0;
  int _readerVersion = 0;
  _ProgressBatch? _pendingEdits;
  bool hydrated = false;
  bool _saveFailed = false;
  String? get historyNotice {
    if (_uid == null) return 'Sign in to keep reading progress on this device.';
    return _saveFailed
        ? 'Couldn’t save your reading position on this device.'
        : null;
  }

  LessonProgressSnapshot progress = LessonProgressSnapshot();

  Iterable<Lesson> get all => _ordered;
  Iterable<Lesson> get articles => all;
  Iterable<LearningSubject> get collections =>
      subjects.where((subject) => _bySubject.containsKey(subject.id));

  Lesson? find(String key) {
    final id = _aliases[key] ?? key;
    return _catalogue.containsKey(id) ? _lesson(id) : null;
  }

  Lesson _lesson(String id) => _byId.putIfAbsent(id, () {
    final entry = _catalogue[id]!;
    return Lesson(
      entry.guide.toCourse(entry.subject),
      entry.subject,
      guide: entry.guide,
    );
  });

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

  static Map<String, ({Guide guide, LearningSubject subject})> _indexGuides() {
    final local = {for (final guide in guides) guide.key: guide};
    return {
      for (final subject in subjects)
        for (final key in subject.order)
          _aliases[key]!: (guide: local[key]!, subject: subject),
    };
  }

  Map<String, List<Lesson>> _groupLessons() {
    // Preserve catalogue order even when Home opened a later lesson first.
    final grouped = <String, List<Lesson>>{};
    for (final lesson in _ordered) {
      (grouped[lesson.subject.id] ??= []).add(lesson);
    }
    grouped.updateAll((_, lessons) => List<Lesson>.unmodifiable(lessons));
    return grouped;
  }

  void _changeAccount() {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == _uid && hydrated) return;
    _uid = uid;
    _pendingEdits = null;
    _saveFailed = false;
    _catalogueVersion++;
    progress = LessonProgressSnapshot();
    hydrated = uid == null;
    notifyListeners();
    if (uid == null) return;
    unawaited(_restore(uid));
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
