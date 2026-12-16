import 'dart:async';

import 'package:flutter/material.dart';

import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_catalog.dart';
import '../learning/learning_glossary.dart';
import '../learning/learning_repository.dart';
import '../services/app_lifecycle.dart';
import '../widgets/ayre_charts.dart';
import '../widgets/ayre_tab_scroll.dart';
import 'daily_concept_screen.dart';
import 'learning_library.dart';

class LearnTab extends StatefulWidget {
  const LearnTab({
    super.key,
    required this.repository,
    this.active = true,
    this.scrollController,
  });

  final LearningRepository repository;
  final bool active;
  final ScrollController? scrollController;

  @override
  State<LearnTab> createState() => _LearnTabState();
}

class _LearnTabState extends State<LearnTab> {
  DateTime _day = DateTime.now();
  Timer? _midnight;

  void _rollDay() {
    _midnight?.cancel();
    _day = DateTime.now();
    if (!widget.active) return;
    final tomorrow = DateTime(_day.year, _day.month, _day.day + 1);
    _midnight = Timer(tomorrow.difference(_day), () {
      if (mounted) setState(_rollDay);
    });
  }

  @override
  void initState() {
    super.initState();
    _rollDay();
    if (widget.active) widget.repository.ensureLoaded();
    AppLifecycleService.instance.addListener(_resume);
  }

  @override
  void didUpdateWidget(LearnTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) {
      _rollDay();
      if (widget.active) widget.repository.ensureLoaded();
    }
  }

  void _resume() {
    if (!widget.active) return;
    setState(_rollDay);
    if (AppLifecycleService.instance.lastAway >= const Duration(seconds: 30)) {
      unawaited(widget.repository.refresh());
    }
  }

  @override
  void dispose() {
    _midnight?.cancel();
    AppLifecycleService.instance.removeListener(_resume);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final suggestion = library.upNext;
    final total = library.articles.length;
    final done = library.articles.where(library.explored).length;
    final featured = library.find('gap_stop')!;
    return ColoredBox(
      color: c.paper,
      child: SafeArea(
        bottom: false,
        child: AyreTabScroll(
          controller: widget.scrollController,
          maxWidth: 760,
          onRefresh: library.refresh,
          children: [
            Row(
              children: [
                Expanded(child: Semantics(
                  header: true,
                  child: Text('Learn', style: c.title(36)),
                )),
                IconButton(
                  tooltip: 'Search Learn',
                  icon: Icon(Icons.search_rounded, color: c.forest),
                  onPressed: () => showLearnPage(context, const LearningSearch()),
                ),
                IconButton(
                  tooltip: 'Your library',
                  icon: Icon(Icons.bookmarks_outlined, color: c.forest),
                  onPressed: () => showLearnPage(context, const SavedLibrary()),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ProgressRing(
                  value: total == 0 ? 0 : done / total,
                  size: 28, thickness: 3, showPercent: false,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$done of $total lessons  ·  ${library.progress.weeklyMinutes} min this week',
                    style: c.meta,
                  ),
                ),
              ],
            ),
            if (library.historyNotice case final message?) ...[
              const SizedBox(height: 8),
              Text(message, style: c.meta),
            ],
            const SizedBox(height: 18),
            DailyConceptHero(day: _day),
            if (suggestion != null)
              _UpNext(lesson: suggestion, resume: library.resume != null)
            else if (total > 0)
              LearnRow(
                title: 'All caught up',
                subtitle: 'Revisit a lesson or explore a saved note.',
                onTap: () => showLearnPage(context, const SavedLibrary()),
              ),
            LearnHeading(
              'Learning paths',
              action: 'View all',
              onTap: () => showLearnPage(context, const BrowseLessons()),
            ),
            _PathRail(subjects: library.collections.toList()),
            LearnHeading(
              'Learn by doing',
              action: 'All labs',
              onTap: () => showLearnPage(context, const BrowseLessons(labs: true)),
            ),
            Material(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => openLesson(context, featured, lab: true),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 124,
                        child: LearnArt(
                          subject: featured.subject.id,
                          concept: featured.key,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(featured.guide!.hook, style: c.title(23)),
                      const SizedBox(height: 8),
                      Text('Move the opening price and watch where the order fills.',
                          style: c.reading),
                      const SizedBox(height: 12),
                      Text('Explore the gap  →', style: c.label),
                    ],
                  ),
                ),
              ),
            ),
            const LearnHeading('Tools and reflection'),
            LearnRow(
              title: 'Glossary',
              leading: Icon(Icons.menu_book_outlined, color: c.forest),
              onTap: () => showLearnPage(context, const GlossaryScreen()),
            ),
            ...toolRows(context),
            if (library.delayed)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text('Showing offline lessons. Pull down to refresh.',
                    style: c.meta),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _UpNext extends StatelessWidget {
  const _UpNext({required this.lesson, required this.resume});

  final Lesson lesson;
  final bool resume;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final path = library.inSubject(lesson.subject);
    final done = path.where(library.explored).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LearnHeading(resume ? 'Continue' : 'Up next'),
        LearnRow(
          title: lesson.title,
          subtitle: '${lesson.minutes} min  ·  ${lesson.subject.title}\n'
              '$done of ${path.length} lessons complete',
          leading: ProgressRing(
            value: path.isEmpty ? 0 : done / path.length,
            size: 44, thickness: 4, showPercent: false,
            label: Icon(Icons.play_arrow_rounded, color: LearnColors.of(context).forest),
          ),
          onTap: () => openLesson(context, lesson, resume: true),
        ),
      ],
    );
  }
}

