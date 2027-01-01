part of 'learning_library.dart';

enum _SearchKind {
  lessons('Lessons'),
  terms('Terms'),
  paths('Paths'),
  tools('Tools & guides');

  const _SearchKind(this.label);
  final String label;
}

final _apostrophes = RegExp(r"['’]");
final _priceEarnings = RegExp(r'\bp[./\s-]+e\b');
final _separators = RegExp(r'[-_/\s?!.,:–—()“”"]+');
final _lessonNumber = RegExp(r'^(?:lesson *)?#? *(\d+)$');
final _questionStart = RegExp(
  r'^(?:whats|what is|what are|define|meaning of) (?:an? |the )?',
);

String _normalize(String text) => text
    .toLowerCase()
    .replaceAll(_apostrophes, '')
    .replaceAll(_priceEarnings, 'pe')
    .replaceAll(_separators, ' ')
    .trim();

String _searchQuery(String input) {
  final text = _normalize(input);
  final topic = text.replaceFirst(_questionStart, '');
  return topic.isEmpty ? text : topic;
}

/// Store text and destinations, leaving the actual rows to the lazy list.
class _SearchEntry {
  _SearchEntry(
    this.kind,
    String title,
    this.row, {
    Iterable<String> aliases = const [],
    String keywords = '',
    this.lesson,
    this.term,
  }) : names = {for (final name in [title, ...aliases]) _normalize(name)},
       keywords = _normalize(keywords);

  final _SearchKind kind;
  final Set<String> names;
  final String keywords;
  final WidgetBuilder row;
  final Lesson? lesson;
  final GlossaryTerm? term;

  // Only expand lesson pages for a full-text query. Reuse this work while
  // typing, switching filters, or returning from a lesson.
  late final String definition = _normalize(term?.definition ?? '');
  String? lessonText;
  String get body => lessonText ?? definition;
}

List<(String, AyreGlyph, String, Widget)> _quickLinks(LearningRepository library) =>
    [
      ('All lessons', AyreGlyph.course, 'browse courses', const BrowseLessons()),
      ('Glossary', AyreGlyph.learn, 'terms definitions', const GlossaryScreen()),
      (
        'Flashcards',
        AyreGlyph.refresh,
        'practice practise review flash cards quiz',
        const PracticeScreen(),
      ),
      (
        'Educational calculators',
        AyreGlyph.sliders,
        _calculators.values.map((item) => item.$1).join(' '),
        const BrowseLessons(calculators: true),
      ),
      (
        'Interactive lessons',
        AyreGlyph.play,
        'learn by doing labs simulator exercises practice',
        const BrowseLessons(labs: true),
      ),
      if (library.find('pretrade_checklist') case final checklist?)
        ('Review checklist', AyreGlyph.check, 'check list', ReflectionTool(lesson: checklist)),
      if (library.find('trade_journal') case final journal?)
        ('Personal journal', AyreGlyph.edit, 'reflection diary', ReflectionTool(lesson: journal)),
      ('Saved notes', AyreGlyph.document, 'takeaway', const SavedLibrary(notesOnly: true)),
      ('Your library', AyreGlyph.bookmark, 'recent saved bookmarks', const SavedLibrary()),
    ];

class _LearnIndex {
  // Key by the repository so closing search keeps the work, while a new
  // catalogue (or account) never uses stale lesson destinations.
  static final _cache = Expando<_LearnIndex>();

  static _LearnIndex of(LearningRepository library) {
    final lessons = library.all.toList(growable: false);
    final cached = _cache[library];
    if (cached != null && listEquals(cached.lessons, lessons)) return cached;
    final index = _LearnIndex(library, lessons);
    _cache[library] = index;
    return index;
  }

