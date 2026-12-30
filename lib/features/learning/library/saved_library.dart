part of 'learning_library.dart';

enum _Shelf {
  lessons('Lessons'),
  terms('Terms'),
  notes('Notes'),
  recent('Recent');

  const _Shelf(this.label);
  final String label;
}

class SavedLibrary extends StatefulWidget {
  const SavedLibrary({super.key, this.notesOnly = false});

  final bool notesOnly;

  @override
  State<SavedLibrary> createState() => _SavedLibraryState();
}

class _SavedLibraryState extends State<SavedLibrary> {
  _Shelf? _selected;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final progress = library.progress;
    final c = LearnColors.of(context);
    final saved = progress.bookmarks
        .toList()
        .reversed
        .map(library.find)
        .whereType<Lesson>()
        .toList();
    final terms = glossaryTerms
        .where((term) => progress.savedTerms.contains(term.name))
        .toList();
    final recent = progress.recent
        .map(library.find)
        .whereType<Lesson>()
        .toList();
    final counts = {
      _Shelf.lessons: saved.length,
      _Shelf.terms: terms.length,
      _Shelf.notes: progress.notes.length,
      _Shelf.recent: recent.length,
    };
    final shelf = widget.notesOnly
        ? _Shelf.notes
        : _selected ??
              counts.keys.where((s) => counts[s]! > 0).firstOrNull ??
              _Shelf.lessons;
    final items = <Widget>[
      if (!widget.notesOnly)
        LayoutBuilder(
          builder: (context, bounds) {
            final scale = MediaQuery.textScalerOf(context);
            final single = scale.scale(14) > 18 || bounds.maxWidth < 292;
            final width = single ? bounds.maxWidth : (bounds.maxWidth - 8) / 2;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final section in _Shelf.values)
                  SizedBox(
                    width: width,
                    child: AyreFilterChip(
                      label: section.label,
                      count: counts[section],
                      selected: section == shelf,
                      onTap: () => setState(() => _selected = section),
                    ),
                  ),
              ],
            );
          },
        ),
      LearnHeading(switch (shelf) {
        _Shelf.lessons => 'Saved lessons',
        _Shelf.terms => 'Saved terms',
        _Shelf.notes => 'Lesson notes',
        _Shelf.recent => 'Recently opened',
      }),
      if (shelf == _Shelf.lessons) ...[
        if (saved.isEmpty)
          LearnRow(
            title: 'Browse lessons',
            subtitle: 'Bookmark a lesson to save it',
            onTap: () => showLearnPage(context, const BrowseLessons()),
          ),
        for (final lesson in saved)
          LessonRow(lesson: lesson, showSubject: true),
      ],
      if (shelf == _Shelf.terms) ...[
        if (terms.isEmpty)
          LearnRow(
            title: 'Browse the glossary',
            subtitle: 'Save a term from its definition',
            onTap: () => showLearnPage(context, const GlossaryScreen()),
          ),
        for (final term in terms)
          LearnRow(
            title: term.label,
            subtitle: term.definition,
            onTap: () => showDefinition(context, term),
          ),
      ],
      if (shelf == _Shelf.notes) ...[
        if (progress.notes.isEmpty)
          LearnRow(
            title: 'Browse lessons',
            subtitle: 'Save a note from any lesson.',
            onTap: () => showLearnPage(context, const BrowseLessons()),
          ),
        for (final entry in progress.notes.entries)
          if (library.find(entry.key) case final lesson?)
            _SavedNote(lesson: lesson, note: entry.value)
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: AyreText(entry.value, selectable: true, style: c.reading),
            ),
      ],
      if (shelf == _Shelf.recent) ...[
        if (recent.isEmpty)
          LearnRow(
            title: 'Browse lessons',
            subtitle: 'Your reading history',
            onTap: () => showLearnPage(context, const BrowseLessons()),
          ),
        for (final lesson in recent)
          LessonRow(lesson: lesson, showSubject: true),
      ],
    ];
    return LearnPage(
      title: widget.notesOnly ? 'Saved notes' : 'Your library',
      actions: [
        IconButton(
          tooltip: 'Keeping notes private',
          icon: AyreIcon(AyreGlyph.lock, color: c.forest),
          onPressed: () => showAyreSheet<void>(
            context: context,
            builder: (sheet) => AyreSheet(
              title: 'Keeping notes private',
              child: Text(
                'Your saved learning progress, notes, reviews and exercise answers stay on this device for your account. They don’t sync to another device. Leave out passwords, account numbers and approval codes.',
                style: LearnColors.of(sheet).reading,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Search Learn',
          icon: AyreIcon(AyreGlyph.search, color: c.forest),
          onPressed: () => openLearnSearch(context),
        ),
      ],
      child: LearnList(key: ValueKey(shelf), children: items),
    );
  }
}

class _SavedNote extends StatelessWidget {
  const _SavedNote({required this.lesson, required this.note});

  final Lesson lesson;
  final String note;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    void open() => openLesson(
      context,
      lesson,
      resume: library.stepOf(lesson) > 0 && !library.explored(lesson),
    );
    void read() => openLessonNote(context, lesson, onLesson: open);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s13),
      child: AyreCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: read,
              borderRadius: AppShape.field,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (MediaQuery.textScalerOf(context).scale(16) <= 20) ...[
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: LearnArt(
                            subject: lesson.subject.id,
                            concept: lesson.heroKey,
                            compact: true,
                          ),
                        ),
                        const SizedBox(width: AppSpace.s8),
                      ],
                      Expanded(child: AyreText(lesson.title, style: c.label)),
                      if (library.progress.bookmarks.contains(lesson.id)) ...[
                        const SizedBox(width: AppSpace.s8),
                        AyreIcon(
                          AyreGlyph.bookmark,
                          filled: true,
                          size: 20,
                          color: c.forest,
                          semanticLabel: 'Saved',
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpace.s8),
                  AyreText(textPreview(note, words: 24), style: c.reading),
                ],
              ),
            ),
            Divider(height: AppSpace.s21, color: c.line),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpace.s8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: read,
                  icon: const AyreIcon(AyreGlyph.document, size: 18),
                  label: const Text('Read note'),
                ),
                TextButton.icon(
                  onPressed: open,
                  icon: const AyreIcon(AyreGlyph.learn, size: 18),
                  label: const Text('Open lesson'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
