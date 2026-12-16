import 'dart:async';

import 'package:flutter/material.dart';

import '../learning/learn_art.dart';
import '../learning/learn_design.dart';
import '../learning/learning_catalog.dart';
import '../learning/learning_glossary.dart';
import '../learning/learning_repository.dart';
import '../services/app_lifecycle.dart';
import '../widgets/ayre_charts.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_masthead.dart';
import '../widgets/ayre_icons.dart';
import 'practice_screen.dart';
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
    final done = library.articles.where(library.explored).toList();
    final labs = library.articles.where((item) => item.hasLab);
    final featured =
        labs.where((lesson) => !library.explored(lesson)).firstOrNull ??
        labs.firstOrNull;
    final mast = context.tokens.mastLearn;
    final days = library.progress.days.length;
    return AyreTabScroll(
      controller: widget.scrollController,
      maxWidth: 760,
      onRefresh: library.refresh,
      header: AyreMasthead.tab(
        tone: AyreMastTone.learn,
        height: 146,
        overlap: 26,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Learn',
                  style: AppTypo.pageTitle(context.tokens, color: mast.ink),
                ),
              ),
            ),
            MastIconButton(
              tone: AyreMastTone.learn,
              semanticLabel: 'Search Learn',
              child: AyreIcon(AyreGlyph.search, color: mast.ink),
              onTap: () => showLearnPage(context, const LearningSearch()),
            ),
            MastIconButton(
              tone: AyreMastTone.learn,
              semanticLabel: 'Your library',
              child: AyreIcon(AyreGlyph.learn, color: mast.ink),
              onTap: () => showLearnPage(context, const SavedLibrary()),
            ),
          ],
        ),
      ),
      children: [
        Entrance(
          child: DailyConceptHero(day: _day, suggestion: suggestion),
        ),
        if (library.historyNotice case final message?) ...[
          const SizedBox(height: 8),
          Text(message, style: c.meta),
        ],
        LearnHeading(
          'Learning paths',
          action: 'View all',
          onTap: () => showLearnPage(context, const BrowseLessons()),
        ),
        if (library.collections.isNotEmpty)
          Entrance(
            index: 1,
            child: _PathRail(subjects: library.collections.toList()),
          ),
        const LearnHeading('Tools'),
        const _Tools(),
        if (featured != null) ...[
          LearnHeading(
            'Learn by doing',
            action: 'All labs',
            onTap: () =>
                showLearnPage(context, const BrowseLessons(labs: true)),
          ),
          AyreCard(
            onTap: () => openLesson(context, featured, lab: true),
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 82,
                  child: LearnArt(
                    subject: featured.subject.id,
                    concept: featured.heroKey,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(featured.title, style: c.label),
                      const SizedBox(height: 6),
                      Text(featured.metadata, style: c.meta),
                    ],
                  ),
                ),
                AyreIcon(AyreGlyph.forward, color: c.forest, size: 18),
              ],
            ),
          ),
        ],
        if (done.isNotEmpty) ...[
          LearnHeading(
            'Concepts you’ve learned',
            action: 'All ${done.length}',
            onTap: () => showLearnPage(context, const CollectedConcepts()),
          ),
          for (final lesson in done.reversed.take(3))
            LessonRow(lesson: lesson, note: lesson.summary),
        ],
        if (days > 0)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              '$days ${days == 1 ? "day" : "days"} learned  ·  ${library.progress.weeklyMinutes} min this week',
              style: c.meta,
            ),
          ),
        if (library.delayed)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              'Showing offline lessons. Pull down to refresh.',
              style: c.meta,
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Tools extends StatelessWidget {
  const _Tools();

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final tools = <(String, AyreGlyph, Widget)>[
      ('Glossary', AyreGlyph.learn, const GlossaryScreen()),
      if (library.find('trade_journal') case final journal?)
        ('Journal', AyreGlyph.edit, ReflectionTool(lesson: journal)),
      if (library.find('pretrade_checklist') case final checklist?)
        ('Checklist', AyreGlyph.check, ReflectionTool(lesson: checklist)),
      ('Practice', AyreGlyph.refresh, const PracticeScreen()),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final count =
            box.maxWidth < 290 ||
                MediaQuery.textScalerOf(context).scale(13) > 16
            ? 2
            : 4;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (name, glyph, page) in tools)
              SizedBox(
                width: (box.maxWidth - (count - 1) * 8) / count,
                child: AyreCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 12,
                  ),
                  radius: 16,
                  onTap: () => showLearnPage(context, page),
                  child: Column(
                    spacing: 8,
                    children: [
                      AyreIcon(glyph, color: c.forest, size: 24),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: c.meta.copyWith(color: c.ink),
                      ),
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

class CollectedConcepts extends StatelessWidget {
  const CollectedConcepts({super.key});
  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    return LearnPage(
      title: 'Concepts you’ve learned',
      child: LearnList(
        children: [
          for (final lesson in library.articles.where(library.explored))
            LessonRow(lesson: lesson, note: lesson.summary),
        ],
      ),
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
          ? end
          : nearest.clamp(0.0, end).toDouble();
      if ((target - offset).abs() < 1) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(target);
      } else {
        _scroll.animateTo(
          target,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final width = (250.0 * scale)
            .clamp(constraints.maxWidth * 0.38, constraints.maxWidth * 0.86)
            .toDouble();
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
                    if (subject != widget.subjects.first)
                      const SizedBox(width: gap),
                    SizedBox(
                      width: width,
                      child: _PathCard(subject: subject),
                    ),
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

    return AyreCard(
      color: c.tint(subject.id),
      padding: EdgeInsets.zero,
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
                    size: 32,
                    thickness: 3,
                    showPercent: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (subject == library.collections.first)
              Text('Start here', style: c.meta),
            Text(subject.title, style: c.title(22)),
            const Spacer(),
            const SizedBox(height: 6),
            Text(subject.level, style: c.meta),
            Text(
              '$done of ${lessons.length} lessons  ·  $minutes min',
              style: c.meta,
            ),
          ],
        ),
      ),
    );
  }
}
