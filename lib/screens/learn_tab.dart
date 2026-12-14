import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../learning/learning_catalog.dart';
import '../learning/learning_glossary.dart';
import '../learning/lesson_progress.dart';
import '../services/app_lifecycle.dart';
import '../services/auth_service.dart';
import '../services/market_data_service.dart';
import '../services/market_models.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_charts.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_masthead.dart';
import '../widgets/ayre_stat_tile.dart';
import '../widgets/ayre_tab_scroll.dart';
import '../widgets/responsive.dart';
import 'daily_concept_screen.dart';
import 'lesson_screen.dart';

/// Learn — the trading library (Spec §13.4).
///
/// Rebuilt in Phase 5 to §13.4's two parts: a continue card carrying a
/// [ProgressRing], and a course list that animates its own completion state
/// change.
///
/// v3 listed every course identically and left the user to find where they
/// were. The continue card fixes that — the thing you were last doing gets the
/// ring and the top of the page, everything else is a list beneath it.
///
/// v5 (redesign plan Phase 5): eyebrow / title / subhead header, two stat tiles
/// (the shared [AyreStatTile]), a subject filter row, the calm centered empty
/// and failed states ([CalmStatePanel]), and a static footer info card.
///
/// **The filter pills are the feed's real subjects, not a fixed set.** The
/// reference image's All / Basics / Technical / Fundamental / Psychology are
/// example labels; the backend's `category` is free text (and null on most
/// articles), so the row is built from whatever categories the loaded courses
/// actually carry, and hidden while there is nothing to choose between.
class LearnTab extends StatefulWidget {
  const LearnTab({
    super.key,
    required this.marketData,
    this.active = true,
    this.scrollController,
  });

  final MarketDataService marketData;

  /// See [HomeTab.active] — defers this tab's first load until it's
  /// actually selected, instead of firing on shell mount alongside every
  /// other tab.
  final bool active;

  /// Optional controller for the tab's scroll view (A2: re-tap scrolls to
  /// top). Null keeps the previous behaviour.
  final ScrollController? scrollController;

  @override
  State<LearnTab> createState() => _LearnTabState();
}

class _LearnTabState extends State<LearnTab> {
  DataResult<List<Course>>? _result;
  String? _progressOwner;
  LessonProgressSnapshot _savedProgress = const LessonProgressSnapshot();

