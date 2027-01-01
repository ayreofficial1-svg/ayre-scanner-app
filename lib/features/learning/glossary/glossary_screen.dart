part of 'learning_glossary.dart';

class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

// The bundled text never changes as the query or saved filter changes.
// Keep lower-case search text only while this screen is open.
class _GlossaryEntry {
  _GlossaryEntry(this.term);

  final GlossaryTerm term;
  late final label = term.label.toLowerCase();
  late final _names = [for (final name in term.names) name.toLowerCase()];
  late final _definition = term.definition.toLowerCase();
  late final _example = term.example.toLowerCase();

  int rank(String query) {
    if (query.isEmpty || _names.contains(query)) return 0;
    if (_names.any((name) => name.startsWith(query))) return 1;
    if (_names.any((name) => name.contains(query))) return 2;
    if (_definition.contains(query)) return 3;
    if (_example.contains(query)) return 4;
    return 5;
  }
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  final _entries = glossaryTerms.map(_GlossaryEntry.new).toList()
    ..sort((a, b) => a.label.compareTo(b.label));
  String _query = '';
  String? _path;
  String? _initial;
  bool _groupByPath = false;
  bool _savedOnly = false;

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _update(VoidCallback change) {
    setState(change);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _clear() => _update(() {
    _search.clear();
    _query = '';
    _initial = _path = null;
    _groupByPath = _savedOnly = false;
  });

  void _find(String value) => _update(() {
    _query = value.trim().toLowerCase();
    _initial = null;
  });

  void _chooseLetter(Iterable<GlossaryTerm> terms) {
    FocusScope.of(context).unfocus();
    final initials = terms.map((term) => term.label[0]).toSet().toList()..sort();
    showAyreSheet<void>(
      context: context,
      builder: (sheet) {
        final c = LearnColors.of(sheet);
        return AyreSheet(
          title: 'Choose a letter',
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final letter in [null, ...initials])
                Semantics(
                  selected: letter == _initial,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: letter == _initial ? c.onAccent : c.forest,
                      backgroundColor: letter == _initial ? c.accent : c.sheetOption,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppShape.field,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(sheet);
                      _update(() => _initial = letter);
                    },
                    child: Text(letter ?? 'All'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _choosePath(LearningRepository library) {
    FocusScope.of(context).unfocus();
    final paths = glossaryTerms
        .map((term) => library.find(term.lessonKey)?.subject.id)
        .toSet();
    showAyreSheet<void>(
      context: context,
      builder: (sheet) {
        Widget option(String title, {String? id, bool group = false}) {
          final selected = id == _path && _groupByPath == group;
          return Semantics(
            selected: selected,
            child: LearnRow(
              title: title,
              trailing: selected
                  ? AyreIcon(AyreGlyph.check, color: LearnColors.of(sheet).forest)
                  : const SizedBox.shrink(),
              onTap: () {
                Navigator.pop(sheet);
                _update(() {
                  _initial = null;
                  _path = id;
                  _groupByPath = group;
                });
              },
            ),
          );
        }

        return AyreSheet(
          title: 'Browse by learning path',
          child: Column(
            children: [
              option('All paths'),
              option('Group by path', group: true),
              for (final path in library.collections)
                if (paths.contains(path.id)) option(path.title, id: path.id),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final gutter = AppSpace.gutterOf(context);
    final floatSearchLabel =
        c.dark && MediaQuery.textScalerOf(context).scale(15) > 20;
    final path = library.collections.where((s) => s.id == _path).firstOrNull;
    final saved = library.progress.savedTerms;
    // Preserve alphabetical order within each match type without sorting
    // again on every keystroke. The A–Z picker needs all eligible initials.
    final ranked = <GlossaryTerm, int>{};
    final matches = List.generate(5, (_) => <GlossaryTerm>[]);
    for (final entry in _entries) {
      final term = entry.term;
      if ((_savedOnly && !saved.contains(term.name)) ||
          (path != null && library.find(term.lessonKey)?.subject != path)) {
        continue;
      }
      final rank = entry.rank(_query);
      ranked[term] = rank;
      if (rank < matches.length &&
          (_initial == null || term.label.startsWith(_initial!))) {
        matches[rank].add(term);
      }
    }
    final results = [for (final group in matches) ...group];
    final recent = library.progress.recentTerms
        .map((name) => _termsByName[name.toLowerCase()])
        .whereType<GlossaryTerm>()
        .where(results.contains)
        .take(4);
    final sections = <String, List<GlossaryTerm>>{};
    if (_groupByPath) {
      final byPath = <String, List<GlossaryTerm>>{};
      for (final term in results) {
        final subject = library.find(term.lessonKey)?.subject;
        if (subject != null) (byPath[subject.id] ??= []).add(term);
      }
      for (final subject in library.collections) {
        final terms = byPath[subject.id];
        if (terms != null) sections[subject.title] = terms;
      }
    } else {
      for (final term in results) {
        final heading = _query.isEmpty
            ? term.label[0]
            : switch (ranked[term]) {
                4 => 'In examples',
                3 => 'In definitions',
                _ => 'Terms and aliases',
              };
        (sections[heading] ??= []).add(term);
      }
    }

    Widget control(String label, VoidCallback onTap, {bool active = false}) {
      return TextButton.icon(
        iconAlignment: IconAlignment.end,
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          foregroundColor: active ? c.onAccent : c.forest,
          backgroundColor: active ? c.accent : Colors.transparent,
          textStyle: c.meta.copyWith(fontWeight: FontWeight.w700),
        ),
        icon: AyreIcon(AyreGlyph.down, size: 16, color: active ? c.onAccent : c.forest),
        label: Text(label),
        onPressed: onTap,
      );
    }

    return LearnPage(
      title: _savedOnly ? 'Saved terms' : 'Glossary',
      actions: [
        AyreFilterChip(
          label: 'Saved',
          selected: _savedOnly,
          onTap: () => _update(() {
            _initial = null;
            _savedOnly = !_savedOnly;
          }),
        ),
      ],
      child: CustomScrollView(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          PinnedHeaderSliver(
            child: ColoredBox(
              color: c.paper,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  floatSearchLabel ? AppSpace.md : AppSpace.xxs,
                  gutter,
                  AppSpace.s8,
                ),
                child: TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    labelText: 'Search words and examples',
                    floatingLabelBehavior: floatSearchLabel
                        ? FloatingLabelBehavior.always
                        : null,
                    prefixIcon: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: AyreIcon(AyreGlyph.search, color: c.muted),
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: AyreIcon(AyreGlyph.close, color: c.muted),
                            onPressed: () {
                              _search.clear();
                              _find('');
                            },
                          ),
                  ),
                  textInputAction: TextInputAction.search,
                  onChanged: _find,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (_query.isEmpty)
                        control(
                          _initial ?? 'A–Z',
                          () => _chooseLetter(ranked.keys),
                          active: _initial != null,
                        ),
                      control(
                        path?.title ?? (_groupByPath ? 'By path' : 'All paths'),
                        () => _choosePath(library),
                        active: path != null || _groupByPath,
                      ),
                      Semantics(
                        liveRegion: true,
                        child: AyreText(
                          '${results.length} ${results.length == 1 ? "term" : "terms"}',
                          style: c.meta,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 1, color: c.line),
                  if (_query.isEmpty && _initial == null && !_savedOnly)
                    Text(
                      'Look up a word, see it in a short example and follow the lesson link to try it in context.',
                      style: c.meta,
                    ),
                  if (_query.isEmpty &&
                      _initial == null &&
                      !_savedOnly &&
                      recent.isNotEmpty)
                    Wrap(
                      spacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('Recently viewed', style: c.meta),
                        for (final term in recent)
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: c.link,
                              minimumSize: const Size(48, 48),
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                            ),
                            onPressed: () => showDefinition(context, term),
                            child: Text(term.label),
                          ),
                      ],
                    ),
                  if (results.isEmpty) ...[
                    Text(
                      _savedOnly && saved.isEmpty
                          ? 'Tap the bookmark beside a word to save it here.'
                          : "We couldn’t find any matches. Try a shorter word, or look in another path.",
                      style: c.reading,
                    ),
                    TextButton(
                      onPressed: _clear,
                      child: const Text('Show all terms'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          for (final section in sections.entries) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 4),
                child: Semantics(
                  header: true,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          section.key,
                          style: c.sectionTitle.copyWith(color: c.forest),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(width: 32, child: Divider(color: c.line)),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              sliver: SliverList.builder(
                itemCount: section.value.length,
                itemBuilder: (context, index) {
                  final term = section.value[index];
                  return LearnRow(
                    key: ValueKey(term.name),
                    title: term.label,
                    subtitle: ranked[term] == 4 ? term.example : term.definition,
                    trailing: _TermBookmark(library: library, term: term),
                    onTap: () => showDefinition(context, term),
                  );
                },
              ),
            ),
          ],
          SliverToBoxAdapter(
            child: SizedBox(height: 32 + LearnPage.bottomInsetOf(context)),
          ),
        ],
      ),
    );
  }
}
