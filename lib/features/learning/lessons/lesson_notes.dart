part of 'lesson_screen.dart';

class _Related extends StatelessWidget {
  const _Related({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.catalogueOf(context);
    final subject = lesson.subject;
    final sequence = library.inSubject(subject);
    final index = sequence.indexWhere((entry) => entry.id == lesson.id);
    final next = index >= 0 && index + 1 < sequence.length
        ? sequence[index + 1]
        : null;
    final guide = LearnContext.values
        .where((topic) => topic.key == lesson.key)
        .firstOrNull;
    final notes = guide?.related ?? const <String, String>{};
    final suggestions = lesson.course.related
        .map(library.find)
        .whereType<Lesson>()
        .where((item) => item.id != lesson.id && item.id != next?.id)
        .take(2);
    final related = <Lesson>{
      ...suggestions,
      for (final item in notes.keys.map(library.find).whereType<Lesson>())
        if (item.id != lesson.id && item.id != next?.id) item,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lesson.key == 'complaints')
          LearnRow(
            title: 'Make a complaint',
            onTap: () => showLearnPage(context, const GrievanceScreen()),
          ),
        if (lesson.subject.id == 'app')
          LearnRow(
            title:
                lesson.key == 'weekly_report_card' ||
                    lesson.key == 'personal_results'
                ? 'See weekly reports'
                : 'See recommendations',
            leading: const AyreIcon(AyreGlyph.external),
            onTap: () => library.openProduct(
              lesson.key == 'weekly_report_card' ||
                  lesson.key == 'personal_results',
            ),
          ),
        if (related.isNotEmpty)
          LearnDisclosure(
            title: 'Related reading',
            child: Column(
              children: [
                for (final item in related)
                  LessonRow(
                    lesson: item,
                    showSubject: true,
                    note: notes[item.key],
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

Future<void> openLessonNote(
  BuildContext context,
  Lesson lesson, {
  String? excerpt,
  VoidCallback? onLesson,
}) async {
  final library = LearningScope.readerOf(context);
  final reader = library.reader;
  final follow = await showAyreSheet<bool>(
    context: context,
    isDismissible: false,
    useRootNavigator: true,
    builder: (_) => ListenableBuilder(
      listenable: library,
      builder: (context, child) => library.reader == reader
          ? child!
          : AyreSheet(
              title: 'This session has ended.',
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ),
      child: _NoteEditor(
        library: library,
        lesson: lesson,
        excerpt: excerpt,
        showLesson: onLesson != null,
      ),
    ),
  );
  if (follow == true && context.mounted && library.reader == reader) {
    onLesson?.call();
  }
}

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({
    required this.library,
    required this.lesson,
    required this.showLesson,
    this.excerpt,
  });

  final String? excerpt;
  final bool showLesson;

  final LearningRepository library;
  final Lesson lesson;

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  final _focus = FocusNode();
  late final _original = widget.library.progress.notes[widget.lesson.id];
  late final _text = TextEditingController(text: _draft());

  String _draft() {
    final existing = _original ?? '';
    final extra = widget.excerpt;
    if (extra == null || existing.contains(extra)) return existing;
    return existing.isEmpty ? extra : '$existing\n\n$extra';
  }

  bool _busy = false;
  bool _confirming = false;
  String? _error;

  Future<void> _cancel({bool openLesson = false}) async {
    if (_busy || _confirming) return;
    _confirming = true;
    final discard =
        _text.text.trim() == (_original ?? '') ||
        await confirmDiscardDraft(context);
    _confirming = false;
    if (mounted && discard) Navigator.pop(context, openLesson);
  }

  Future<void> _save({bool remove = false}) async {
    if (_busy || _confirming) return;
    if (remove) {
      _confirming = true;
      final confirmed = await confirmLearningChange(
        context,
        title: 'Remove note?',
        message:
            'This will delete your note for “${widget.lesson.title}” from this device. Your lesson progress will stay.',
        action: 'Remove note',
        cancel: 'Keep note',
      );
      _confirming = false;
      if (!mounted || !confirmed) return;
    } else if (_text.text.trim().isEmpty) {
      _focus.requestFocus();
      setState(
        () => _error = _original == null
            ? 'Enter a note.'
            : 'Enter a note or choose Remove note.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.library.saveNote(widget.lesson.id, remove ? '' : _text.text);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = remove
            ? 'Couldn’t remove your note. Try again.'
            : 'Couldn’t save your note. Try again.';
      });
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: AyreSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LearningEditorHeader(
              title: _original != null ? 'Edit lesson note' : 'Add lesson note',
              onClose: _busy ? null : _cancel,
            ),
            AyreText(widget.lesson.title, style: c.label),
            const SizedBox(height: 12),
            LearningField(
              label: 'Your note',
              child: TextField(
                controller: _text,
                focusNode: _focus,
                readOnly: _busy,
                maxLength: 2000,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  error: _error == null ? null : LearnFieldError(_error!),
                ),
              ),
            ),
            Text(
              'This note is saved on this device, for your account. '
              'Please leave out sensitive details.',
              style: c.meta,
            ),
            const SizedBox(height: 12),
            AyreButton(label: 'Save note', busy: _busy, onPressed: _save),
            Wrap(
              spacing: AppSpace.s8,
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _busy ? null : _cancel,
                  child: const Text('Cancel'),
                ),
                if (widget.showLesson)
                  TextButton(
                    onPressed: _busy ? null : () => _cancel(openLesson: true),
                    child: const Text('Open lesson'),
                  ),
                if (_original != null)
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: c.loss),
                    onPressed: _busy ? null : () => _save(remove: true),
                    child: const Text('Remove note'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferenceLink extends StatelessWidget {
  const _ReferenceLink({required this.reference});

  final LessonReference reference;

  @override
  Widget build(BuildContext context) {
    final uri = reference.uri;
    if (uri == null) return const SizedBox.shrink();
    return DeviceAction.link(
      uri,
      builder: (invoke, _) => LearnRow(
        title: reference.label,
        external: true,
        subtitle: [
          if (DateTime.tryParse(reference.asOf ?? '') case final date?)
            'As of ${formatDisplayDate(date)}',
          ?reference.detail,
          uri.host,
        ].join(' · '),
        trailing: const AyreIcon(AyreGlyph.external, size: 18),
        onTap: invoke,
      ),
    );
  }
}
