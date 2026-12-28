import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/learning/illustrations/learn_art.dart';
import 'package:ayre_scanner/features/learning/labs/lab_widgets.dart';
import 'package:ayre_scanner/features/learning/lessons/story_choice.dart';
import 'package:ayre_scanner/features/learning/library/learning_library.dart'
    show openLesson;
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart'
    show AyreBusyIndicator;
import 'package:ayre_scanner/shared/formatting/figure.dart'
    show formatDisplayDate;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

part 'entry_editor.dart';
part 'journal_store.dart';
part 'review_checklist.dart';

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
