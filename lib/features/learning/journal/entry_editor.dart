part of 'learning_journal.dart';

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