  _LearnIndex(LearningRepository library, this.lessons) {
    for (final term in glossaryTerms) {
      final entry = _SearchEntry(
        _SearchKind.terms,
        term.label,
        (context) => LearnRow(
          title: term.label,
          subtitle: 'Definition · ${term.definition}',
          leading: _searchIcon(context, AyreGlyph.learn),
          onTap: () => showDefinition(context, term),
        ),
        aliases: term.names,
        term: term,
      );
      entries.add(entry);
      for (final name in entry.names) {
        (_linkedLessons[name] ??= <String>{}).add(term.lessonKey);
      }
    }
    for (final lesson in lessons) {
      entries.add(_SearchEntry(
        _SearchKind.lessons,
        lesson.title,
        (_) => LessonRow(lesson: lesson, showSubject: true),
        keywords: [
          lesson.subject.title,
          ...lesson.subject.aliases,
          lesson.key,
          ...lesson.course.keywords,
        ].join(' '),
        lesson: lesson,
      ));
    }
    for (final path in library.collections) {
      final count = library.inSubject(path).length;
      entries.add(_SearchEntry(
        _SearchKind.paths,
        path.title,
        (context) => LearnRow(
          title: path.title,
          subtitle: 'Learning path · $count ${count == 1 ? 'lesson' : 'lessons'}',
          leading: _searchIcon(context, AyreGlyph.course),
          onTap: () => showLearnPage(context, SubjectScreen(subject: path)),
        ),
        aliases: path.aliases,
        keywords: '${path.title} ${path.aliases.join(' ')} learning path',
      ));
    }
    for (final (label, icon, keywords, page) in _quickLinks(library)) {
      final shortcut = _SearchEntry(
        _SearchKind.tools,
        label,
        (context) => LearnRow(
          title: label,
          subtitle: 'Learn tool',
          leading: _searchIcon(context, icon),
          onTap: () => showLearnPage(context, page),
        ),
        keywords: '$label $keywords',
      );
      entries.add(shortcut);
    }
    for (final topic in LearnContext.values) {
      entries.add(_SearchEntry(
        _SearchKind.tools,
        topic.title,
        (context) => LearnRow(
          title: topic.title,
          subtitle: 'Quick guide',
          leading: _searchIcon(context, AyreGlyph.about),
          onTap: () => showLearnGuide(context, topic),
        ),
        keywords: '${topic.title} how to read this what is this guide',
      ));
    }
  }

  final List<Lesson> lessons;
  final entries = <_SearchEntry>[];
  final _linkedLessons = <String, Set<String>>{};

  bool ready = false;
  late final Future<void> prepareText = _prepareText();

  // Only full-text queries need page content. Share a single pass between
  // queries and yield between small batches so the next frame can paint.
  Future<void> _prepareText() async {
    await WidgetsBinding.instance.endOfFrame;
    final slice = Stopwatch()..start();
    for (final entry in entries) {
      final lesson = entry.lesson;
      if (lesson == null) continue;
      entry.lessonText = _normalize(lesson.searchText);
      if (slice.elapsedMilliseconds >= 3) {
        await WidgetsBinding.instance.endOfFrame;
        slice.reset();
      }
    }
    ready = true;
  }

  List<_SearchEntry> search(String query) {
    final number = int.tryParse(_lessonNumber.firstMatch(query)?.group(1) ?? '');
    final linked = _linkedLessons[query];
    final words = query.split(' ').toSet();
    bool matches(String text) => words.every((word) {
      if (word.length == 1 && words.length > 1) {
        return ' $text '.contains(' $word ');
      }
      if (word.length < 3) {
        return text.startsWith(word) || text.contains(' $word');
      }
      return text.contains(word);
    });

    int? rank(_SearchEntry entry) {
      final lesson = entry.lesson;
      if (number != null) return lesson?.number == number ? 0 : null;
      if (entry.names.contains(query)) return entry.term == null ? 1 : 0;
      if (lesson != null && (linked?.contains(lesson.key) ?? false)) return 2;
      if (entry.names.any((name) => name.startsWith(query))) return 3;
      if (entry.names.any(matches)) return 4;
      if (matches(entry.keywords)) return 5;
      // Avoid returning most of the library for just one or two letters.
      if (query.length < 3 || (!ready && lesson != null)) return null;
      if (entry.body.contains(query)) return 6;
      return words.length > 1 && matches(entry.body) ? 7 : null;
    }

    final ranked = <(int, _SearchEntry)>[];
    for (final entry in entries) {
      if (rank(entry) case final score?) {
        ranked.add((score, entry));
      }
    }
    ranked.sort((a, b) {
      final score = a.$1.compareTo(b.$1);
      if (score != 0) return score;
      final kind = a.$2.kind.index.compareTo(b.$2.kind.index);
      if (kind != 0) return kind;
      final first = a.$2.lesson?.number;
      final second = b.$2.lesson?.number;
      if (first != second) {
        if (first == null) return 1;
        if (second == null) return -1;
        return first.compareTo(second);
      }
      return a.$2.names.first.compareTo(b.$2.names.first);
    });
    return [for (final (_, entry) in ranked) entry];
  }
}