class _PathRail extends StatefulWidget {
  const _PathRail({required this.subjects});

  final List<LearningSubject> subjects;

  @override
  State<_PathRail> createState() => _PathRailState();
}

class _PathRailState extends State<_PathRail> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Wrap text naturally at every scale. The tallest card sets the rail height.
  void _snap(double stride) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final position = _scroll.position;
      if (position.isScrollingNotifier.value) return;
      final end = position.maxScrollExtent;
      final offset = position.pixels;
      final nearest = (offset / stride).round() * stride;
      final target = (end - offset).abs() < (nearest - offset).abs()
          ? end : nearest.clamp(0.0, end).toDouble();
      if ((target - offset).abs() < 1) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(target);
      } else {
        _scroll.animateTo(target,
            duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final width = (250.0 * scale).clamp(
          constraints.maxWidth * 0.38, constraints.maxWidth * 0.86,
        ).toDouble();
        const gap = 12.0;
        return NotificationListener<ScrollEndNotification>(
          onNotification: (notice) {
            if (notice.depth == 0) _snap(width + gap);
            return false;
          },
          child: SingleChildScrollView(
            key: const PageStorageKey('learning-paths'),
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final subject in widget.subjects) ...[
                    if (subject != widget.subjects.first) const SizedBox(width: gap),
                    SizedBox(width: width, child: _PathCard(subject: subject)),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PathCard extends StatelessWidget {
  const _PathCard({required this.subject});

  final LearningSubject subject;

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final lessons = library.inSubject(subject);
    final done = lessons.where(library.explored).length;
    final minutes = lessons.fold<int>(0, (sum, item) => sum + item.minutes);
    final radius = BorderRadius.circular(18);
    return Material(
      color: c.tint(subject.id),
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => showLearnPage(context, SubjectScreen(subject: subject)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 80,
                      child: LearnArt(subject: subject.id, compact: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox.square(
                    dimension: 32,
                    child: ProgressRing(
                      value: lessons.isEmpty ? 0 : done / lessons.length,
                      size: 32, thickness: 3, showPercent: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(subject.title, style: c.title(22)),
              const Spacer(),
              const SizedBox(height: 6),
              Text('$done of ${lessons.length} complete  ·  $minutes min', style: c.meta),
            ],
          ),
        ),
      ),
    );
  }
}