  /// The selected subject filter; null means "All".
  String? _category;
  bool _hasShownCourses = false;
  bool _animateCourses = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) _load(initial: true);
    LessonProgress.revisions.addListener(_loadProgress);
    AuthService.instance.user.addListener(_loadProgress);
    unawaited(_loadProgress());
    AppLifecycleService.instance.addListener(_onAppResumed);
  }

  /// Fired once, shortly after the app returns to the foreground. Reloads
  /// silently if the app was away long enough for the library to be out of
  /// date.
  void _onAppResumed() {
    if (!mounted || !widget.active || _result == null) return;
    if (AppLifecycleService.instance.lastAway < const Duration(seconds: 30)) {
      return;
    }
    _load(initial: true);
  }

  @override
  void dispose() {
    AppLifecycleService.instance.removeListener(_onAppResumed);
    AuthService.instance.user.removeListener(_loadProgress);
    LessonProgress.revisions.removeListener(_loadProgress);
    super.dispose();
  }

  @override
  void didUpdateWidget(LearnTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active && _result == null) {
      _load(initial: true);
    }
  }

  Future<void> _load({bool initial = false}) async {
    final fetched = await widget.marketData.getCourses();
    if (!mounted) return;
    setState(() {
      final result = fetched.keepingLastGood(_result);
      final hasCourses = result.value?.isNotEmpty == true;
      _result = fetched.isFailed && result.isReady
          ? DataResult.ready(result.value, stale: true)
          : result;
      _animateCourses =
          hasCourses && !_hasShownCourses && !result.stale && !fetched.isFailed;
      _hasShownCourses = _hasShownCourses || hasCourses;
      // A refresh can drop a subject entirely; a filter left pointing at it
      // would show an empty library with no way to see why.
      final subjects = _subjects;
      if (_category != null && !subjects.contains(_category)) _category = null;
    });
    if (!initial) HapticFeedback.mediumImpact();
  }

  Future<void> _loadProgress() async {
    final owner = AuthService.instance.currentUser?.uid;
    final progress = await LessonProgress.load(owner);
    if (mounted && AuthService.instance.currentUser?.uid == owner) {
      setState(() {
        _progressOwner = owner;
        _savedProgress = progress;
      });
    }
  }

  LessonProgressSnapshot get _progress =>
      _progressOwner == AuthService.instance.currentUser?.uid
      ? _savedProgress
      : const LessonProgressSnapshot();

  List<Course> get _courses {
    final bundled = {
      for (final course in bundledLessons) course.learningKey: course,
    };
    final courses = {...bundled};
    for (final course in _result?.value ?? const <Course>[]) {
      final key = course.learningKey;
      courses[key] =
          bundled[key]?.withPublishedDetails(course) ?? courses[key] ?? course;
    }
    return courses.values.toList(growable: false);
  }

  /// Distinct subjects in first-seen order.
  List<String> get _subjects =>
      _courses.map((course) => course.category).toSet().toList();

  bool _isComplete(Course course) =>
      _progress.completed.contains(course.learningKey) ||
      (course.progress ?? 0) >= 1;

  void _selectSubject(String? subject) {
    if (subject == _category) return;
    HapticFeedback.selectionClick();
    setState(() {
      _category = subject;
      _animateCourses = false;
    });
  }

  /// Resume the last open lesson or a partially completed online course.
  Course? _inProgress(List<Course> courses) {
    Course? best;
    for (final course in courses) {
      if (_isComplete(course)) continue;
      if (course.learningKey == _progress.lastOpened) return course;
      final p = course.progress;
      if (p == null || p <= 0) continue;
      if (best == null || p > best.progress!) best = course;
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    const tone = AyreMastTone.learn;
    final p = tone.paletteOf(t);
    final courses = _courses;
    final subjects = _subjects;
    final columns = AppBreakpoints.columns(context);
    final resume = _inProgress(courses);
    final completed = courses.where(_isComplete).length;
    final visible = _category == null
        ? courses
        : courses.where((course) => course.category == _category).toList();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final library = KeyedSubtree(
      key: ValueKey(_category),
      child: _list(columns, visible),
    );
    final stats = [
      AyreStatTile(
        value: '${subjects.length}',
        label: 'Subjects',
        animate: _result?.stale != true,
      ),
      AyreStatTile(
        value: '${courses.length}',
        label: 'Lessons',
        animate: _result?.stale != true,
      ),
    ];

    return AyreTabScroll(
      eager: true,
      controller: widget.scrollController,
      onRefresh: _load,
      maxWidth: columns > 1 ? 960 : null,
      header: AyreMastScaffold(
        mast: AyreMasthead.tab(
          tone: tone,
          overlap: AppShape.mastOverlap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Learning Hub',
                  style: AppTypo.pageTitle(t, color: p.ink),
                ),
              ),
              const SizedBox(height: AppSpace.xxs),
              Text(
                'Understand the stock market better.',
                style: AppTypo.subtitle(t, color: p.muted),
              ),
            ],
          ),
        ),
        overlapChild: LayoutBuilder(
          builder: (context, constraints) {
            const gap = AppSpace.cardGap;
            final tileWidth = (constraints.maxWidth - gap) / 2;
            if (stats.any(
              (tile) => tile.singleLineWidth(context) > tileWidth,
            )) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  stats.first,
                  const SizedBox(height: gap),
                  stats.last,
                ],
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: stats.first),
                  const SizedBox(width: gap),
                  Expanded(child: stats.last),
                ],
              ),
            );
          },
        ),
      ),
      children: [
        const SizedBox(height: AppSpace.s13),
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: [
            AyreButton(
              label: 'Glossary',
              glyph: AyreGlyph.search,
              expand: false,
              kind: AyreButtonKind.outline,
              onPressed: () => _show(const GlossaryScreen()),
            ),
            AyreButton(
              label: 'Daily concept',
              glyph: AyreGlyph.bell,
              expand: false,
              kind: AyreButtonKind.outline,
              onPressed: () => _show(const DailyConceptScreen()),
            ),
          ],
        ),
        if (_result?.stale == true) ...[
          const SizedBox(height: AppSpace.s13),
          Text('Showing saved online lessons.', style: AppTypo.meta(t)),
        ] else if (_result?.isFailed == true) ...[
          const SizedBox(height: AppSpace.s13),
          Text('Online lessons are temporarily unavailable.', style: AppTypo.meta(t)),
        ],
        if (resume != null) ...[
          const SizedBox(height: AppSpace.s13),
          Entrance(
            animate: _animateCourses,
            child: _ContinueCard(course: resume, onTap: () => _open(resume)),
          ),
        ],
        const SizedBox(height: AppSpace.s13),
        SectionLabel(
          label: 'Library',
          subtitle: '$completed of ${courses.length} lessons complete',
        ),
        if (subjects.length > 1) ...[
          _SubjectFilter(
            subjects: subjects,
            selected: _category,
            onSelected: _selectSubject,
          ),
          const SizedBox(height: AppSpace.s8),
        ],
        if (reduceMotion)
          library
        else
          AnimatedSize(
            alignment: Alignment.topCenter,
            duration: AppMotion.expand,
            curve: AppMotion.easeInOut,
            child: AnimatedSwitcher(
              duration: AppMotion.expand,
              switchInCurve: AppMotion.easeInOut,
              switchOutCurve: AppMotion.easeInOut,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [
                  for (final child in previous)
                    ExcludeFocus(
                      child: ExcludeSemantics(
                        child: IgnorePointer(child: child),
                      ),
                    ),
                  ?current,
                ],
              ),
              child: library,
            ),
          ),
        const SizedBox(height: AppSpace.sectionGap),
        const _LearnFooter(),
      ],
    );
  }

  Widget _list(int columns, List<Course> courses) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - (columns - 1) * AppSpace.cardGap) / columns;
        return Wrap(
          spacing: AppSpace.cardGap,
          runSpacing: AppSpace.cardGap,
          children: [
            for (final (index, course) in courses.indexed)
              SizedBox(
                width: width,
                child: Entrance(
                  index: index,
                  animate: _animateCourses,
                  child: _CourseRow(
                    course: course,
                    complete: _isComplete(course),
                    onTap: () => _open(course),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _open(Course course) {
    HapticFeedback.selectionClick();
    _show(LessonScreen(course: course));
  }

  void _show(Widget page) {
    Navigator.of(context).push(terminalRoute<void>(builder: (_) => page));
  }
}

// ─── Subject filter ────────────────────────────────────────────────────────

/// The horizontal pill row (§2.3): "All", then one pill per subject in the
/// loaded library. The active pill is the solid-accent [AyreFilterChip] the
/// app already uses for Signals' filters — same component, same 44pt target,
/// same not-colour-only selected state.
class _SubjectFilter extends StatelessWidget {
  const _SubjectFilter({
    required this.subjects,
    required this.selected,
    required this.onSelected,
  });

  final List<String> subjects;

  /// The selected subject, or null for "All".
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final subject in <String?>[null, ...subjects]) ...[
              if (subject != null) const SizedBox(width: AppSpace.xs),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: AyreFilterChip(
                  label: subject ?? 'All',
                  selected: subject == selected,
                  onTap: () => onSelected(subject),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Footer ────────────────────────────────────────────────────────────────

/// The short line at the foot of the page: one plain sentence saying what
/// this tab is. Not a warning card, and not a course platform — just
/// reading material about the stock market.
class _LearnFooter extends StatelessWidget {
  const _LearnFooter();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: Text(
        'Learn how the market works.',
        textAlign: TextAlign.center,
        style: AppTypo.hint(t, color: t.foregroundMuted),
      ),
    );
  }
}

// ─── Continue card ─────────────────────────────────────────────────────────

/// §13.4's continue card: the ring, the course, and one clear action.
///
/// The ring is the reason this card exists rather than being another list row
/// — a proportion read as a shape is the one thing a row of text can't do, and
/// the same argument any progress ring makes.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final progress = course.progress;
    final progressLabel = course.progress == null
        ? 'Pick up where you left off'
        : '${course.lessonsDone} of ${course.lessonsTotal} lessons';
    final ring = progress == null ? null : ProgressRing(value: progress);
    final labelStyle = AppTypo.label(t, color: t.accentInk);
    final titleStyle = AppTypo.sectionTitle(t);
    final description = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('CONTINUE', style: labelStyle),
        const SizedBox(height: AppSpace.xxs),
        Text(course.title, style: titleStyle),
        const SizedBox(height: AppSpace.xxs),
        Text(progressLabel, style: AppTypo.hint(t)),
      ],
    );
    final chevron = AyreIcon(AyreGlyph.forward, size: 16, color: t.accentInk);

    return Semantics(
      button: true,
      label: 'Continue, ${course.title}, $progressLabel',
      onTap: onTap,
      excludeSemantics: true,
      child: AyreCard(
        onTap: onTap,
        notch: true,
        padding: const EdgeInsets.all(AppSpace.lg),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final descriptionWidth = course.title
                .split(RegExp(r'\s+'))
                .fold<double>(
                  singleLineTextWidth(context, 'CONTINUE', labelStyle),
                  (width, word) => math.max(
                    width,
                    singleLineTextWidth(context, word, titleStyle),
                  ),
                );
            final minimumWidth =
                (ring == null ? 0 : ring.diameterOf(context) + AppSpace.md) +
                descriptionWidth +
                AppSpace.xs +
                16;
            if (minimumWidth <= constraints.maxWidth) {
              return Row(
                children: [
                  if (ring != null) ...[
                    ring,
                    const SizedBox(width: AppSpace.md),
                  ],
                  Expanded(child: description),
                  const SizedBox(width: AppSpace.xs),
                  chevron,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ring != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ring,
                        ),
                      ),
                      const SizedBox(width: AppSpace.xs),
                      chevron,
                    ],
                  ),
                  const SizedBox(height: AppSpace.s8),
                ],
                description,
              ],
            );
          },
        ),
      ),
    );
  }
}