/// Keep the native back gesture and dock behaviour with a short search entrance.
void openLearnSearch(BuildContext context) {
  Navigator.of(context).push(terminalRoute<void>(
    builder: (_) => const LearningSearch(),
    transitionDuration: AppMotion.buttonPress,
  ));
}

class LearningSearch extends StatefulWidget {
  const LearningSearch({super.key});

  @override
  State<LearningSearch> createState() => _LearningSearchState();
}

class _LearningSearchState extends State<LearningSearch> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _query = ValueNotifier<String>('');
  Timer? _debounce;
  Animation<double>? _entrance;

  @override
  void initState() {
    super.initState();
    // Finish the first paint and page transition before starting the IME.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.isCurrentOf(context) == false) return;
      final animation = ModalRoute.of(context)?.animation;
      if (animation == null || animation.isCompleted) {
        _focus.requestFocus();
      } else if (animation.status == AnimationStatus.forward) {
        _entrance = animation..addStatusListener(_onTransition);
      }
    });
  }

  void _onTransition(AnimationStatus status) {
    if (status == AnimationStatus.forward) return;
    _entrance?.removeStatusListener(_onTransition);
    _entrance = null;
    if (status == AnimationStatus.completed &&
        mounted &&
        ModalRoute.isCurrentOf(context) != false &&
        _focus.canRequestFocus) {
      _focus.requestFocus();
    }
  }

  @override
  void dispose() {
    _entrance?.removeStatusListener(_onTransition);
    _debounce?.cancel();
    _query.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit(String text) {
    _debounce?.cancel();
    _query.value = text.isEmpty ? '' : _searchQuery(text);
  }

  void _changed(String value) {
    _debounce?.cancel();
    if (value.isEmpty) {
      _query.value = '';
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 90), () => _submit(value));
  }

  void _replace(String text) {
    _input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _submit(text);
    if (text.isEmpty) {
      _focus.requestFocus();
    } else {
      _focus.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final gutter = AppSpace.gutterOf(context);
    final large = MediaQuery.textScalerOf(context).scale(15) > 20;
    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: ContentWidth(
          maxWidth: AppBreakpoints.contentMaxWidth,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter - AppSpace.xs, AppSpace.sm, gutter, AppSpace.sm,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: () => Navigator.maybePop(context),
                      icon: AyreIcon(AyreGlyph.back, color: c.ink, size: 22),
                      style: IconButton.styleFrom(
                        minimumSize: const Size.square(AppSpace.minTarget),
                      ),
                    ),
                    const SizedBox(width: AppSpace.xs),
                    Expanded(
                      child: TextField(
                        controller: _input,
                        focusNode: _focus,
                        autocorrect: false,
                        style: AppTypo.fieldValue(context.tokens),
                        textInputAction: TextInputAction.search,
                        onChanged: _changed,
                        onSubmitted: _submit,
                        decoration: InputDecoration(
                          hintText: 'Search Learn',
                          hintStyle: AppTypo.fieldValue(context.tokens, color: c.muted),
                          prefixIcon: large
                              ? null
                              : Center(
                                  widthFactor: 1,
                                  heightFactor: 1,
                                  child: AyreIcon(AyreGlyph.search, color: c.forest, size: 20),
                                ),
                          suffixIcon: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _input,
                            builder: (context, value, _) => value.text.isEmpty
                                ? const SizedBox.shrink()
                                : IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: () => _replace(''),
                                    icon: AyreIcon(AyreGlyph.close, color: c.muted, size: 19),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: c.line),
              Expanded(
                child: ValueListenableBuilder<String>(
                  valueListenable: _query,
                  builder: (context, query, _) => query.isEmpty
                      ? _SearchStart(onSelect: _replace)
                      : _SearchResults(query: query, onSelect: _replace),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchResults extends StatefulWidget {
  const _SearchResults({required this.query, required this.onSelect});

  final String query;
  final ValueChanged<String> onSelect;

  @override
  State<_SearchResults> createState() => _SearchResultsState();
}

class _SearchResultsState extends State<_SearchResults> {
  final _scroll = ScrollController(keepScrollOffset: false);
  _LearnIndex? _index;
  _LearnIndex? _waitingOn;
  _SearchKind? _filter;
  List<_SearchEntry> _results = const [];
  final _counts = <_SearchKind, int>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final index = _LearnIndex.of(LearningScope.catalogueOf(context));
    if (_index == index) return;
    _index = index;
    _find();
  }

  @override
  void didUpdateWidget(_SearchResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query == oldWidget.query) return;
    if (_scroll.hasClients && _scroll.offset != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _toTop();
      });
    }
    _find();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool get _needsBody =>
      widget.query.length >= 3 && !_lessonNumber.hasMatch(widget.query);

  Future<void> _prepare(_LearnIndex index) async {
    await index.prepareText;
    if (mounted && _index == index && _needsBody) setState(_find);
  }

  void _find() {
    final index = _index!;
    if (_needsBody && !index.ready && _waitingOn != index) {
      _waitingOn = index;
      unawaited(_prepare(index));
    }
    _results = index.search(widget.query);
    _counts.clear();
    for (final item in _results) {
      _counts.update(item.kind, (n) => n + 1, ifAbsent: () => 1);
    }
    if (_counts.length < 2 || !_counts.containsKey(_filter)) _filter = null;
  }

  void _toTop() {
    if (_scroll.hasClients && _scroll.offset != 0) _scroll.jumpTo(0);
  }

  void _choose(_SearchKind? kind) {
    FocusScope.of(context).unfocus();
    _toTop();
    setState(() => _filter = kind);
  }

  @override
  Widget build(BuildContext context) {
    final searching = _needsBody && !_index!.ready;
    if (!searching && _results.isEmpty) {
      return _SearchStart(onSelect: widget.onSelect, noMatches: true);
    }
    final gutter = AppSpace.gutterOf(context);
    final matches = _filter == null
        ? _results
        : _results.where((item) => item.kind == _filter).toList();
    final first = matches.firstOrNull;
    final exact = first != null && first.term != null && first.names.contains(widget.query)
        ? first
        : null;
    // Keep the best match first and preserve the search ranking within each group.
    final groups = <_SearchKind, List<_SearchEntry>>{};
    for (final entry in matches) {
      if (entry == exact) continue;
      (groups[entry.kind] ??= []).add(entry);
    }
    return CustomScrollView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverLayoutBuilder(
          builder: (context, constraints) {
            final header = ColoredBox(
              color: LearnColors.of(context).paper,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 8),
                child: _SearchFilters(
                  counts: _counts,
                  total: _results.length,
                  selected: _filter,
                  onSelect: _choose,
                  searching: searching,
                ),
              ),
            );
            // Let wrapped filters scroll away on short views, particularly
            // while the keyboard is open or system text is enlarged.
            final tall = MediaQuery.textScalerOf(context).scale(15) > 20;
            final available =
                constraints.viewportMainAxisExtent - LearnPage.bottomInsetOf(context);
            return tall || available < 360
                ? SliverToBoxAdapter(child: header)
                : PinnedHeaderSliver(child: header);
          },
        ),
        if (exact?.term case final term?)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              child: _DefinitionMatch(term: term),
            ),
          ),
        for (final group in groups.entries) ...[
          if (groups.length > 1 || exact != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 4),
                child: Semantics(
                  header: true,
                  child: AyreText(
                    group.key == _SearchKind.terms && exact != null
                        ? 'Related terms'
                        : group.key.label,
                    style: LearnColors.of(context).kicker,
                  ),
                ),
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            sliver: SliverList.builder(
              itemCount: group.value.length,
              itemBuilder: (context, i) => group.value[i].row(context),
            ),
          ),
        ],
        SliverToBoxAdapter(
          child: SizedBox(
            height: AppSpace.s34 + LearnPage.bottomInsetOf(context),
          ),
        ),
      ],
    );
  }
}

