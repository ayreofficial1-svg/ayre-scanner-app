import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/learning_library.dart' show openLesson;
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_sheet.dart';
import 'learn_art.dart';
import 'learn_design.dart';
import 'learning_repository.dart';
import 'story_choice.dart';

typedef _Draft = ({String title, String note, String? emotion});

const _emotions = ['Calm', 'FOMO', 'Fear', 'Overconfidence', 'Frustration'];

Future<void> clearTradeJournalForAccount(String uid) => _JournalStore.clear(uid);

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
        setState(() => _error = 'The journal could not be loaded.');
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
        builder: (_) => _EntryEditor(original: original, uid: widget.uid, weekly: weekly),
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
      if (_isCurrent) {
        setState(() {
          _entries = entries;
          _search.clear();
          if (original == null) _visibleEntries = _pageSize;
        });
      }
    } catch (_) {
      if (_isCurrent) {
        setState(() => _error = 'The journal entry could not be saved.');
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
              Text(entry.title, style: AppTypo.reading(context.tokens)),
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
        setState(() => _error = 'The journal entry could not be deleted.');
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
          child: CircularProgressIndicator(semanticsLabel: 'Loading journal'),
        ),
      );
    }

    final localizations = MaterialLocalizations.of(context);
    final query = _search.text.trim().toLowerCase();
    final matches = (entries ?? const <_JournalEntry>[]).where(
      (entry) =>
          entry.title.toLowerCase().contains(query) ||
          entry.note.toLowerCase().contains(query) ||
          (entry.emotion?.toLowerCase().contains(query) ?? false),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Your notes are saved on this device for this account. '
          'Leave out account numbers, passwords and other sensitive details.',
          style: AppTypo.body(t),
        ),
        LearnDisclosure(
          title: 'Where notes are kept',
          child: Text(
            'Investee stores notes in app preferences without adding its own '
            'encryption. Signing out keeps your entries for when you return. '
            'They do not sync through Investee. Delete an entry below to '
            'remove it here. Deleting your account here clears this journal '
            'on this device. Clearing app data can also erase your notes.',
            style: AppTypo.body(t),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpace.xs),
          Semantics(
            liveRegion: true,
            child: Text(error, style: AppTypo.body(t, color: t.negativeText)),
          ),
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
          AyreButton(
            label: 'New entry',
            onPressed: _editing ? null : () => _edit(),
          ),
          TextButton.icon(
            icon: const Icon(Icons.date_range_outlined),
            onPressed: _editing ? null : () => _edit(weekly: true),
            label: const Text('Reflect on this week'),
          ),
          const SizedBox(height: AppSpace.s13),
          if (entries.isEmpty) ...[
            const SizedBox(
              height: 115,
              child: LearnArt(subject: 'psychology'),
            ),
            const SizedBox(height: AppSpace.s13),
            Text('A place for your observations', style: AppTypo.rowLabel(t)),
            Text(
              'You can reflect on a real decision or a fictional example.',
              style: AppTypo.reading(t),
            ),
          ] else ...[
            TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() => _visibleEntries = _pageSize),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search notes or emotions',
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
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
                      localizations.formatMediumDate(entry.at.toLocal()),
                      ?entry.emotion,
                    ].join('  ·  '),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(entry.note, style: LearnColors.of(context).reading),
                        if (entry.emotion case final emotion?)
                          _EmotionLesson(emotion: emotion),
                        Wrap(
                          spacing: AppSpace.s8,
                          children: [
                            TextButton(
                              onPressed: _editing ? null : () => _edit(original: entry),
                              child: const Text('Edit entry'),
                            ),
                            TextButton(
                              onPressed: _editing ? null : () => _delete(entry),
                              child: Text('Delete entry',
                                  style: AppTypo.body(t, color: t.negativeText)),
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
      subtitle: 'Related reading  ·  ${lesson.minutes} min',
      onTap: () => openLesson(context, lesson),
    );
  }
}

class _EntryEditor extends StatefulWidget {
  const _EntryEditor({
    required this.original, required this.uid, this.checklist, this.weekly = false,
  });

  final bool weekly;

  final String? checklist;

  final _JournalEntry? original;
  final String uid;

