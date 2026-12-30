part of 'learning_journal.dart';

// Drag and outside dismissal bypass the editor's save and discard checks.
Future<bool> _openEntryEditor(BuildContext context, _EntryEditor editor) async {
  final saved = await showAyreSheet<bool>(
    context: context,
    isDismissible: false,
    useRootNavigator: true,
    builder: (_) => editor,
  );
  return saved == true;
}

class _EntryChanged implements Exception {}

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
  final _noteFocus = FocusNode();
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
    _noteFocus.dispose();
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  late final _Draft _initial;
  bool _busy = false;
  bool _confirming = false;
  String? _error;
  bool _conflict = false;

  _Draft get _draft => (
    title: _title.text.trim().isEmpty ? _prompts[_prompt] : _title.text.trim(),
    note: _note.text.trim(),
    emotion: _emotion,
  );

  @override
  void initState() {
    super.initState();
    _initial = _draft;
  }

  Future<void> _cancel() async {
    if (_busy || _confirming) return;
    _confirming = true;
    final draft = _draft;
    final discard =
        draft == _initial ||
        await confirmLearningChange(
          context,
          title: 'Discard journal changes?',
          message: 'Your latest note, title and feeling have not been saved.',
          action: 'Discard changes',
          cancel: 'Keep editing',
          preview: AyreCard(
            color: context.tokens.accentSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.xs,
              children: [
                AyreText(draft.title, style: AppTypo.rowLabel(context.tokens)),
                if (draft.note.isNotEmpty)
                  Text(
                    draft.note,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypo.body(context.tokens),
                  ),
                if (draft.emotion case final emotion?)
                  Text(
                    _emotionLabel(emotion),
                    style: AppTypo.caption(context.tokens),
                  ),
              ],
            ),
          ),
        );
    _confirming = false;
    if (mounted && discard) Navigator.pop(context);
  }

  Future<void> _submit() async {
    if (_busy || !_JournalStore.isActiveAccount(widget.uid)) return;
    if (_form.currentState?.validate() != true) {
      _noteFocus.requestFocus();
      return;
    }
    final draft = _draft;
    final original = _conflict ? null : widget.original;
    setState(() {
      _busy = true;
      _error = null;
    });
    FocusScope.of(context).unfocus();
    try {
      await _JournalStore.update(widget.uid, (entries) {
        if (original != null) {
          final index = entries.indexWhere(
            (item) => item.at.isAtSameMomentAs(original.at),
          );
          if (index == -1 ||
              entries[index].note != original.note ||
              entries[index].emotion != original.emotion ||
              entries[index].title != original.title) {
            throw _EntryChanged();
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
        Navigator.pop(context, true);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (error is _EntryChanged) {
          _conflict = true;
          _error = 'The original entry changed. Save this draft as a new entry to keep both versions.';
        } else {
          _error = 'Couldn’t save on this device. Your draft is still here.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([auth.phase, auth.user]),
      builder: (context, child) => _JournalStore.isActiveAccount(widget.uid)
          ? PopScope<bool>(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) _cancel();
              },
              child: AbsorbPointer(absorbing: _busy, child: child!),
            )
          : AyreSheet(
              title: 'This session has ended.',
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ),
      child: _formSheet(),
    );
  }

  Widget _formSheet() {
    return AyreSheet(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearningEditorHeader(
              title: widget.original != null
                  ? 'Edit entry'
                  : widget.takeaway != null
                  ? 'Write my takeaway'
                  : widget.weekly
                  ? 'Weekly reflection'
                  : 'New journal entry',
              onClose: _busy ? null : _cancel,
            ),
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
              child: TextButton.icon(
                onPressed: () =>
                    setState(() => _prompt = (_prompt + 1) % _prompts.length),
                icon: const AyreIcon(AyreGlyph.refresh, size: 18),
                label: const Text('Another prompt'),
              ),
            ),
            const SizedBox(height: AppSpace.s8),
            LearningField(
              label: widget.takeaway == null ? 'Your note' : 'Your takeaway',
              child: TextFormField(
                controller: _note,
                focusNode: _noteFocus,
                readOnly: _busy,
                decoration: const InputDecoration(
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
            ),
            const SizedBox(height: AppSpace.s8),
            LearningField(
              label: 'Title (optional)',
              child: TextFormField(
                controller: _title,
                readOnly: _busy,
                decoration: const InputDecoration(
                  helperText: 'Leave this blank to use the current prompt as the title.',
                  helperMaxLines: 4,
                ),
                maxLength: 100,
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            Divider(height: AppSpace.s34, color: context.tokens.hairline),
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
              spacing: AppSpace.s8,
              runSpacing: AppSpace.s8,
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
            if (_error case final message?) ...[
              LearnFieldError(message),
              const SizedBox(height: AppSpace.s8),
            ],
            AyreButton(
              label: _conflict
                  ? 'Save as new entry'
                  : _error == null
                  ? 'Save entry'
                  : 'Retry saving',
              busy: _busy,
              onPressed: _submit,
            ),
            TextButton(
              onPressed: _busy ? null : _cancel,
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
