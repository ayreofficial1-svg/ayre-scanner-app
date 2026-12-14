import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../learning/behavior_labs.dart';
import '../learning/derivatives_labs.dart';
import '../learning/learning_glossary.dart';
import '../learning/lesson_models.dart';
import '../learning/lesson_progress.dart';
import '../learning/lesson_quiz.dart';
import '../learning/levels_labs.dart';
import '../learning/math_labs.dart';
import '../learning/mechanics_labs.dart';
import '../services/auth_service.dart';
import '../services/market_models.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_page_header.dart';
import 'grievance_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.course});

  final Course course;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final String? _owner = AuthService.instance.currentUser?.uid;
  bool _loading = true;
  bool _completed = false;
  bool _saving = false;

  Course get course => widget.course;
  bool get _isOwner => AuthService.instance.currentUser?.uid == _owner;

  @override
  void initState() {
    super.initState();
    unawaited(_loadProgress());
  }

  Future<void> _loadProgress() async {
    final progress = await LessonProgress.load(_owner);
    if (!mounted || !_isOwner) return;
    setState(() {
      _completed = progress.completed.contains(course.learningKey);
      _loading = false;
    });
    try {
      await LessonProgress.noteOpened(_owner, course.learningKey);
    } catch (_) {
      // The lesson can still be read if the resume position cannot be saved.
    }
  }

  Future<void> _complete() async {
    if (_saving || _owner == null || !mounted || !_isOwner) return;
    setState(() => _saving = true);
    try {
      await LessonProgress.markComplete(_owner, course.learningKey);
      if (mounted && _isOwner) setState(() => _completed = true);
    } catch (_) {
      if (mounted && _isOwner) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save progress. Try again.')),
        );
      }
    } finally {
      if (mounted && _isOwner) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final progress = course.progress;
    final completed = _completed || (progress ?? 0) >= 1;
    final sections = <Widget>[
      ..._content(course.body, course.widgetKey),
      for (final block in course.blocks) ..._content(block.body, block.widgetKey),
    ];

    return AyrePageScaffold(
      title: 'Lesson',
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TagPill(label: course.category),
        ),
        const SizedBox(height: AppSpace.s13),
        Semantics(
          header: true,
          child: Text(
            course.title,
            style: course.title.length > 65
                ? AppTypo.sectionTitle(t)
                : AppTypo.pageTitle(t),
          ),
        ),
        if (progress != null && !_completed) ...[
          const SizedBox(height: AppSpace.s13),
          ProgressRule(value: progress),
          const SizedBox(height: AppSpace.xs),
          Text(
            '${course.lessonsDone}/${course.lessonsTotal} lessons complete',
            style: AppTypo.meta(t),
          ),
        ],
        const SizedBox(height: AppSpace.s21),
        const HairlineDivider(),
        const SizedBox(height: AppSpace.s21),
        if (sections.isEmpty)
          Text('This lesson has no written content yet.', style: AppTypo.reading(t)),
        for (final (index, section) in sections.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpace.md),
          section,
        ],
        if (course.id == 'guide/complaints') ...[
          const SizedBox(height: AppSpace.md),
          AyreButton(
            label: 'Open Grievance',
            kind: AyreButtonKind.outline,
            onPressed: () => Navigator.of(context).push(
              terminalRoute(builder: (_) => const GrievanceScreen()),
            ),
          ),
        ],
        for (final reference in course.references) ...[
          const SizedBox(height: AppSpace.s8),
          _ReferenceLink(reference: reference),
        ],
        const SizedBox(height: AppSpace.sectionGap),
        LessonQuiz(course: course),
        const SizedBox(height: AppSpace.s13),
        if (completed)
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: AyreChip(label: 'Complete', tone: ChipTone.success),
          )
        else
          AyreButton(
            label: 'Mark as complete',
            onPressed: _loading || _owner == null ? null : _complete,
            busy: _saving,
          ),
      ],
    );
  }

  Iterable<Widget> _content(String body, String? key) sync* {
    if (body.isNotEmpty) yield LessonText(text: body);
    if (key == null) return;
    final lab =
        buildLevelsLab(key) ??
        buildMathLab(key) ??
        buildMechanicsLab(key) ??
        buildDerivativesLab(key) ??
        buildBehaviorLab(key);
    if (lab == null) return;

    yield Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (key != 'trade_journal' && key != 'pretrade_checklist') ...[
          Text('Illustrative example', style: AppTypo.label(context.tokens)),
          const SizedBox(height: AppSpace.s8),
        ],
        lab,
      ],
    );
  }
}

class _ReferenceLink extends StatelessWidget {
  const _ReferenceLink({required this.reference});

  final LessonReference reference;

  Future<void> _open(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Offer a plain error if an external browser is unavailable.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this source.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uri = reference.uri;
    if (uri == null) return const SizedBox.shrink();
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (reference.detail case final detail?)
          Text(detail, style: AppTypo.reading(t)),
        if (reference.asOf case final date?)
          Text('Source date $date', style: AppTypo.meta(t)),
        TextButton(
          onPressed: () => _open(context, uri),
          child: Text(reference.label),
        ),
      ],
    );
  }
}
