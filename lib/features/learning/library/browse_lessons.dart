part of 'learning_library.dart';

class BrowseLessons extends StatefulWidget {
  const BrowseLessons({super.key, this.labs = false, this.calculators = false});

  final bool labs;
  final bool calculators;

  @override
  State<BrowseLessons> createState() => _BrowseLessonsState();
}

const _calculators = <String, (String, String)>{
  'loss_recovery': ('Loss recovery', 'Gain needed to recover'),
  'position_size': ('Position size', 'Shares within your risk budget'),
  'risk_win_rate': ('Risk and win rate', 'Wins needed to break even'),
  'cost_drag': ('Trading costs', 'Your result after costs'),
  'compounding': ('Compounding', 'Steady growth and setbacks'),
  'option_payoff': ('Option payoff', 'Buyer’s result at expiry'),
  'leverage_lots': ('Leverage and lots', 'Price changes across a lot'),
};

// A published lesson can contain several activities. Open the page that
// contains the chosen calculator, even when a different lab comes first.
Iterable<({String title, String detail, String step})> _calculatorsFor(
  Lesson lesson,
) sync* {
  final listed = <String>{};
  for (final page in lesson.pages) {
    for (final block in page.blocks) {
      final key = block.widgetKey;
      final calculator = _calculators[key];
      if (key != null && calculator != null && listed.add(key)) {
        yield (title: calculator.$1, detail: calculator.$2, step: page.id);
      }
    }
  }
}

class _BrowseLessonsState extends State<BrowseLessons> {
  String _path = '';

  Future<void> _choose(List<LearningSubject> paths) async {
    final selected = await showAyreSheet<String>(
      context: context,
      builder: (sheet) => AyreSheet(
        title: 'Filter by path',
        child: Column(
          children: [
            for (final (key, label) in [
              ('', 'All paths'),
              for (final path in paths) (path.id, path.title),
            ])
              Semantics(
                selected: key == _path,
                child: LearnRow(
                  title: label,
                  trailing: key == _path
                      ? AyreIcon(
                          AyreGlyph.check,
                          color: LearnColors.of(sheet).forest,
                        )
                      : null,
                  onTap: () => Navigator.of(sheet).pop(key),
                ),
              ),
          ],
        ),
      ),
    );
    if (mounted && selected != null) setState(() => _path = selected);
  }

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final groups = <LearningSubject, List<Widget>>{};
    for (final subject in library.collections) {
      final rows = <Widget>[];
      for (final lesson in library.inSubject(subject)) {
        if (widget.calculators) {
          for (final calculator in _calculatorsFor(lesson)) {
            rows.add(
              LearnRow(
                title: calculator.title,
                subtitle: calculator.detail,
                leading: AyreIcon(
                  AyreGlyph.sliders,
                  color: c.chapterInk(subject.id),
                ),
                onTap: () =>
                    openLesson(context, lesson, initialStep: calculator.step),
              ),
            );
          }
        } else if (!widget.labs || _activityFor(lesson) != null) {
          rows.add(LessonRow(lesson: lesson, lab: widget.labs));
        }
      }
      if (rows.isNotEmpty) groups[subject] = rows;
    }
    final filter = groups.keys.where((s) => s.id == _path).firstOrNull;
    final items = <Widget>[
      if (widget.calculators)
        Text(
          'Change one number at a time to see its effect on the result.',
          style: c.reading,
        )
      else if (widget.labs)
        Text(
          'Choose an activity. Use Explain for a worked example or Contents '
          'to move through the lesson.',
          style: c.reading,
        ),
      if (widget.calculators || widget.labs)
        LearnDisclosure(
          title: 'About the examples',
          child: Text(
            'Examples use simplified assumptions. A real order may fill at a '
            'different price or stay unfilled. Fees can change the result.',
            style: c.reading,
          ),
        ),
      if (groups.isEmpty) Text('No lessons available.', style: c.reading),
    ];
    for (final subject in groups.keys) {
      if (filter != null && subject.id != filter.id) continue;
      items.add(
        LearnHeading(
          subject.title,
          action: 'View path',
          onTap: () => showLearnPage(context, SubjectScreen(subject: subject)),
        ),
      );
      items.addAll(groups[subject]!);
    }
    return LearnPage(
      title: widget.calculators
          ? 'Educational calculators'
          : widget.labs
          ? 'Interactive lessons'
          : 'All lessons',
      actions: [
        IconButton(
          tooltip: 'Search Learn',
          onPressed: () => openLearnSearch(context),
          icon: AyreIcon(AyreGlyph.search, color: c.forest),
        ),
      ],
      child: Column(
        children: [
          if (groups.length > 1)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpace.gutterOf(context),
              ),
              child: LearnRow(
                title: filter?.title ?? 'All paths',
                leading: AyreIcon(AyreGlyph.filter, color: c.forest),
                trailing: AyreIcon(AyreGlyph.down, color: c.forest),
                onTap: () => _choose(groups.keys.toList()),
              ),
            ),
          Expanded(
            child: LearnList(key: ValueKey(filter?.id), children: items),
          ),
        ],
      ),
    );
  }
}

class ReflectionTool extends StatelessWidget {
  const ReflectionTool({super.key, required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return LearnPage(
      title: lesson.key == 'trade_journal'
          ? 'Personal journal'
          : 'Review checklist',
      child: LearnList(
        children: [
          if (lesson.key != 'trade_journal') ...[
            AyreText(
              lesson.course.body,
              style: LearnColors.of(context).reading,
            ),
            const SizedBox(height: 20),
          ],
          buildBehaviorLab(lesson.key)!,
          const LearnHeading('Related reading'),
          LessonRow(lesson: lesson),
        ],
      ),
    );
  }
}
