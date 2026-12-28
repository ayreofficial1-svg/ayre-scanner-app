import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ReadingPlace {
  const ReadingPlace(this.block, this.fraction);

  final String block;
  final double fraction;

  static ReadingPlace? parse(Object? value) {
    if (value is! Map) return null;
    final block = value['block'];
    final fraction = value['fraction'];
    if (block is! String || fraction is! num || !fraction.isFinite) return null;
    return ReadingPlace(block, fraction.clamp(0.0, 1.0).toDouble());
  }
}

/// All data is scoped to a signed-in reader, including notes and bookmarks.
class LessonProgressSnapshot {
  LessonProgressSnapshot();

  final completed = <String>{};
  // New readers can follow the lesson without turning pages. Keep an
  // explicit choice of either mode in saved progress.
  bool readingMode = true;
  final days = <String>{};
  final labValues = <String, Map<String, Object>>{};
  final reviews = <String, ({int due, int interval})>{};

  static String dateKey(DateTime day) => day.toIso8601String().substring(0, 10);
  void learnToday() => days.add(dateKey(DateTime.now()));
  final recent = <String>[];
  final bookmarks = <String>{};
  final savedTerms = <String>{};
  final recentTerms = <String>[];
  String? week;
  int readingSeconds = 0;

  static String weekOf(DateTime day) => DateTime.utc(
    day.year,
    day.month,
    day.day - day.weekday + 1,
  ).toIso8601String().substring(0, 10);

  int get weeklyMinutes =>
      week == weekOf(DateTime.now()) ? readingSeconds ~/ 60 : 0;

  void addReadingTime(int seconds) {
    final current = weekOf(DateTime.now());
    if (current != week) {
      week = current;
      readingSeconds = 0;
    }
    readingSeconds += seconds;
  }

  final notes = <String, String>{};
  final places = <String, ReadingPlace>{};

  void visit(String id) {
    recent.remove(id);
    recent.insert(0, id);
    if (recent.length > 40) recent.removeLast();
  }

  void migrateKeys(Map<String, String> aliases) {
    String resolve(String id) => aliases[id] ?? id;
    final history = recent.map(resolve).toSet();
    recent
      ..clear()
      ..addAll(history);
    for (final set in [completed, bookmarks]) {
      final migrated = set.map(resolve).toSet();
      set
        ..clear()
        ..addAll(migrated);
    }
    // Card IDs end in /<edition>/<position>. The lesson ID can itself
    // contain slashes, so only the last two fields are outside the alias.
    for (final id in reviews.keys.toList()) {
      final position = id.lastIndexOf('/');
      if (position <= 0) continue;
      final edition = id.lastIndexOf('/', position - 1);
      if (edition <= 0) continue;
      final lesson = id.substring(0, edition);
      final canonical = resolve(lesson);
      if (lesson == canonical) continue;
      final old = reviews.remove(id)!;
      reviews.putIfAbsent('$canonical${id.substring(edition)}', () => old);
    }
    for (final entry in aliases.entries) {
      final old = entry.key;
      if (old == entry.value) continue;
      final place = places.remove(old);
      if (place != null) places.putIfAbsent(entry.value, () => place);
      final lab = labValues.remove(old);
      if (lab != null) labValues.putIfAbsent(entry.value, () => lab);
      final note = notes.remove(old);
      if (note != null) notes.putIfAbsent(entry.value, () => note);
    }
  }

  Map<String, Object> toJson() => {
    'completed': completed.toList(),
    'readingMode': readingMode,
    'days': days.toList(),
    'labs': labValues,
    'reviews': {
      for (final e in reviews.entries)
        e.key: {'due': e.value.due, 'interval': e.value.interval},
    },
    'recent': recent,
    'bookmarks': bookmarks.toList(),
    'savedTerms': savedTerms.toList(),
    'recentTerms': recentTerms,
    'week': ?week,
    'readingSeconds': readingSeconds,
    'notes': notes,
    'places': {
      for (final e in places.entries)
        e.key: {'block': e.value.block, 'fraction': e.value.fraction},
    },
  };

  factory LessonProgressSnapshot.decode(String? json) {
    final result = LessonProgressSnapshot();
    if (json == null) return result;
    final Map<String, dynamic> data;
    try {
      final Object? decoded = jsonDecode(json);
      if (decoded is! Map<String, dynamic>) return result;
      data = decoded;
    } on FormatException {
      return result;
    }

    Iterable<String> strings(String key) {
      final values = data[key];
      return values is List ? values.whereType<String>() : const <String>[];
    }

    result.completed.addAll(strings('completed'));
    result.readingMode = data['readingMode'] != false;
    result.days.addAll(strings('days'));
    if (data['labs'] case final Map<String, dynamic> labs) {
      for (final entry in labs.entries) {
        if (entry.value case final Map<String, dynamic> fields) {
          result.labValues[entry.key] = {
            for (final item in fields.entries)
              if (item.value is String ||
                  item.value is bool ||
                  item.value is num)
                item.key: item.value as Object,
          };
        }
      }
    }
    if (data['reviews'] case final Map<String, dynamic> reviews) {
      for (final e in reviews.entries) {
        if (e.value case {'due': int due, 'interval': int interval}) {
          result.reviews[e.key] = (due: due, interval: interval);
        }
      }
    }
    result.recent.addAll(strings('recent').take(40));
    // Earlier versions only remembered a single last-opened lesson.
    final last = data['lastOpened'];
    if (result.recent.isEmpty && last is String) result.visit(last);
    result.bookmarks.addAll(strings('bookmarks'));
    result.savedTerms.addAll(strings('savedTerms'));
    result.recentTerms.addAll(strings('recentTerms').take(8));
    if (data['week'] case final String week) result.week = week;
    if (data['readingSeconds'] case final int seconds) {
      if (seconds > 0) result.readingSeconds = seconds;
    }
    final notes = data['notes'];
    if (notes is Map<String, dynamic>) {
      for (final entry in notes.entries) {
        if (entry.value case final String note) result.notes[entry.key] = note;
      }
    }
    final places = data['places'];
    if (places is Map<String, dynamic>) {
      for (final entry in places.entries) {
        final parsed = ReadingPlace.parse(entry.value);
        if (parsed != null) result.places[entry.key] = parsed;
      }
    }
    return result;
  }
}

abstract final class LessonProgress {
  static Future<void> _pending = Future<void>.value();
  static String _preferenceKey(String uid) => 'learning.progress.$uid';

  static Future<LessonProgressSnapshot> load(String uid) async {
    await _pending;
    final preferences = await SharedPreferences.getInstance();
    return LessonProgressSnapshot.decode(
      preferences.getString(_preferenceKey(uid)),
    );
  }

  static Future<void> clearForAccount(String uid) => _queue(() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_preferenceKey(uid))) {
      throw StateError('Could not clear lesson progress.');
    }
  });

  static Future<void> update(
    String uid,
    void Function(LessonProgressSnapshot) change,
    void Function(LessonProgressSnapshot) onSaved,
  ) => _queue(() async {
    final preferences = await SharedPreferences.getInstance();
    final key = _preferenceKey(uid);
    final previous = preferences.getString(key);
    final state = LessonProgressSnapshot.decode(previous);
    change(state);
    final encoded = jsonEncode(state.toJson());
    if (encoded == previous) return;
    if (!await preferences.setString(key, encoded)) {
      // SharedPreferences caches changes in memory even on a failed write.
      await preferences.reload();
      throw StateError('Could not save your library.');
    }
    onSaved(state);
  });

  static Future<void> _queue(Future<void> Function() operation) {
    final result = _pending.then((_) => operation());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}