class _SearchFilters extends StatelessWidget {
  const _SearchFilters({
    required this.counts,
    required this.total,
    required this.selected,
    required this.onSelect,
    required this.searching,
  });

  final Map<_SearchKind, int> counts;
  final int total;
  final _SearchKind? selected;
  final ValueChanged<_SearchKind?> onSelect;
  final bool searching;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final count = counts[selected] ?? total;
    final category = selected?.label ?? (counts.length > 1 ? 'All' : null);
    final summary = count == 0 && searching
        ? 'Searching lessons…'
        : '$count ${count == 1 ? 'result' : 'results'}'
              '${category == null ? '' : ' · $category'}';
    final resultCount = Semantics(
      liveRegion: true,
      child: AyreText(
        summary,
        style: c.meta.copyWith(fontWeight: FontWeight.w700),
      ),
    );
    if (counts.length < 2) return resultCount;
    return _CountTabs(
      summary: summary,
      entries: [
        ('All', total, selected == null, () => onSelect(null)),
        for (final kind in _SearchKind.values)
          if (counts[kind] case final matches?)
            (kind.label, matches, selected == kind, () => onSelect(kind)),
      ],
    );
  }
}

/// A single shelf for compact counts, wrapping by whole choices at large sizes.
class _CountTabs extends StatelessWidget {
  const _CountTabs({required this.entries, required this.summary});

