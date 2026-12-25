import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/learning_library.dart' show openLesson;
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_haptics.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_sheet.dart';
import '../widgets/figure.dart' show formatDisplayDate;
import '../widgets/state_views.dart' show AyreBusyIndicator;
import 'learn_art.dart';
import 'learn_design.dart';
import 'learning_repository.dart';
import 'story_choice.dart';

typedef _Draft = ({String title, String note, String? emotion});

const _emotions = ['Calm', 'FOMO', 'Fear', 'Overconfidence', 'Frustration'];

// Keep existing stored values compatible with earlier entries.
String _emotionLabel(String value) => switch (value) {
  'FOMO' => 'Afraid of missing out',
  'Fear' => 'Worried',
  'Overconfidence' => 'Overconfident',
  'Frustration' => 'Frustrated',
  _ => value,
};

Future<void> clearTradeJournalForAccount(String uid) =>
    _JournalStore.clear(uid);

/// A recap is a starting point. Only a confirmed entry goes into the journal.
Future<void> saveLessonTakeaway(
  BuildContext context,
  String title,
  String takeaway,
) async {
  final uid = AuthService.instance.currentUser?.uid;
  void notice(String text) {
    if (!context.mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(text)),
      snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
    );
  }

  if (uid == null || !_JournalStore.isActiveAccount(uid)) {
    notice('Sign in to keep a journal on this device.');
    return;
  }
  final draft = await showAyreSheet<_Draft>(
    context: context,
    builder: (_) => _EntryEditor(
      uid: uid,
      original: null,
      lessonTitle: title,
      takeaway: takeaway,
    ),
  );
  if (draft == null || !_JournalStore.isActiveAccount(uid)) return;
  try {
    await _JournalStore.update(
      uid,
      (entries) => _JournalStore.prepend(entries, draft),
    );
    if (_JournalStore.isActiveAccount(uid)) {
      if (context.mounted) AppHaptics.success(context);
      notice('Saved in your journal on this device');
    }
  } catch (_) {
    if (_JournalStore.isActiveAccount(uid)) {
      notice('Couldn’t save your journal entry.');
    }
  }
}

class TradeJournalLab extends StatelessWidget {
  const TradeJournalLab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([auth.phase, auth.user]),
      builder: (context, _) {
        final uid = auth.currentUser?.uid;
        if (uid == null || auth.phase.value != AuthPhase.signedIn) {
          return Text(
            'Sign in to use your journal on this device.',
            style: AppTypo.body(context.tokens),
          );
        }
        return _AccountJournal(key: ValueKey(uid), uid: uid);
      },
    );
  }
}

class _AccountJournal extends StatefulWidget {
  const _AccountJournal({super.key, required this.uid});

  final String uid;

  @override
  State<_AccountJournal> createState() => _AccountJournalState();
}

class _AccountJournalState extends State<_AccountJournal> {
  static const _pageSize = 5;

