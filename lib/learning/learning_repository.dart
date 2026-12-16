import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/auth_service.dart';
import '../services/market_data_service.dart';
import '../services/market_models.dart';
import 'learning_catalog.dart';
import 'lesson_models.dart';
import 'lesson_progress.dart';
import 'lesson_pages.dart';

class Lesson {
  Lesson(this.course, this.subject, {this.guide});

  final Course course;
  final LearningSubject subject;
  final Guide? guide;

  late final String id = course.learningKey;
  String get key => guide?.key ?? id;
  String get title => course.title;
  late final List<LessonPage> pages = lessonPages(this);
  String get heroKey => course.heroKey ?? key;
  bool get hasLab => course.widgetKey != null ||
      course.pages.any((page) => page.blocks.any((block) => block.widgetKey != null)) ||
      course.blocks.any((block) => block.widgetKey != null);
  bool get interactive => hasLab || guide != null && !revised;
  bool get isTool => guide != null && toolKeys.contains(key);
  bool get revised => guide != null &&
      (course.body != guide!.explanation || course.blocks.isNotEmpty || course.pages.isNotEmpty);

  String get summary {
    if (guide != null && !revised) return guide!.takeaway;
    if (course.body.isNotEmpty) return course.body.split('\n').first;
    for (final block in course.blocks) {
      if (block.body.isNotEmpty) return block.body;
    }
    for (final page in course.pages) {
      for (final block in page.blocks) {
        if (block.body.isNotEmpty) return block.body;
      }
    }
    return title;
  }

  late final int minutes = course.minutes ?? _readingTime();

  int _readingTime() {
    final words = [
      course.body, guide?.example ?? '',
      for (final block in course.blocks) block.body,
      for (final page in course.pages) for (final block in page.blocks) block.body,
    ].join(' ').trim().split(RegExp(r'\s+')).length;
    return (words / 170).ceil() + (interactive ? 2 : 1);
  }

  late final String searchText = [
    title, subject.title, ...subject.aliases, course.category, course.body,
    ...course.keywords,
    if (!revised && guide != null) ...[
      guide!.hook, guide!.takeaway, ?guide!.opening, ?guide!.example, ?guide!.pitfall,
    ],
    if (interactive) 'interactive lab simulator',
    for (final page in course.pages) ...[page.label, for (final block in page.blocks) block.body],
    for (final block in course.blocks) block.body,
  ].join(' ').toLowerCase();

  static LearningSubject subjectFor(Course course) {
    final category = course.category.trim().toLowerCase();
    return subjects.firstWhere(
      (s) => [s.id, s.title, ...s.aliases].any(
        (name) => name.toLowerCase() == category,
      ),
      orElse: () => subjects.last,
    );
  }
}

class LearningScope extends InheritedNotifier<LearningRepository> {
  const LearningScope({
    super.key, required LearningRepository repository, required super.child,
  }) : super(notifier: repository);

  static LearningRepository? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LearningScope>()?.notifier;

  static LearningRepository of(BuildContext context) => maybeOf(context)!;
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
  final _aliases = <String, String>{};
  String? _uid;
  String? get reader => _uid;
  bool _disposed = false;
  int _request = 0;
  int _revision = 0;
  bool _requested = false;
  bool delayed = false;
  bool hydrated = false;
  bool _saveFailed = false;
  String? get historyNotice {
    if (_uid == null) return 'Sign in to keep reading progress on this device.';
    return _saveFailed ? 'Couldn’t save your reading position on this device.' : null;
  }
  LessonProgressSnapshot progress = LessonProgressSnapshot();

  Iterable<Lesson> get all => _byId.values;
  Iterable<Lesson> get articles => all;
  Iterable<LearningSubject> get collections => subjects.where(
    (subject) => articles.any((lesson) => lesson.subject.id == subject.id),
  );

  Lesson? find(String key) => _byId[key] ?? _byId['guide/$key'];
  List<Lesson> inSubject(LearningSubject subject) =>
      articles.where((lesson) => lesson.subject.id == subject.id).toList();

  int stepOf(Lesson lesson) {
    final place = progress.places[lesson.id];
    if (place == null) return 0;
    return lesson.pages.indexWhere((p) => p.id == place.block) + 1;
  }

  double fractionOf(Lesson lesson) {
    if (explored(lesson)) return 1;
    final step = stepOf(lesson);
    return step > 0 ? step / lesson.pages.length : lesson.course.progress ?? 0;
  }

  Lesson? get resume {
    for (final key in progress.recent) {
      final lesson = find(key);
      if (lesson != null && !explored(lesson)) return lesson;
    }
    return articles.where((lesson) => !explored(lesson) &&
        (lesson.course.progress ?? 0) > 0).firstOrNull;
  }

