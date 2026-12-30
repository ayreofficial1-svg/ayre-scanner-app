import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/illustrations/learn_art.dart';
import 'package:ayre_scanner/features/learning/lessons/lesson_screen.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart'
    show AyreFilterChip;
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'glossary_terms.dart';

export 'glossary_terms.dart';

part 'glossary_matching.dart';
part 'glossary_screen.dart';

void showDefinition(
  BuildContext context,
  GlossaryTerm term, {
  Lesson? fromExplanation,
}) {
  final library = LearningScope.catalogueOf(context);
  unawaited(library.viewTerm(term.name));
  final current =
      fromExplanation ??
      context.findAncestorWidgetOfExactType<LessonScreen>()?.lesson;
  final lesson = library.find(term.lessonKey);
  final reading = lesson != null && lesson.id == current?.id;
  showAyreSheet<void>(
    context: context,
    builder: (sheet) {
      final c = LearnColors.of(sheet);
      return AyreSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    lesson?.subject.title ?? 'Glossary',
                    style: c.meta.copyWith(color: c.forest),
                  ),
                ),
                _TermBookmark(library: library, term: term),
                IconButton(
                  tooltip: 'Close definition',
                  icon: AyreIcon(AyreGlyph.close, color: c.muted),
                  onPressed: () => Navigator.pop(sheet),
                ),
              ],
            ),
            Semantics(
              header: true,
              child: LayoutBuilder(
                builder: (context, bounds) {
                  final fits =
                      widestWordWidth(context, term.label, c.pageTitle) <=
                      bounds.maxWidth;
                  return Text(
                    term.label,
                    style: fits ? c.pageTitle : c.sectionTitle,
                  );
                },
              ),
            ),
            AyreText(term.definition, style: c.reading),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.tint('analysis'),
                borderRadius: AppShape.field,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    Text('Example', style: c.label.copyWith(color: c.gold)),
                    AyreText(term.example, style: c.reading),
                  ],
                ),
              ),
            ),
            if (lesson != null)
              LearnRow(
                title: reading
                    ? fromExplanation == null
                          ? 'Back to lesson'
                          : 'Back to explanation'
                    : 'Open lesson',
                subtitle: lesson.title,
                leading: MediaQuery.textScalerOf(sheet).scale(16) <= 22
                    ? SizedBox(
                        width: 66,
                        height: 58,
                        child: LearnArt(
                          subject: lesson.subject.id,
                          concept: lesson.heroKey,
                          compact: true,
                        ),
                      )
                    : null,
                trailing: AyreIcon(
                  reading ? AyreGlyph.back : AyreGlyph.forward,
                  color: c.forest,
                ),
                onTap: () {
                  if (reading) {
                    Navigator.pop(sheet);
                    return;
                  }
                  // Back from a linked lesson restores this exact definition.
                  showLearnPage(
                    sheet,
                    LessonScreen(lesson: lesson, resume: true),
                  );
                },
              ),
          ],
        ),
      );
    },
  );
}

class _TermBookmark extends StatefulWidget {
  const _TermBookmark({required this.library, required this.term});

  final LearningRepository library;
  final GlossaryTerm term;

  @override
  State<_TermBookmark> createState() => _TermBookmarkState();
}

class _TermBookmarkState extends State<_TermBookmark> {
  bool _busy = false;

  Future<void> _toggle() async {
    if (_busy) return;
    final reader = widget.library.reader;
    setState(() => _busy = true);
    try {
      await widget.library.toggleTerm(widget.term.name);
      if (mounted && reader == widget.library.reader) {
        AppHaptics.selection(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("We couldn’t save that change. Please try again."),
          ),
          snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.library,
    builder: (context, _) {
      final saved = widget.library.progress.savedTerms.contains(
        widget.term.name,
      );
      return IconButton(
        tooltip: saved
            ? 'Remove ${widget.term.label} from saved terms'
            : 'Save ${widget.term.label}',
        constraints: const BoxConstraints(
          minWidth: AppSpace.minTarget,
          minHeight: AppSpace.minTarget,
        ),
        onPressed: _busy ? null : _toggle,
        color: LearnColors.of(context).forest,
        icon: LearnBookmarkIcon(
          saved: saved,
          color: LearnColors.of(context).forest,
        ),
      );
    },
  );
}

class LessonText extends StatefulWidget {
  const LessonText({
    super.key,
    required this.text,
    this.style,
    this.seen = const {},
  });

  final String text;
  final TextStyle? style;

  /// Canonical names already linked in earlier blocks of this step.
  final Set<String> seen;

  @override
  State<LessonText> createState() => _LessonTextState();
}

class _LessonTextState extends State<LessonText> {
  final _recognizers = <GlossaryTerm, TapGestureRecognizer>{};

  TapGestureRecognizer _recognizer(GlossaryTerm term) =>
      _recognizers.putIfAbsent(
        term,
        () =>
            TapGestureRecognizer()..onTap = () => showDefinition(context, term),
      );

  @override
  void dispose() {
    for (final recognizer in _recognizers.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final spans = <InlineSpan>[];
    final style = widget.style ?? colors.reading;
    final sizes = InlineSizes(
      MediaQuery.textScalerOf(context),
      style.fontSize ?? colors.reading.fontSize!,
    );
    final text = widget.text;
    final seen = {...widget.seen};
    var start = 0;
    for (final match in _mentions(text)) {
      final term = match.term;
      final word = match.word;
      if (start < match.start) {
        spans.add(sizes.span(text.substring(start, match.start)));
      }
      start = match.end;
      if (term == null || !seen.add(term.name)) {
        spans.add(sizes.span(word));
        continue;
      }
      spans.add(
        TextSpan(
          text: word,
          recognizer: _recognizer(term),
          style: TextStyle(
            color: colors.link,
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.dotted,
            decorationColor: colors.link,
            decorationThickness: 1.1,
          ),
        ),
      );
    }
    if (start < text.length) spans.add(sizes.span(text.substring(start)));
    return Text.rich(
      TextSpan(children: spans),
      style: style.copyWith(fontSize: sizes.prose),
      textScaler: TextScaler.noScaling,
    );
  }
}
