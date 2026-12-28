import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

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
