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

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({
    required this.library,
    required this.lesson,
    this.excerpt,
  });

  final String? excerpt;

  final LearningRepository library;
  final Lesson lesson;

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late final _text = TextEditingController(text: _draft());

  String _draft() {
    final existing = widget.library.progress.notes[widget.lesson.id] ?? '';
    final extra = widget.excerpt;
    if (extra == null || existing.contains(extra)) return existing;
    return existing.isEmpty ? extra : '$existing\n\n$extra';
  }

  bool _busy = false;
  bool _failed = false;

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.library.saveNote(widget.lesson.id, _text.text);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return AyreSheet(
      title: widget.library.progress.notes.containsKey(widget.lesson.id)
          ? 'Edit lesson note'
          : 'Add lesson note',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AyreText(widget.lesson.title, style: c.label),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            maxLength: 2000,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Your note',
              error: _failed
                  ? const LearnFieldError('Couldn’t save your note. Try again.')
                  : null,
            ),
          ),
          Text(
            'This note is saved on this device, for your account. '
            'Please leave out sensitive details. '
            'To remove the note, clear the text and save.',
            style: c.meta,
          ),
          const SizedBox(height: 12),
          AyreButton(label: 'Save note', busy: _busy, onPressed: _save),
        ],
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