// ─── Course row ────────────────────────────────────────────────────────────

class _CourseRow extends StatelessWidget {
  const _CourseRow({
    required this.course,
    required this.complete,
    required this.onTap,
  });

  final Course course;
  final bool complete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final progress = course.progress;
    final lessons = '${course.lessonsDone} of ${course.lessonsTotal} lessons';
    final spoken = [
      course.title,
      course.category,
      if (complete) 'Complete' else if (progress != null) lessons,
    ].join(', ');

    return Semantics(
      button: true,
      label: spoken,
      onTap: onTap,
      excludeSemantics: true,
      child: AyreCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: AppShape.iconTileSize,
                  height: AppShape.iconTileSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.surfaceRaised,
                    borderRadius: AppShape.field,
                  ),
                  child: AyreIcon(
                    complete ? AyreGlyph.check : AyreGlyph.course,
                    size: 20,
                    color: complete ? t.positiveText : t.accentInk,
                  ),
                ),
                const SizedBox(width: AppSpace.s13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.title, style: AppTypo.cardTitle(t)),
                      const SizedBox(height: 3),
                      Text(course.category, style: AppTypo.meta(t)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s8),
                AyreIcon(AyreGlyph.forward, size: 16, color: t.foregroundMuted),
              ],
            ),
            if (complete) ...[
              const SizedBox(height: AppSpace.s13),
              const AyreChip(label: 'Complete', tone: ChipTone.success),
            ] else if (progress != null) ...[
              const SizedBox(height: AppSpace.s13),
              ProgressRule(value: progress),
              const SizedBox(height: AppSpace.s8),
              Text(lessons, style: AppTypo.meta(t)),
            ] else if (course.body.isNotEmpty) ...[
              const SizedBox(height: AppSpace.s8),
              Text(textPreview(course.body, words: 18), style: AppTypo.body(t)),
            ],
          ],
        ),
      ),
    );
  }
}

