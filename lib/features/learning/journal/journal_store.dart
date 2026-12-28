part of 'learning_journal.dart';

class _JournalEntry {
  const _JournalEntry({
    required this.at,
    required this.title,
    required this.note,
    this.emotion,
  });

  final DateTime at;
  final String title;
  final String note;
  final String? emotion;

  static _JournalEntry? parse(Object? value) {
    if (value is! Map) return null;
    if (value case {
      'at': final String at,
      'title': final String title,
      'note': final String note,
    }) {
      final time = DateTime.tryParse(at);
      if (time != null) {
        final emotion = value['emotion'];
        return _JournalEntry(
          at: time,
          title: title,
          note: note,
          emotion: emotion is String && _emotions.contains(emotion)
              ? emotion
              : null,
        );
      }
    }
    return null;
  }

  Map<String, String> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'title': title,
    'note': note,
    'emotion': ?emotion,
  };
}

abstract final class _JournalStore {
  static Future<void> _writes = Future<void>.value();
  static final revision = ValueNotifier<int>(0);
  static final checklistRevision = ValueNotifier<int>(0);

  static String _key(String uid) => 'learning_trade_journal_v1::$uid';

  static String _marksKey(String uid) => 'learning_review_v1::$uid';

  static List<_JournalEntry> prepend(
    List<_JournalEntry> entries,
    _Draft draft,
  ) {
    var at = DateTime.now().toUtc();
    if (entries.isNotEmpty && !at.isAfter(entries.first.at)) {
      at = entries.first.at.add(const Duration(microseconds: 1));
    }
    return [
      _JournalEntry(
        at: at,
        title: draft.title,
        note: draft.note,
        emotion: draft.emotion,
      ),
      ...entries,
    ];
  }

  static Future<List<String>> readMarks(String uid) async {
    await _writes;
    final prefs = await SharedPreferences.getInstance();
    if (!isActiveAccount(uid)) throw StateError('The account changed');
    return _marks(prefs, uid);
  }

  static List<String> _marks(SharedPreferences prefs, String uid) {
    final saved = prefs.getStringList(_marksKey(uid)) ?? const [];
    return List.generate(
      _prompts.length,
      (i) => i < saved.length && _states.contains(saved[i]) ? saved[i] : '',
    );
  }

  // The lesson and the standalone checklist can both be mounted. Apply only
  // the edited row, on the same queue as journal changes and account deletion.
  static Future<List<String>> writeMarks(
    String uid, {
    int? index,
    String value = '',
  }) {
    final write = _writes.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      if (!isActiveAccount(uid)) throw StateError('The account changed');
      final marks = index == null
          ? List.filled(_prompts.length, '')
          : (_marks(prefs, uid)..[index] = value);
      final saved = marks.every((mark) => mark.isEmpty)
          ? await prefs.remove(_marksKey(uid))
          : await prefs.setStringList(_marksKey(uid), marks);
      if (!saved) {
        await prefs.reload();
        throw StateError('Could not save the checklist');
      }
      checklistRevision.value++;
      return marks;
    });
    _writes = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }

  static Future<void> clear(String uid) {
    final write = _writes.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      final removed = await Future.wait([
        preferences.remove(_key(uid)),
        preferences.remove(_marksKey(uid)),
      ]);
      if (removed.contains(false)) {
        throw StateError('Could not clear the journal');
      }
      revision.value++;
      checklistRevision.value++;
    });
    _writes = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }

  static bool isActiveAccount(String uid) {
    final auth = AuthService.instance;
    return auth.phase.value == AuthPhase.signedIn &&
        auth.currentUser?.uid == uid;
  }

  static List<_JournalEntry> _decode(String? raw) {
    if (raw == null) return [];
    final entries = jsonDecode(raw);
    if (entries is! List) throw const FormatException('Invalid journal data');
    return entries.map(_JournalEntry.parse).whereType<_JournalEntry>().toList();
  }

  static Future<List<_JournalEntry>> read(String uid) async {
    await _writes;
    final preferences = await SharedPreferences.getInstance();
    if (!isActiveAccount(uid)) throw StateError('The account changed');
    return _decode(preferences.getString(_key(uid)));
  }

  static Future<List<_JournalEntry>> update(
    String uid,
    List<_JournalEntry> Function(List<_JournalEntry>) change,
  ) {
    // Read and write in the same queue so two open journal views cannot
    // overwrite each other’s entries with older data.
    final write = _writes.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      if (!isActiveAccount(uid)) throw StateError('The account changed');
      final key = _key(uid);
      final entries = change(_decode(preferences.getString(key)));
      final saved = entries.isEmpty
          ? await preferences.remove(key)
          : await preferences.setString(key, jsonEncode(entries));
      if (!saved) {
        await preferences.reload();
        throw StateError('Could not save journal');
      }
      revision.value++;
      return entries;
    });
    _writes = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }
}