  final List<(String, int, bool, VoidCallback)> entries;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final style = c.meta.copyWith(fontWeight: FontWeight.w700, fontSize: 14);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: summary,
      liveRegion: true,
      child: LayoutBuilder(
        builder: (context, bounds) {
          final equal = bounds.maxWidth / entries.length;
          final fits = entries.every(
            (entry) => singleLineTextWidth(context, '${entry.$1} ${entry.$2}', style) + 8 <= equal,
          );
          return DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Wrap(
              spacing: fits ? 0 : 8,
              children: [
                for (final (label, count, selected, select) in entries)
                  SizedBox(
                    width: fits ? equal : null,
                    child: Semantics(
                      selected: selected,
                      child: InkWell(
                        onTap: select,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: selected ? c.forest : Colors.transparent,
                                width: 3,
                              ),
                            ),
                          ),
                          child: Center(
                            widthFactor: 1,
                            heightFactor: 1,
                            child: AyreText(
                              '$label $count',
                              style: style.copyWith(color: selected ? c.forest : c.muted),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DefinitionMatch extends StatelessWidget {
  const _DefinitionMatch({required this.term});

  final GlossaryTerm term;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm, bottom: AppSpace.xs),
      child: AyreCard(
        onTap: () => showDefinition(context, term),
        color: c.sage,
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AyreIcon(AyreGlyph.learn, size: 18, color: c.forest),
                const SizedBox(width: AppSpace.xs),
                Expanded(child: Text('Definition', style: c.kicker)),
                AyreIcon(AyreGlyph.forward, size: 18, color: c.muted),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            AyreText(term.label, style: c.sectionTitle),
            const SizedBox(height: AppSpace.xxs),
            AyreText(term.definition, style: c.reading),
          ],
        ),
      ),
    );
  }
}

/// The empty state has no dependency on the search index.
class _SearchStart extends StatelessWidget {
  const _SearchStart({required this.onSelect, this.noMatches = false});

  final ValueChanged<String> onSelect;
  final bool noMatches;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.catalogueOf(context);
    final links = _quickLinks(library);
    final c = LearnColors.of(context);
    final gutter = AppSpace.gutterOf(context);
    return ListView.builder(
      primary: false,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        gutter,
        AppSpace.lg,
        gutter,
        AppSpace.s34 + LearnPage.bottomInsetOf(context),
      ),
      itemCount: links.length + 1,
      itemBuilder: (context, i) {
        if (i > 0) {
          final (label, icon, _, page) = links[i - 1];
          return LearnRow(
            title: label,
            leading: AyreIcon(icon, color: c.forest, size: 21),
            onTap: () => showLearnPage(context, page),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              liveRegion: noMatches,
              child: Text(
                noMatches ? 'No matches found' : 'Explore a topic',
                style: c.sectionTitle,
              ),
            ),
            const SizedBox(height: AppSpace.xxs),
            Text(
              noMatches
                  ? 'Try a shorter phrase or choose a topic below.'
                  : 'Search by topic, term or lesson number.',
              style: c.meta,
            ),
            const SizedBox(height: AppSpace.md),
            _TopicShortcuts(onSelect: onSelect),
            const LearnHeading('Quick links'),
          ],
        );
      },
    );
  }
}

