import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_text.dart';
import 'learn_design.dart';
import 'learning_catalog.dart';

/// Show the sequence in reading order, with room for amounts to wrap.
class IdeaSteps extends StatelessWidget {
  const IdeaSteps({super.key, required this.topic});

  final String topic;

  @override
  Widget build(BuildContext context) {
    final steps = guides.where((guide) => guide.key == topic).firstOrNull?.steps;
    if (steps == null || steps.isEmpty) return const SizedBox.shrink();

    final c = LearnColors.of(context);
    final diameter = math.max(28.0, MediaQuery.textScalerOf(context).scale(13) * 2);
    return LearnCanvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('How it works', style: c.meta.copyWith(color: c.forest)),
          ),
          const SizedBox(height: 14),
          for (final (index, step) in steps.indexed)
            _IdeaStep(
              text: step,
              position: index + 1,
              count: steps.length,
              diameter: diameter,
            ),
        ],
      ),
    );
  }
}

class _IdeaStep extends StatelessWidget {
  const _IdeaStep({
    required this.text,
    required this.position,
    required this.count,
    required this.diameter,
  });

  final String text;
  final int position;
  final int count;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final last = position == count;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Part $position of $count. $text',
      child: Stack(
        children: [
          if (!last)
            PositionedDirectional(
              start: diameter / 2 - 1,
              top: diameter,
              bottom: 0,
              width: 2,
              child: ColoredBox(color: c.line),
            ),
          Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: diameter,
                  height: diameter,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: last ? c.accent : c.sage,
                    shape: BoxShape.circle,
                  ),
                  child: AyreText(
                    '$position',
                    style: c.meta.copyWith(color: last ? c.onAccent : c.forest),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AyreText(
                    text,
                    style: last
                        ? c.reading.copyWith(fontWeight: FontWeight.w700)
                        : c.reading,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