  Lesson? neighbour(Lesson lesson, int direction) {
    final path = inSubject(lesson.subject);
    final index = path.indexWhere((item) => item.id == lesson.id);
    final target = index + direction;
    if (index < 0 || target < 0 || target >= path.length) return null;
    return path[target];
  }

  Lesson? get upNext {
    final current = resume;
    if (current != null) return current;
    final latest = progress.recent.map(find).whereType<Lesson>().firstOrNull;
    if (latest != null) {
      final path = inSubject(latest.subject);
      final index = path.indexWhere((item) => item.id == latest.id);
      for (final lesson in [...path.skip(index + 1), ...path.take(index + 1)]) {
        if (!explored(lesson)) return lesson;
      }
    }
    return articles.where((lesson) => !explored(lesson)).firstOrNull;
  }

  bool explored(Lesson lesson) =>
      progress.completed.contains(lesson.id) || (lesson.course.progress ?? 0) >= 1;

  void _setCatalogue(List<Course> published) {
    final previous = Map.of(_byId);
    _byId.clear();
    _aliases.clear();
    final local = {for (final guide in guides) guide.key: guide};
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
      if (prior != null && prior.course.version > course.version) {
        _byId[id] = prior;
        continue;
      }
      if (match != null && match.guide != null) {
        if (match.isTool) continue;
        _byId[id] = Lesson(
          match.course.withPublishedDetails(course), match.subject,
          guide: match.guide,
        );
      } else if (course.body.isNotEmpty || course.blocks.isNotEmpty || course.pages.isNotEmpty ||
          course.widgetKey != null) {
        if (match != null && match.course.version >= course.version) continue;
        _byId[id] = Lesson(course, Lesson.subjectFor(course));
      }
      if (course.id == null) _aliases[course.legacyKey] = id;
    }
    progress.migrateKeys(_aliases);
  }

  void _changeAccount() {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == _uid && hydrated) return;
    final refreshNeeded = _requested;
    _uid = uid;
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
    _requested = true;
    final request = ++_request;
    final result = await _market.getCourses();
    if (_disposed || request != _request) return;
    if (result.failure?.requiresReauth == true) {
      _byId.clear();
      _setCatalogue(const []);
    } else if (result.isReady || result.isEmpty) {
      _setCatalogue(result.value ?? const []);
    }
    delayed = result.stale || result.isFailed;
    notifyListeners();
  }

  Future<void> _change(void Function(LessonProgressSnapshot) mutate) async {
    final uid = _uid;
    if (_disposed || uid == null || uid != AuthService.instance.currentUser?.uid) {
      throw StateError('Sign in to save to your library.');
    }
    await LessonProgress.update(uid, (state) {
      state.migrateKeys(_aliases);
      mutate(state);
    }, (state) {
      if (_disposed || _uid != uid) return;
      _revision++;
      progress = state;
      hydrated = true;
      notifyListeners();
    });
  }

  Future<void> record(String id, {ReadingPlace? place, bool end = false}) async {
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

  Future<void> preferences({bool? hindiTerms, bool? readingMode}) => _change((state) {
    if (hindiTerms != null) state.hindiTerms = hindiTerms;
    if (readingMode != null) state.readingMode = readingMode;
  });

  Future<void> markDay() async {
    if (progress.days.contains(LessonProgressSnapshot.dateKey(DateTime.now()))) return;
    try {
      await _change((state) => state.learnToday());
    } catch (_) {
      // The concept is still available without local storage.
    }
  }

  Future<void> saveLab(String id, Map<String, Object> fields) => _change((state) {
    if (fields.isEmpty) {
      state.labValues.remove(id);
    } else {
      state.labValues[id] = fields;
    }
  });

  Future<void> review(String key, int today, {required bool familiar}) =>
      _change((state) {
        state.learnToday();
        final old = state.reviews[key];
        if (old != null && old.due > today && familiar) return;
        final interval = !familiar ? 1 : switch (old?.interval) {
          null => 1,
          1 => 3,
          3 => 7,
          7 => 14,
          _ => 30,
        };
        state.reviews[key] = (due: today + interval, interval: interval);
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
      _change((state) => _toggle(state.bookmarks, id));

  Future<void> toggleTerm(String name) =>
      _change((state) => _toggle(state.savedTerms, name));

  Future<void> saveNote(String id, String note) => _change((state) {
    if (note.trim().isEmpty) {
      state.notes.remove(id);
    } else {
      state.notes[id] = note.trim();
    }
  });

  @override
  void dispose() {
    _disposed = true;
    AuthService.instance.user.removeListener(_changeAccount);
    super.dispose();
  }
}
