import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_text.dart' show AppTextSize;
import 'recommendation_access.dart';

export '../theme/app_text.dart' show AppTextSize;

/// Persisted user preferences.
///
/// Every value here changes something the app actually does, and every Settings
/// row is backed by one of them. Toggles for capability the app doesn't have
/// yet (price alerts on a watchlist, a weekly digest) are deliberately absent
/// rather than shipped inert — a switch that flips and changes nothing is worse
/// than a shorter Settings screen.
class SettingsStore extends ChangeNotifier {
  SettingsStore._();

  static final SettingsStore instance = SettingsStore._();

  static const _kInAppAlerts = 'alerts_in_app';
  static const _kNewSignals = 'alerts_new_signals';
  static const _kPush = 'alerts_push';
  static const _kDisplayName = 'profile_display_name';
  static const _kTextSize = 'appearance_text_size';
  static const _kHaptics = 'interaction_haptics';

  bool _inAppAlerts = true;
  bool _newSignalAlerts = true;
  bool _pushEnabled = true;
  AppTextSize _textSize = AppTextSize.standard;
  bool _haptics = true;

  /// A device preference, independent of the visual motion setting.
  bool get haptics => _haptics;

  /// The user's chosen text size. Applied as a text scale over the whole app, so
  /// it affects Material's own widgets too, not just our typography tokens.
  AppTextSize get textSize => _textSize;

  /// The master gate on the in-app alerts list.
  bool get inAppAlerts => _inAppAlerts;

  /// Records an entry when the scanner returns a pick you haven't seen. Also
  /// decides whether new-pick and updated-pick push notifications are sent to
  /// this device.
  bool get newSignalAlerts => _newSignalAlerts;

  /// Whether this device is registered for push notifications at all. Turning
  /// it off unregisters the device with the backend (see `PushService`).
  bool get pushEnabled => _pushEnabled;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _inAppAlerts = prefs.getBool(_kInAppAlerts) ?? true;
    _newSignalAlerts = prefs.getBool(_kNewSignals) ?? true;
    _pushEnabled = prefs.getBool(_kPush) ?? true;
    _haptics = prefs.getBool(_kHaptics) ?? true;
    // Retired in Phase 3: the name now lives on the account, not the device.
    // Dropped rather than migrated, because it may belong to a previous
    // account that used this phone.
    if (prefs.containsKey(_kDisplayName)) await prefs.remove(_kDisplayName);
    if (prefs.containsKey('seen_signal_symbols')) {
      await prefs.remove('seen_signal_symbols');
    }
    final storedSize = prefs.getString(_kTextSize);
    _textSize = AppTextSize.values.firstWhere(
      (size) => size.name == storedSize,
      orElse: () => AppTextSize.standard,
    );
    notifyListeners();
  }

  Future<void> setTextSize(AppTextSize value) async {
    if (_textSize == value) return;
    _textSize = value;
    // Applied immediately — no restart, because the scale is read from this
    // notifier at the top of the widget tree.
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTextSize, value.name);
  }

  Future<void> setInAppAlerts(bool value) =>
      _set(_kInAppAlerts, value, () => _inAppAlerts = value);

  Future<void> setNewSignalAlerts(bool value) =>
      _set(_kNewSignals, value, () => _newSignalAlerts = value);

  Future<void> setPushEnabled(bool value) =>
      _set(_kPush, value, () => _pushEnabled = value);

  Future<void> setHaptics(bool value) =>
      _set(_kHaptics, value, () => _haptics = value);

  Future<void> _set(String key, bool value, VoidCallback apply) async {
    apply();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }
}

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

  List<Notice> _entries = const [];
  DateTime? _lastSeen;

  List<Notice> get entries => _entries;

  /// Drives the bell's "new" dot.
  bool get hasUnread =>
      _entries.isNotEmpty &&
      (_lastSeen == null || _entries.first.at.isAfter(_lastSeen!));

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getString(_seenKey);
    _lastSeen = seen == null ? null : DateTime.tryParse(seen);

    _entries = const [];
    try {
      final raw = prefs.getString(_key);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _entries = decoded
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
      if (_entries.any((entry) => _sameEvent(entry, notice))) continue;
      if (additions.any((entry) => _sameEvent(entry, notice))) continue;
      additions.add(notice);
    }
    if (additions.isEmpty) return;
    final sorted = [...additions, ..._entries]
      ..sort((a, b) => b.at.compareTo(a.at));
    _entries = sorted.take(_maxEntries).toList();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode(_entries.map((e) => e.toJson()).toList()),
      );
    } catch (_) {
      // Keep the in-memory entry and let the foreground banner proceed.
    }
  }

  /// Forgets every entry. Called when the account that owns them goes away.
  Future<void> clear() async {
    _entries = const [];
    _lastSeen = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    await prefs.remove(_seenKey);
  }

  /// Removes every entry of the given [kinds] and saves the result; other
  /// entries stay. Works on the saved list as well as the loaded one, so it is
  /// correct even if called before [load] has finished.
  Future<void> removeKinds(Set<NoticeKind> kinds) async {
    final kept = _entries.where((e) => !kinds.contains(e.kind)).toList();
    final changed = kept.length != _entries.length;
    _entries = kept;
    // The unread marker only means something while entries exist.
    if (changed && _entries.isEmpty) _lastSeen = null;
    if (changed) notifyListeners();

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
    if (_entries.isEmpty) return;
    final seen = _entries.first.at;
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

/// Signals with the same symbol can be published more than once. Use the
/// server ID when available and the symbol for older feeds.
class SeenSignalsStore {
  const SeenSignalsStore._();

  static const _key = 'seen_signal_ids_v2';
  static const _revisionsKey = 'seen_signal_revisions';
  static int _generation = 0;

  /// Forgets what was seen, so the next account starts from a fresh baseline.
  static Future<void> clear() async {
    _generation++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    await prefs.remove(_revisionsKey);
    await prefs.remove('seen_signal_symbols');
  }

  /// An empty successful reading counts as a baseline. Only a missing key
  /// means this is the first reading for the account.
  static Future<List<String>> diffAndRecord(
    Map<String, DateTime?> observations, {
    bool fromPush = false,
  }) async {
    final generation = _generation;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (generation != _generation) return const [];
      final saved = prefs.getStringList(_key);
      if (saved == null && fromPush) return const [];
      final known = <String>{...?saved};
      final raw = prefs.getString(_revisionsKey);
      final versions = <String, int?>{};
      if (saved != null && raw != null) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic>) {
            for (final item in decoded.entries) {
              if (item.value == null || item.value is int) {
                versions[item.key] = item.value as int?;
              }
            }
          }
        } on FormatException {
          // Seed the current revisions silently if the old map is unreadable.
        }
      }

      final fresh = <String>[];
      var changed = saved == null;
      for (final item in observations.entries) {
        final id = item.key;
        final version = item.value?.microsecondsSinceEpoch;
        final previous = versions[id];
        final first = known.add(id);
        final tracked = versions.containsKey(id);
        final newer =
            version != null && (previous == null || version > previous);
        if (!first && tracked && !newer) continue;
        // Older installations stored only IDs. Their first versioned reading
        // establishes a baseline without announcing every historical edit.
        if (first || (tracked && newer)) fresh.add(id);
        versions[id] = version;
        changed = true;
      }
      if (!changed) return const [];
      await Future.wait([
        if (saved == null || known.length != saved.length)
          prefs.setStringList(_key, known.toList()),
        prefs.setString(_revisionsKey, jsonEncode(versions)),
      ]);
      return saved == null || generation != _generation ? const [] : fresh;
    } catch (_) {
      return const [];
    }
  }
}
