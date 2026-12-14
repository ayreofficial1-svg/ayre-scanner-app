import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_sheet.dart';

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
  int _visibleEntries = _pageSize;
  bool _editing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool get _isCurrent => mounted && _JournalStore.isActiveAccount(widget.uid);

  Future<void> _load() async {
    try {
      final entries = await _JournalStore.read(widget.uid);
      if (_isCurrent) setState(() => _entries = entries);
    } catch (_) {
      if (_isCurrent) {
        setState(() => _error = 'The journal could not be loaded.');
      }
    }
  }

  Future<void> _add() async {
    if (_editing) return;
    setState(() {
      _editing = true;
      _error = null;
    });
    try {
      final draft = await showAyreSheet<({String title, String note})>(
        context: context,
        builder: (_) => const _EntryEditor(),
      );
      if (!_isCurrent || draft == null) return;
      final entries = await _JournalStore.update(widget.uid, (entries) {
        var at = DateTime.now().toUtc();
        if (entries.isNotEmpty && !at.isAfter(entries.first.at)) {
          at = entries.first.at.add(const Duration(microseconds: 1));
        }
        return [
          _JournalEntry(at: at, title: draft.title, note: draft.note),
          ...entries,
        ];
      });
      if (_isCurrent) setState(() => _entries = entries);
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Your journal is saved on this device for your signed-in account.',
          style: AppTypo.body(t),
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
            label: 'Add journal entry',
            onPressed: _editing ? null : _add,
          ),
          const SizedBox(height: AppSpace.s13),
          if (entries.isEmpty)
            Text('Your entries will appear here.', style: AppTypo.meta(t)),
          for (final entry in entries.take(_visibleEntries)) ...[
            InkPanel(
              key: ValueKey(entry.at),
              padding: EdgeInsets.zero,
              child: ExpansionTile(
                title: Text(entry.title, style: AppTypo.rowLabel(t)),
                subtitle: Text(
                  localizations.formatMediumDate(entry.at.toLocal()),
                  style: AppTypo.meta(t),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(
                  AppSpace.md,
                  0,
                  AppSpace.md,
                  AppSpace.xxs,
                ),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(entry.note, style: AppTypo.reading(t)),
                  TextButton(
                    onPressed: _editing ? null : () => _delete(entry),
                    child: Text(
                      'Delete entry',
                      style: AppTypo.body(t, color: t.negativeText),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xs),
          ],
          if (entries.length > _visibleEntries)
            TextButton(
              onPressed: () => setState(() => _visibleEntries += _pageSize),
              child: const Text('Show more entries'),
            ),
        ],
      ],
    );
  }
}

class _EntryEditor extends StatefulWidget {
  const _EntryEditor();

  @override
  State<_EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<_EntryEditor> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() != true) return;
    Navigator.pop(context, (
      title: _title.text.trim(),
      note: _note.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AyreSheet(
      title: 'New journal entry',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Trade or example'),
              textInputAction: TextInputAction.next,
              maxLength: 100,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a title.'
                  : null,
            ),
            const SizedBox(height: AppSpace.xs),
            TextFormField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'What did you learn?',
                hintText:
                    'Record the plan, what happened and what you noticed.',
                hintMaxLines: 3,
              ),
              minLines: 3,
              maxLines: 7,
              maxLength: 1600,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a note.'
                  : null,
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
  });

  final DateTime at;
  final String title;
  final String note;

  static _JournalEntry? parse(Object? value) {
    if (value case {
      'at': final String at,
      'title': final String title,
      'note': final String note,
    }) {
      final time = DateTime.tryParse(at);
      if (time != null) {
        return _JournalEntry(at: time, title: title, note: note);
      }
    }
    return null;
  }

  Map<String, String> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'title': title,
    'note': note,
  };
}

abstract final class _JournalStore {
  static Future<void> _writes = Future<void>.value();

  static String _key(String uid) => 'learning_trade_journal_v1::$uid';

  static Future<void> clear(String uid) {
    final write = _writes.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      if (!await preferences.remove(_key(uid))) {
        throw StateError('Could not clear the journal');
      }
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
      if (!saved) throw StateError('Could not save journal');
      return entries;
    });
    _writes = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }
}
