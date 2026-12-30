part of 'learning_journal.dart';

const _promptNames = [
  'My plan',
  'Evidence',
  'Orders',
  'Money at risk',
  'Shared risks',
  'Pressure',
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

  Future<void> _clear(int count) async {
    final clear = await confirmLearningChange(
      context,
      title: 'Clear $count ${count == 1 ? 'mark' : 'marks'}?',
      cancel: 'Keep marks',
      message:
          'This will clear $count ${count == 1 ? 'answer' : 'answers'} on this device. Entries already saved in your journal will stay.',
      action: 'Clear marks',
    );
    if (clear && mounted && _JournalStore.isActiveAccount(widget.uid)) {
      await _save();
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
      final saved = await _openEntryEditor(
        context,
        _EntryEditor(original: null, uid: widget.uid, checklist: summary),
      );
      if (saved && mounted && _JournalStore.isActiveAccount(widget.uid)) {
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
        Container(
          padding: const EdgeInsets.all(AppSpace.md),
          decoration: BoxDecoration(
            color: c.sage,
            borderRadius: AppShape.field,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpace.s8,
            children: [
              Semantics(
                liveRegion: true,
                child: AyreText(
                  '$considered considered · $flagged to review',
                  style: c.label.copyWith(color: c.forest),
                ),
              ),
              LinearProgressIndicator(
                semanticsLabel:
                    '$considered of ${marks.length} prompts considered',
                value: considered / marks.length,
                color: c.progress,
                backgroundColor: c.surface,
                borderRadius: BorderRadius.circular(4),
              ),
              Text(
                "Choose “Considered” when you’ve thought it through, or “Needs review” if you want to come back to it later. Your marks stay on this device.",
                style: c.reading,
              ),
            ],
          ),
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
              AyreText(
                'Prompt ${_index + 1} of ${_prompts.length}',
                style: c.meta,
              ),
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
            onPressed: _busy ? null : () => _clear(considered + flagged),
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
          AyreText(
            title,
            style: c.label.copyWith(color: mark.isEmpty ? c.ink : accent),
          ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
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