  List<_JournalEntry>? _entries;
  final _search = TextEditingController();
  int _visibleEntries = _pageSize;
  bool _editing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _JournalStore.revision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    _JournalStore.revision.removeListener(_load);
    _search.dispose();
    super.dispose();
  }

  bool get _isCurrent => mounted && _JournalStore.isActiveAccount(widget.uid);

  Future<void> _load() async {
    try {
      final entries = await _JournalStore.read(widget.uid);
      if (_isCurrent) {
        setState(() {
          _entries = entries;
          _error = null;
        });
      }
    } catch (_) {
      if (_isCurrent) {
        setState(() => _error = 'The journal couldn’t be loaded.');
      }
    }
  }

  Future<void> _edit({_JournalEntry? original, bool weekly = false}) async {
    if (_editing) return;
    setState(() {
      _editing = true;
      _error = null;
    });
    try {
      final draft = await showAyreSheet<_Draft>(
        context: context,
        builder: (_) =>
            _EntryEditor(original: original, uid: widget.uid, weekly: weekly),
      );
      if (!_isCurrent || draft == null) return;
      final entries = await _JournalStore.update(widget.uid, (entries) {
        if (original != null) {
          final index = entries.indexWhere(
            (item) => item.at.isAtSameMomentAs(original.at),
          );
          if (index == -1 ||
              entries[index].note != original.note ||
              entries[index].emotion != original.emotion ||
              entries[index].title != original.title) {
            throw StateError('This entry changed while it was open.');
          }
          entries[index] = _JournalEntry(
            at: original.at,
            title: draft.title,
            note: draft.note,
            emotion: draft.emotion,
          );
          return entries;
        }
        return _JournalStore.prepend(entries, draft);
      });
      if (mounted && _JournalStore.isActiveAccount(widget.uid)) {
        AppHaptics.success(context);
        setState(() {
          _entries = entries;
          _search.clear();
          if (original == null) _visibleEntries = _pageSize;
        });
      }
    } catch (_) {
      if (_isCurrent) {
        setState(() => _error = 'The journal entry couldn’t be saved.');
      }
    } finally {
      if (_isCurrent) setState(() => _editing = false);
    }
  }

  Future<void> _delete(_JournalEntry entry) async {
    if (_editing) return;
    setState(() {
      _editing = true;
      _error = null;
    });
    try {
      final confirmed = await showAyreSheet<bool>(
        context: context,
        builder: (context) => AyreSheet(
          title: 'Delete journal entry?',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AyreText(entry.title, style: AppTypo.reading(context.tokens)),
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: 'Delete entry',
                kind: AyreButtonKind.destructive,
                onPressed: () => Navigator.pop(context, true),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      );
      if (!_isCurrent || confirmed != true) return;
      final entries = await _JournalStore.update(widget.uid, (entries) {
        return entries
            .where((item) => !item.at.isAtSameMomentAs(entry.at))
            .toList();
      });
      if (_isCurrent) setState(() => _entries = entries);
    } catch (_) {
      if (_isCurrent) {
        setState(() => _error = 'The journal entry couldn’t be deleted.');
      }
    } finally {
      if (_isCurrent) setState(() => _editing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final entries = _entries;
    final error = _error;
    if (entries == null && error == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpace.s13),
          child: AyreBusyIndicator(semanticsLabel: 'Loading journal'),
        ),
      );
    }

    final query = _search.text.trim().toLowerCase();
    final matches = (entries ?? const <_JournalEntry>[]).where(
      (entry) =>
          entry.title.toLowerCase().contains(query) ||
          entry.note.toLowerCase().contains(query) ||
          _emotionLabel(entry.emotion ?? '').toLowerCase().contains(query) ||
          (entry.emotion?.toLowerCase().contains(query) ?? false),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Record a decision and what you learned. Entries stay on this device for your account. Leave out sensitive details.',
          style: AppTypo.reading(t),
        ),
        if (entries != null) ...[
          const SizedBox(height: 12),
          AyreButton(
            label: 'New entry',
            onPressed: _editing ? null : () => _edit(),
          ),
          TextButton.icon(
            icon: const AyreIcon(AyreGlyph.history),
            onPressed: _editing ? null : () => _edit(weekly: true),
            label: const Text('Reflect on this week'),
          ),
        ],
        LearnDisclosure(
          title: 'Where notes are kept',
          subtitle: 'Saved on this device for this account',
          child: Text(
            "Investee keeps your notes in the app’s own stored preferences, and it doesn’t add any extra encryption of its own. If you sign out, your entries are kept so they’re still here when you come back. They don’t sync through Investee. If you want an entry gone from this device, delete it below. If you delete your account here, this journal is cleared from this device too. Clearing the app’s data can also wipe out your notes.",
            style: AppTypo.reading(t),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpace.xs),
          LearnFieldError(error),
        ],
        const SizedBox(height: AppSpace.s13),
        if (entries == null)
          AyreButton(
            label: 'Try again',
            onPressed: () {
              setState(() => _error = null);
              _load();
            },
          )
        else ...[
          if (entries.isEmpty) ...[
            const SizedBox(
              height: 115,
              child: LearnArt(subject: 'psychology', concept: 'trade_journal'),
            ),
            const SizedBox(height: AppSpace.s13),
            Text('A place for your observations', style: AppTypo.rowLabel(t)),
            Text(
              'You can write about a real decision you made, or about a made-up example.',
              style: AppTypo.reading(t),
            ),
          ] else ...[
            TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() => _visibleEntries = _pageSize),
              decoration: InputDecoration(
                prefixIcon: const AyreIcon(AyreGlyph.search),
                hintText: 'Search notes or emotions',
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const AyreIcon(AyreGlyph.close),
                        onPressed: () => setState(() {
                          _search.clear();
                          _visibleEntries = _pageSize;
                        }),
                      ),
              ),
            ),
            const SizedBox(height: AppSpace.s13),
            if (matches.isEmpty)
              Text('No entries match your search.', style: AppTypo.body(t)),
            for (final entry in matches.take(_visibleEntries))
              Padding(
                key: ValueKey(entry.at),
                padding: const EdgeInsets.only(bottom: 12),
                child: LearnCanvas(
                  child: LearnDisclosure(
                    title: entry.title,
                    subtitle: [
                      formatDisplayDate(entry.at.toLocal()),
                      if (entry.emotion case final emotion?) _emotionLabel(emotion),
                    ].join(' · '),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AyreText(
                          entry.note,
                          selectable: true,
                          style: LearnColors.of(context).reading,
                        ),
                        if (entry.emotion case final emotion?)
                          _EmotionLesson(emotion: emotion),
                        Wrap(
                          spacing: AppSpace.s8,
                          children: [
                            TextButton(
                              onPressed: _editing
                                  ? null
                                  : () => _edit(original: entry),
                              child: const Text('Edit entry'),
                            ),
                            TextButton(
                              onPressed: _editing ? null : () => _delete(entry),
                              child: Text(
                                'Delete entry',
                                style: AppTypo.body(t, color: t.warningInk),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (matches.length > _visibleEntries)
              TextButton(
                onPressed: () => setState(() => _visibleEntries += _pageSize),
                child: const Text('Show more entries'),
              ),
          ],
        ],
      ],
    );
  }
}

class _EmotionLesson extends StatelessWidget {
  const _EmotionLesson({required this.emotion});

  final String emotion;

  @override
  Widget build(BuildContext context) {
    final topic = switch (emotion) {
      'Overconfidence' => 'confirmation_bias',
      'Calm' => 'outcome_bias',
      'Frustration' => 'losing_streak',
      _ => 'behavior_scenarios',
    };
    final lesson = LearningScope.maybeOf(context)?.find(topic);
    if (lesson == null) return const SizedBox.shrink();
    return LearnRow(
      title: lesson.title,
      subtitle: 'Related reading · ${lesson.minutes} min',
      onTap: () => openLesson(
        context,
        lesson,
        resume: !LearningScope.of(context).explored(lesson),
      ),
    );
  }
}

class _EntryEditor extends StatefulWidget {
  const _EntryEditor({
    required this.original,
    required this.uid,
    this.checklist,
    this.weekly = false,
    this.lessonTitle,
    this.takeaway,
  });

  final bool weekly;

  final String? checklist;
  final String? lessonTitle;
  final String? takeaway;

  final _JournalEntry? original;
  final String uid;

  @override
  State<_EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<_EntryEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text:
        widget.original?.title ??
        widget.lessonTitle?.characters.take(100).toString() ??
        (widget.weekly
            ? 'Weekly reflection'
            : widget.checklist == null
            ? ''
            : 'My review'),
  );
  late final _note = TextEditingController(
    text:
        widget.original?.note ??
        widget.checklist ??
        widget.takeaway?.characters.take(1400).toString(),
  );
  late String? _emotion = widget.original?.emotion;
  static const _prompts = [
    'What do I want to remember from this lesson?',
    'What did I expect to happen?',
    'What changed the way I see this?',
    'How did I feel in the moment?',
    'What would I pay attention to next time?',
    'Which feeling showed up most often this week, and what changed when it showed up?',
  ];
  late int _prompt = widget.weekly
      ? _prompts.length - 1
      : widget.takeaway != null
      ? 0
      : widget.checklist != null
      ? 4
      : 1;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_JournalStore.isActiveAccount(widget.uid)) return;
    if (_form.currentState?.validate() != true) return;
    Navigator.pop(context, (
      title: _title.text.trim().isEmpty
          ? _prompts[_prompt]
          : _title.text.trim(),
      note: _note.text.trim(),
      emotion: _emotion,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([auth.phase, auth.user]),
      builder: (context, child) => _JournalStore.isActiveAccount(widget.uid)
          ? child!
          : const AyreSheet(child: Text('This session has ended.')),
      child: _formSheet(),
    );
  }

  Widget _formSheet() {
    return AyreSheet(
      title: widget.original != null
          ? 'Edit entry'
          : widget.takeaway != null
          ? 'Write my takeaway'
          : widget.weekly
          ? 'Weekly reflection'
          : 'New journal entry',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: AppMotion.resize(
                context,
                duration: AppMotion.controlChange,
                curve: AppMotion.ease,
                alignment: Alignment.topCenter,
                child: AyreText(
                  _prompts[_prompt],
                  key: ValueKey(_prompt),
                  style: LearnColors.of(context).sectionTitle,
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () =>
                    setState(() => _prompt = (_prompt + 1) % _prompts.length),
                child: const Text('Another prompt'),
              ),
            ),
            TextFormField(
              controller: _note,
              decoration: InputDecoration(
                labelText: widget.takeaway == null
                    ? 'Your note'
                    : 'Your takeaway',
                hintText: 'One sentence is enough.',
              ),
              minLines: 3,
              maxLines: 7,
              maxLength: 1600,
              textCapitalization: TextCapitalization.sentences,
              errorBuilder: (context, message) => LearnFieldError(message),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a note.'
                  : null,
            ),
            const SizedBox(height: AppSpace.xs),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Title (optional)',
                helperText:
                    'If you leave the title empty, the prompt that was showing becomes the title.',
                helperMaxLines: 4,
              ),
              maxLength: 100,
              textCapitalization: TextCapitalization.sentences,
            ),
            Text(
              'How did it feel? (optional)',
              style: AppTypo.rowLabel(context.tokens),
            ),
            Text(
              'If a feeling influenced what you did, describe how.',
              style: LearnColors.of(context).meta,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final emotion in _emotions)
                  StoryChoice(
                    label: _emotionLabel(emotion),
                    idleColor: LearnColors.of(context).sheetOption,
                    selected: _emotion == emotion,
                    onTap: () => setState(() {
                      _emotion = _emotion == emotion ? null : emotion;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              'This is saved only on this device. Please leave out sensitive details.',
              style: LearnColors.of(context).meta,
            ),
            const SizedBox(height: AppSpace.xs),
            AyreButton(label: 'Save entry', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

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

const _promptNames = [
  'My plan', 'Evidence', 'Orders', 'Money at risk', 'Shared risks', 'Pressure',
];
const _prompts = [
  'What is my plan, and what led me to it?',
  'What would I have to see to change my mind about this?',
  'If the price suddenly jumps, how might my order get filled (executed)?',
  'How much am I putting at risk, counting costs and the chance of a gap (the price jumping from one level to another without trading in between)?',
  'Could several of my positions all move the same way at the same time?',
  'Am I feeling rushed, or trying to make back a loss?',
];
const _states = ['Considered', 'Needs review'];

class ReviewChecklist extends StatelessWidget {
  const ReviewChecklist({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([auth.phase, auth.user]),
      builder: (context, _) {
        final uid = auth.currentUser?.uid;
        if (uid == null || !_JournalStore.isActiveAccount(uid)) {
          return const Text('Sign in to keep a checklist on this device.');
        }
        return _AccountChecklist(key: ValueKey(uid), uid: uid);
      },
    );
  }
}

class _AccountChecklist extends StatefulWidget {
  const _AccountChecklist({super.key, required this.uid});

  final String uid;

  @override
  State<_AccountChecklist> createState() => _AccountChecklistState();
}

class _AccountChecklistState extends State<_AccountChecklist> {
  List<String>? _marks;
  int _index = 0;
  bool _single = false;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _JournalStore.checklistRevision.addListener(_refreshMarks);
    _load();
  }

  @override
  void dispose() {
    _JournalStore.checklistRevision.removeListener(_refreshMarks);
    super.dispose();
  }

  void _refreshMarks() {
    if (!_busy) _load();
  }

  Future<void> _load() async {
    try {
      final marks = await _JournalStore.readMarks(widget.uid);
      if (!mounted) return;
      setState(() {
        if (_marks == null) {
          final remaining = marks.indexOf('');
          _index = remaining < 0 ? 0 : remaining;
        }
        _marks = marks;
        _message = null;
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'Couldn’t load your checklist.');
    }
  }

  Future<void> _save({int? index, String value = ''}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final updated = await _JournalStore.writeMarks(
        widget.uid,
        index: index,
        value: value,
      );
      if (!mounted) return;
      setState(() {
        _marks = updated;
        _message = null;
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'Couldn’t save your changes.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _attach() async {
    if (_busy) return;
    setState(() => _busy = true);
    final summary = [
      for (final (i, mark) in _marks!.indexed)
        if (mark.isNotEmpty) '${_promptNames[i]}\n${_prompts[i]}\n$mark',
    ].join('\n\n');
    try {
      final draft = await showAyreSheet<_Draft>(
        context: context,
        builder: (_) =>
            _EntryEditor(original: null, uid: widget.uid, checklist: summary),
      );
      if (!mounted || draft == null) return;
      await _JournalStore.update(
        widget.uid,
        (entries) => _JournalStore.prepend(entries, draft),
      );
      if (mounted && _JournalStore.isActiveAccount(widget.uid)) {
        AppHaptics.success(context);
        setState(() => _message = 'Copy saved in your journal');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'Couldn’t add this to your journal.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final marks = _marks;
    final c = LearnColors.of(context);
    if (marks == null) {
      return _message == null
          ? const Center(
              child: AyreBusyIndicator(semanticsLabel: 'Loading checklist'),
            )
          : AyreButton(label: 'Reload checklist', onPressed: _load);
    }
    final considered = marks.where((m) => m == _states.first).length;
    final flagged = marks.where((m) => m == _states.last).length;
    final hasMarks = considered + flagged > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Semantics(
          liveRegion: true,
          child: AyreText(
            '$considered considered · $flagged to review',
            style: c.sectionTitle,
          ),
        ),
        Text(
          "Choose “Considered” when you’ve thought it through, or “Needs review” if you want to come back to it later. Your marks stay on this device.",
          style: c.reading,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => setState(() => _single = !_single),
            child: Text(_single ? 'Show all prompts' : 'One prompt at a time'),
          ),
        ),
        if (_single)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous prompt',
                icon: const AyreIcon(AyreGlyph.back),
                onPressed: _index == 0 ? null : () => setState(() => _index--),
              ),
              AyreText('Prompt ${_index + 1} of ${_prompts.length}', style: c.meta),
              IconButton(
                tooltip: 'Next prompt',
                icon: const AyreIcon(AyreGlyph.forward),
                onPressed: _index == _prompts.length - 1
                    ? null
                    : () => setState(() => _index++),
              ),
            ],
          ),
        for (final (i, prompt) in _prompts.indexed)
          if (!_single || i == _index)
            _CheckRow(
              key: ValueKey(i),
              title: '${i + 1}. ${_promptNames[i]}',
              prompt: prompt,
              mark: marks[i],
              onTap: _busy
                  ? null
                  : (value) =>
                        _save(index: i, value: marks[i] == value ? '' : value),
            ),
        if (_message case final message?)
          Semantics(liveRegion: true, child: Text(message, style: c.reading)),
        if (hasMarks) ...[
          AyreButton(
            label: 'Add to journal',
            onPressed: _busy ? null : _attach,
          ),
          TextButton(
            onPressed: _busy ? null : () => _save(),
            child: const Text('Clear marks'),
          ),
        ],
      ],
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    super.key,
    required this.title,
    required this.prompt,
    required this.mark,
    this.onTap,
  });

  final String title;
  final String prompt;
  final String mark;
  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final flagged = mark == _states.last;
    final accent = flagged ? c.gold : c.forest;
    final idle = mark.isEmpty ? c.track : c.surface;
    // Either mark fades back through the unmarked surface when cleared.
    final target = mark.isEmpty ? 0.0 : (flagged ? -1.0 : 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: target),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.buttonPress,
      curve: AppMotion.ease,
      builder: (context, value, contents) {
        final tint = c.tint(value < 0 ? 'risk' : 'market');
        return Container(
          decoration: BoxDecoration(
            color: Color.lerp(c.surface, tint, value.abs()),
            borderRadius: AppShape.field,
          ),
          padding: const EdgeInsets.all(15),
          child: contents,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AyreText(title, style: c.label.copyWith(color: mark.isEmpty ? c.ink : accent)),
          const SizedBox(height: 6),
          AyreText(prompt, style: c.reading),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (index, value) in _states.indexed)
                Semantics(
                  selected: mark == value,
                  child: FilledButton.icon(
                    onPressed: onTap == null ? null : () => onTap!(value),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      backgroundColor: mark == value ? c.accent : idle,
                      foregroundColor: mark == value ? c.onAccent : c.ink,
                    ).copyWith(side: c.optionFocus(selected: mark == value)),
                    icon: mark == value
                        ? AyreIcon(
                            index == 0 ? AyreGlyph.check : AyreGlyph.flag,
                            size: 18,
                            color: c.onAccent,
                          )
                        : Icon(
                            Icons.radio_button_unchecked,
                            size: 18,
                            color: c.muted,
                          ),
                    label: Text(value),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