class _TopicShortcuts extends StatelessWidget {
  const _TopicShortcuts({required this.onSelect});

  final ValueChanged<String> onSelect;

  static const _topics = [
    ('Stop loss', AyreGlyph.shield),
    ('Position size', AyreGlyph.sliders),
    ('Weekly report', AyreGlyph.report),
    ('Compounding', AyreGlyph.trendUp),
  ];

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final style = AppTypo.bodyStrong(context.tokens, color: c.forest);
    const gap = AppSpace.xs;
    const iconSize = 18.0;
    const padding = AppSpace.sm;
    final labelWidth = _topics
        .map((topic) => singleLineTextWidth(context, topic.$1, style))
        .reduce(math.max);
    final minimum = 2 * padding + iconSize + gap + labelWidth;
    return LayoutBuilder(
      builder: (context, bounds) {
        final columns = bounds.maxWidth >= minimum * 4 + gap * 3
            ? 4
            : bounds.maxWidth >= minimum * 2 + gap
            ? 2
            : 1;
        final width = (bounds.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (label, icon) in _topics)
              SizedBox(
                width: width,
                child: TextButton(
                  onPressed: () => onSelect(label),
                  style: TextButton.styleFrom(
                    minimumSize: const Size.square(AppSpace.minTarget),
                    foregroundColor: c.forest,
                    backgroundColor: c.sage,
                    padding: const EdgeInsets.symmetric(
                      horizontal: padding,
                      vertical: AppSpace.xs,
                    ),
                    shape: const RoundedRectangleBorder(borderRadius: AppShape.field),
                  ),
                  child: Row(
                    children: [
                      AyreIcon(icon, size: iconSize, color: c.forest),
                      const SizedBox(width: gap),
                      Expanded(child: Text(label, style: style)),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// Match the art and the enlarged-text breakpoint used by LessonRow.
Widget? _searchIcon(BuildContext context, AyreGlyph icon) {
  if (MediaQuery.textScalerOf(context).scale(16) > 20) return null;
  final c = LearnColors.of(context);
  return Container(
    width: 52,
    height: 52,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: c.sage, borderRadius: AppShape.field),
    child: AyreIcon(icon, color: c.forest, size: 23),
  );
}
