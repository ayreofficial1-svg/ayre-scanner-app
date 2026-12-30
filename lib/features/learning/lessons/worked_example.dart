import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/catalog/learning_catalog.dart';
import 'package:ayre_scanner/features/learning/glossary/learning_glossary.dart';
import 'package:ayre_scanner/features/learning/labs/lab_widgets.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// A case is one reading unit, including its assumptions and interpretation.
/// Prediction activities reveal it inside their existing surface.
class WorkedExample extends StatelessWidget {
  const WorkedExample({
    super.key,
    required this.study,
    required this.topic,
    this.seen = const {},
    this.embedded = false,
  });

  final Study study;
  final String topic;
  final Set<String> seen;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final intro = study.intro;
    final rows = study.rows;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (embedded) Divider(height: 20, color: c.line),
        Semantics(
          header: true,
          child: AyreText(study.title, style: c.sectionTitle),
        ),
        if (intro != null) ...[
          const SizedBox(height: 6),
          LessonText(text: annotateLesson(topic, intro), seen: seen),
        ],
        const SizedBox(height: 16),
        switch (study.layout) {
          StudyLayout.compare => _Comparison(rows),
          StudyLayout.ledger => _Ledger(rows),
          StudyLayout.scale => LearnBars(
            items: [
              for (final (index, row) in rows.indexed)
                (
                  label: row.$1,
                  value: study.values[index].toDouble(),
                  display: row.$2,
                  color: index.isEven ? c.forest : c.gold,
                ),
            ],
          ),
          StudyLayout.evidence => _Evidence(rows),
          StudyLayout.sequence || StudyLayout.timeline => _Sequence(
            rows,
            numbered: study.layout == StudyLayout.sequence,
          ),
        },
        const SizedBox(height: 16),
        LessonText(
          text: annotateLesson(topic, study.insight),
          style: c.reading.copyWith(
            color: c.forest,
            fontWeight: FontWeight.w600,
          ),
          seen: {
            ...seen,
            if (intro != null) ...glossaryMatches(annotateLesson(topic, intro)),
          },
        ),
      ],
    );
    return embedded ? content : LearnCanvas(child: content);
  }
}

typedef _Lines = List<(String, String)>;

class _Ledger extends StatelessWidget {
  const _Ledger(this.rows);

  final _Lines rows;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final amount = c.label.copyWith(
      fontSize: 16,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context);
        // Give short amounts only the space they need, so a longer label
        // can use the rest. Switch the whole ledger to stacked rows when
        // a calculation would squeeze a label into a sliver.
        final width = rows.fold<double>(0, (max, row) {
          final size = singleLineTextWidth(context, row.$2, amount);
          return size > max ? size : max;
        });
        final stack = box.maxWidth - width - 12 < scale.scale(15) * 6.5;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, row) in rows.indexed) ...[
              if (i == rows.length - 1)
                Divider(color: c.fieldBorder, height: 22)
              else if (i != 0)
                const SizedBox(height: 10),
              MergeSemantics(
                child: Builder(
                  builder: (_) {
                    final total = i == rows.length - 1;
                    final negative =
                        row.$2.trimLeft().startsWith('−') ||
                        row.$2.trimLeft().startsWith('-');
                    final tone = negative
                        ? c.loss
                        : row.$1 == 'Gross gain'
                        ? c.gain
                        : total
                        ? c.forest
                        : null;
                    final label = AyreText(
                      row.$1,
                      style: total ? c.label : c.reading.copyWith(fontSize: 15),
                    );
                    final value = AyreText(
                      row.$2,
                      style: tone == null
                          ? amount
                          : amount.copyWith(color: tone),
                      textAlign: stack ? TextAlign.start : TextAlign.end,
                    );
                    if (stack) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [label, value],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: label),
                        const SizedBox(width: 12),
                        SizedBox(width: width, child: value),
                      ],
                    );
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Matched pairs have equal space and a shared baseline for the first
/// value. Stack them when a reader chooses larger type.
class _Comparison extends StatelessWidget {
  const _Comparison(this.rows);

  final _Lines rows;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final scale = MediaQuery.textScalerOf(context);
    final title = c.label.copyWith(color: c.forest, fontSize: 14);
    final value = c.reading.copyWith(
      fontWeight: FontWeight.w700,
      height: 1.4,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - 36) / 2;
        final stack =
            width < scale.scale(16) * 7.4 ||
            rows.any((row) => widestWordWidth(context, row.$2, value) > width);
        if (stack) return _Evidence(rows);
        final height = rows.fold<double>(0, (h, row) {
          final size = measureText(context, row.$1, title, maxWidth: width);
          return size.height > h ? size.height : h;
        });
        return DecoratedBox(
          decoration: BoxDecoration(
            color: c.sunken,
            borderRadius: AppShape.field,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                for (final row in rows)
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(minHeight: height),
                            child: AyreText(row.$1, style: title),
                          ),
                          const SizedBox(height: 6),
                          AyreText(row.$2, style: value),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Evidence extends StatelessWidget {
  const _Evidence(this.rows);

  final _Lines rows;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) Divider(height: 22, color: c.line),
          AyreText(row.$1, style: c.label.copyWith(color: c.forest)),
          const SizedBox(height: 3),
          AyreText(row.$2, style: c.reading),
        ],
      ],
    );
  }
}

class _Sequence extends StatelessWidget {
  const _Sequence(this.rows, {required this.numbered});

  final _Lines rows;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final diameter = numbered
        ? MediaQuery.textScalerOf(context).scale(14) * 2
        : 12.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed)
          Stack(
            children: [
              if (!numbered && i < rows.length - 1)
                PositionedDirectional(
                  start: diameter / 2 - 1,
                  width: 2,
                  top: 10,
                  bottom: 0,
                  child: ColoredBox(color: c.fieldBorder),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: EdgeInsets.only(top: numbered ? 0 : 5),
                    width: diameter,
                    height: diameter,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: numbered ? c.sage : c.progress,
                      shape: BoxShape.circle,
                    ),
                    child: numbered
                        ? Text(
                            '${i + 1}',
                            style: c.label.copyWith(color: c.forest),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AyreText(
                          row.$1,
                          style: c.label.copyWith(color: c.forest),
                        ),
                        const SizedBox(height: 3),
                        AyreText(row.$2, style: c.reading),
                        if (i < rows.length - 1) const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
