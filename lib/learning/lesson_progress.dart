import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LessonProgressSnapshot {
  const LessonProgressSnapshot({this.completed = const {}, this.lastOpened});

  final Set<String> completed;
  final String? lastOpened;
}

/// Stores learning progress on this device, separately for each account.
abstract final class LessonProgress {
  static final revisions = ValueNotifier<int>(0);

  static Future<void> _pending = Future<void>.value();

  static String _preferenceKey(String uid) => 'learning.progress.$uid';

  static Future<LessonProgressSnapshot> load(String? uid) async {
    if (uid == null || uid.isEmpty) return const LessonProgressSnapshot();
    await _pending;
    try {
      final preferences = await SharedPreferences.getInstance();
      return _read(preferences, uid);
    } catch (_) {
      return const LessonProgressSnapshot();
    }
  }

  static Future<void> noteOpened(String? uid, String key) => _update(
    uid,
    key,
    (previous) => previous.lastOpened == key
        ? previous
        : LessonProgressSnapshot(
            completed: previous.completed,
            lastOpened: key,
          ),
  );

  static Future<void> markComplete(String? uid, String key) => _update(
    uid,
    key,
    (previous) => previous.completed.contains(key)
        ? previous
        : LessonProgressSnapshot(
            completed: {...previous.completed, key},
            lastOpened: previous.lastOpened,
          ),
  );

  static Future<void> clearForAccount(String uid) async {
    if (uid.isEmpty) return;
    await _queue(() async {
      final preferences = await SharedPreferences.getInstance();
      if (!await preferences.remove(_preferenceKey(uid))) {
        throw StateError('Could not clear lesson progress.');
      }
      revisions.value++;
    });
  }

  static Future<void> _update(
    String? uid,
    String key,
    LessonProgressSnapshot Function(LessonProgressSnapshot) update,
  ) async {
    if (uid == null || uid.isEmpty || key.isEmpty) return;
    await _queue(() async {
      final preferences = await SharedPreferences.getInstance();
      final previous = _read(preferences, uid);
      final next = update(previous);
      if (identical(previous, next)) return;
      final saved = await preferences.setString(
        _preferenceKey(uid),
        jsonEncode({
          'completed': next.completed.toList(),
          'lastOpened': next.lastOpened,
        }),
      );
      if (!saved) throw StateError('Could not save lesson progress.');
      revisions.value++;
    });
  }

  static Future<void> _queue(Future<void> Function() operation) {
    final result = _pending.then((_) => operation());
    // Later operations still run if a save fails. The original caller gets
    // that failure through the returned future.
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  static LessonProgressSnapshot _read(
    SharedPreferences preferences,
    String uid,
  ) {
    final raw = preferences.getString(_preferenceKey(uid));
    if (raw == null) return const LessonProgressSnapshot();
    try {
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) return const LessonProgressSnapshot();
      final completed = data['completed'];
      final lastOpened = data['lastOpened'];
      return LessonProgressSnapshot(
        completed: completed is List
            ? Set.unmodifiable(completed.whereType<String>())
            : const {},
        lastOpened: lastOpened is String ? lastOpened : null,
      );
    } on FormatException {
      return const LessonProgressSnapshot();
    }
  }
}
