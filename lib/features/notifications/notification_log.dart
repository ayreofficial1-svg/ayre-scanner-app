import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/features/recommendations/access/recommendation_access.dart';
import 'package:ayre_scanner/features/settings/settings_store.dart';

/// [signal] is a new scanner pick; [revised] is a pick that was already
/// announced and has since changed; [exit] is a call to exit a pick;
/// [general] is a custom message the team sent to everyone's phone.
///
/// New kinds are only ever appended: entries are stored by name, so older
/// saved entries keep loading.
enum NoticeKind { signal, general, revised, exit }

/// One entry in the alerts list.
class Notice {
  const Notice({
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    this.signalKey,
    this.revisedAt,
  });

  final NoticeKind kind;
  final String title;
  final String body;
  final DateTime at;
  final String? signalKey;
  final DateTime? revisedAt;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'title': title,
    'body': body,
    'at': at.toIso8601String(),
    'signalKey': ?signalKey,
    'revisedAt': ?revisedAt?.toUtc().toIso8601String(),
  };

  static Notice? tryParse(Map<String, dynamic> json) {
    final at = DateTime.tryParse(json['at']?.toString() ?? '');
    final kindName = json['kind']?.toString();
    NoticeKind? kind;
    for (final candidate in NoticeKind.values) {
      if (candidate.name == kindName) kind = candidate;
    }
    if (at == null || kind == null) return null;
    return Notice(
      kind: kind,
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      at: at,
      signalKey: json['signalKey']?.toString(),
      revisedAt: DateTime.tryParse(json['revisedAt']?.toString() ?? ''),
    );
  }
}

/// The reverse-chronological list behind the header's notification bell.
///
/// Entries come from things that genuinely happened while you were using the
/// app — a scanner pick you hadn't seen — and
/// each class is gated by its matching switch in Settings, so turning one off
/// visibly stops that kind of entry. Nothing here is seeded or sample data.
class NotificationLog extends ChangeNotifier {
  NotificationLog._();

  static final NotificationLog instance = NotificationLog._();

  static const _key = 'alerts_log';
  static const _seenKey = 'alerts_log_seen';
  static const _maxEntries = 40;
  static const _dedupeWindow = Duration(minutes: 10);

  /// The kinds of entry that name a pick, its levels or an exit. They are kept
  /// out of the list, and removed from it, while recommendations are locked.
  static const Set<NoticeKind> recommendationKinds = {
    NoticeKind.signal,
    NoticeKind.revised,
    NoticeKind.exit,
  };

  final _items = ValueNotifier<List<Notice>>(const []);
  DateTime? _lastSeen;

  List<Notice> get entries => _items.value;

  // Opening the history clears the bell, but the rows and their visit-time
  // New badges stay unchanged. Only publish actual changes to the list here.
  ValueListenable<List<Notice>> get entriesListenable => _items;
  DateTime? get lastSeen => _lastSeen;

  /// Drives the bell's "new" dot.
  bool get hasUnread =>
      entries.isNotEmpty &&
      (_lastSeen == null || entries.first.at.isAfter(_lastSeen!));

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getString(_seenKey);
    _lastSeen = seen == null ? null : DateTime.tryParse(seen);

    List<Notice> loaded = const [];
    try {
      final raw = prefs.getString(_key);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          loaded = decoded
              .whereType<Map<String, dynamic>>()
              .map(Notice.tryParse)
              .whereType<Notice>()
              .take(_maxEntries)
              .toList()
            ..sort((a, b) => b.at.compareTo(a.at));
        }
      }
    } on FormatException {
      await prefs.remove(_key);
    }
    _items.value = loaded;
    notifyListeners();
  }

  bool _allows(NoticeKind kind) {
    // Nothing that names a pick is recorded while recommendations are locked.
    if (recommendationKinds.contains(kind) &&
        RecommendationAccess.instance.isLocked) {
      return false;
    }
    final settings = SettingsStore.instance;
    if (!settings.inAppAlerts) return false;
    return switch (kind) {
      NoticeKind.signal => settings.newSignalAlerts,
      NoticeKind.revised => settings.newSignalAlerts,
      NoticeKind.exit => true,
      NoticeKind.general => true,
    };
  }

  bool _sameEvent(Notice entry, Notice notice) {
    if (entry.kind != notice.kind) return false;
    final closeInTime = notice.at.difference(entry.at).abs() < _dedupeWindow;
    if (notice.signalKey != null && entry.signalKey != null) {
      if (entry.signalKey != notice.signalKey) return false;
      if (notice.kind == NoticeKind.signal) return true;
      if (notice.kind == NoticeKind.revised) {
        // A push may describe the same edit differently from the board.
        final a = entry.revisedAt;
        final b = notice.revisedAt;
        return a != null && b != null ? a.isAtSameMomentAs(b) : closeInTime;
      }
    }
    return entry.title == notice.title &&
        entry.body == notice.body &&
        closeInTime;
  }

  Future<void> add(Notice notice) => addAll([notice]);

  Future<void> addAll(Iterable<Notice> notices) async {
    final additions = <Notice>[];
    for (final notice in notices) {
      if (!_allows(notice.kind)) continue;
      if (entries.any((entry) => _sameEvent(entry, notice))) continue;
      if (additions.any((entry) => _sameEvent(entry, notice))) continue;
      additions.add(notice);
    }
    if (additions.isEmpty) return;
    final sorted = [...additions, ...entries]
      ..sort((a, b) => b.at.compareTo(a.at));
    _items.value = sorted.take(_maxEntries).toList();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode(entries.map((e) => e.toJson()).toList()),
      );
    } catch (_) {
      // Keep the in-memory entry and let the foreground banner proceed.
    }
  }

  /// Forgets every entry. Called when the account that owns them goes away.
  Future<void> clear() async {
    _lastSeen = null;
    _items.value = const [];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    await prefs.remove(_seenKey);
  }

  /// Removes every entry of the given [kinds] and saves the result; other
  /// entries stay. Works on the saved list as well as the loaded one, so it is
  /// correct even if called before [load] has finished.
  Future<void> removeKinds(Set<NoticeKind> kinds) async {
    final kept = entries.where((e) => !kinds.contains(e.kind)).toList();
    if (kept.length != entries.length) {
      // The unread marker only means something while entries exist.
      if (kept.isEmpty) _lastSeen = null;
      _items.value = kept;
      notifyListeners();
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final names = kinds.map((k) => k.name).toSet();
      final raw = prefs.getString(_key);
      var storedEmpty = raw == null;
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final storedKept = decoded
              .where((e) => !(e is Map && names.contains(e['kind'])))
              .toList();
          if (storedKept.length != decoded.length) {
            if (storedKept.isEmpty) {
              await prefs.remove(_key);
            } else {
              await prefs.setString(_key, jsonEncode(storedKept));
            }
          }
          storedEmpty = storedKept.isEmpty;
        }
      }
      if (storedEmpty) await prefs.remove(_seenKey);
    } catch (_) {
      // Best-effort, like the other clean-up helpers.
    }
  }

  Future<void> markAllSeen() async {
    if (!hasUnread) return;
    final seen = entries.first.at;
    _lastSeen = seen;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_lastSeen == seen) {
        await prefs.setString(_seenKey, seen.toIso8601String());
      }
    } catch (_) {
      // Retain the in-memory marker.
    }
  }
}