  @override
  State<_EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<_EntryEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.original?.title ??
        (widget.weekly ? 'Weekly reflection' : widget.checklist == null ? '' : 'My review'),
  );
  late final _note = TextEditingController(text: widget.original?.note ?? widget.checklist);
  late String? _emotion = widget.original?.emotion;
  static const _prompts = [
    'What did I expect to happen?',
    'What changed my view?',
    'How did I feel in the moment?',
    'What would I look at next time?',
    'Which feeling came up most often this week, and what changed when it did?',
  ];
  late int? _prompt = widget.weekly ? _prompts.length - 1 : null;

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
      title: _title.text.trim(),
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
      title: widget.original == null ? 'New journal entry' : 'Edit entry',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title'),
              textInputAction: TextInputAction.next,
              maxLength: 100,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a title.'
                  : null,
            ),
            const SizedBox(height: AppSpace.xs),
            TextFormField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Your note'),
              minLines: 3,
              maxLines: 7,
              maxLength: 1600,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a note.'
                  : null,
            ),
            Text('How did it feel? (optional)', style: AppTypo.rowLabel(context.tokens)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final emotion in _emotions)
                  StoryChoice(
                    label: emotion,
                    selected: _emotion == emotion,
                    onTap: () => setState(() {
                      _emotion = _emotion == emotion ? null : emotion;
                    }),
                  ),
              ],
            ),
            TextButton(
              onPressed: () => setState(() {
                _prompt = ((_prompt ?? -1) + 1) % _prompts.length;
              }),
              child: Text(
                _prompt == null ? 'Show a writing prompt' : 'Another prompt',
              ),
            ),
            if (_prompt case final index?)
              Semantics(
                liveRegion: true,
                child: Text(
                  _prompts[index],
                  style: AppTypo.reading(context.tokens),
                ),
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
          at: time, title: title, note: note,
          emotion: emotion is String && _emotions.contains(emotion) ? emotion : null,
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

  static String _key(String uid) => 'learning_trade_journal_v1::$uid';

  static String _marksKey(String uid) => 'learning_review_v1::$uid';

  static List<_JournalEntry> prepend(List<_JournalEntry> entries, _Draft draft) {
    var at = DateTime.now().toUtc();
    if (entries.isNotEmpty && !at.isAfter(entries.first.at)) {
      at = entries.first.at.add(const Duration(microseconds: 1));
    }
    return [
      _JournalEntry(
        at: at, title: draft.title, note: draft.note, emotion: draft.emotion,
      ),
      ...entries,
    ];
  }

  static Future<List<String>> readMarks(String uid) async {
    await _writes;
    final prefs = await SharedPreferences.getInstance();
    if (!isActiveAccount(uid)) throw StateError('The account changed');
    final saved = prefs.getStringList(_marksKey(uid)) ?? const [];
    return List.generate(_prompts.length, (i) =>
        i < saved.length && _states.contains(saved[i]) ? saved[i] : '');
  }

  static Future<void> writeMarks(String uid, List<String> marks) {
    final write = _writes.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      if (!isActiveAccount(uid)) throw StateError('The account changed');
      final saved = marks.every((mark) => mark.isEmpty)
          ? await prefs.remove(_marksKey(uid))
          : await prefs.setStringList(_marksKey(uid), marks);
      if (!saved) {
        await prefs.reload();
        throw StateError('Could not save the checklist');
      }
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


const _prompts = [
  'What is the idea, and where did it come from?',
  'What evidence would change my view?',
  'How might an order fill if the price jumps?',
  'How much is at risk, including costs and a possible gap?',
  'Could several of my positions move together?',
  'Am I feeling rushed or trying to make back a loss?',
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
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final marks = await _JournalStore.readMarks(widget.uid);
      if (!mounted) return;
      setState(() {
        _marks = marks;
        final remaining = marks.indexOf('');
        _index = remaining < 0 ? 0 : remaining;
        _message = null;
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'Could not load your checklist.');
    }
  }

  Future<void> _save(List<String> updated) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _JournalStore.writeMarks(widget.uid, updated);
      if (!mounted) return;
      setState(() {
        _marks = updated;
        _message = null;
      });
    } catch (_) {
      if (mounted) setState(() => _message = 'Could not save your changes.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _attach() async {
    if (_busy) return;
    setState(() => _busy = true);
    final summary = [
      for (final (i, mark) in _marks!.indexed)
        if (mark.isNotEmpty) '${_prompts[i]}\n$mark',
    ].join('\n\n');
    try {
      final draft = await showAyreSheet<_Draft>(
        context: context,
        builder: (_) => _EntryEditor(original: null, uid: widget.uid, checklist: summary),
      );
      if (!mounted || draft == null) return;
      await _JournalStore.update(widget.uid, (entries) => _JournalStore.prepend(entries, draft));
      if (mounted) setState(() => _message = 'Saved a copy in your journal.');
    } catch (_) {
      if (mounted) setState(() => _message = 'Could not add this to your journal.');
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
          ? const Center(child: CircularProgressIndicator())
          : AyreButton(label: 'Reload checklist', onPressed: _load);
    }
    final hasMarks = marks.any((mark) => mark.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        LearnCanvas(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous prompt',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _index == 0 ? null : () => setState(() => _index--),
                  ),
                  Text('Prompt ${_index + 1} of ${_prompts.length}', style: c.meta),
                  IconButton(
                    tooltip: 'Next prompt',
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: _index == _prompts.length - 1
                        ? null : () => setState(() => _index++),
                  ),
                ],
              ),
              Semantics(
                liveRegion: true,
                child: Text(_prompts[_index], style: c.title(23)),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mark in _states)
                    StoryChoice(
                      label: mark,
                      selected: marks[_index] == mark,
                      onTap: () => _save(List.of(marks)
                        ..[_index] = marks[_index] == mark ? '' : mark),
                    ),
                ],
              ),
            ],
          ),
        ),
        Text('Your marks stay on this device. Skip any prompt or tap a mark again to clear it.',
            style: c.meta),
        if (_message case final message?)
          Semantics(liveRegion: true, child: Text(message, style: c.reading)),
        if (hasMarks) ...[
          for (final (i, mark) in marks.indexed)
            if (mark.isNotEmpty)
              LearnRow(
                title: _prompts[i],
                subtitle: mark,
                leading: Icon(mark == 'Considered' ? Icons.check_circle_outline : Icons.schedule),
                onTap: () => setState(() => _index = i),
              ),
          AyreButton(
            label: 'Add to journal',
            onPressed: _busy ? null : _attach,
          ),
          TextButton(
            onPressed: _busy ? null : () => _save(List.filled(_prompts.length, '')),
            child: const Text('Clear marks'),
          ),
        ],
      ],
    );
  }
}
