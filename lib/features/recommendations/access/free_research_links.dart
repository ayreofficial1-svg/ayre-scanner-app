import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// These destinations stay available even when the store is offline.
class FreeResearchLinks extends StatelessWidget {
  const FreeResearchLinks({super.key, this.onOpenReports});

  final VoidCallback? onOpenReports;

  @override
  Widget build(BuildContext context) {
    final lesson = LearningScope.maybeOf(context)?.find('levels');
    final t = context.tokens;
    Widget link(AyreGlyph glyph, String label, VoidCallback open) =>
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: t.link,
            minimumSize: const Size.square(AppSpace.minTarget),
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
            textStyle: AppTypo.bodyStrong(t),
          ),
          icon: AyreIcon(glyph, size: 18, color: t.link),
          label: Text(
            label,
            style: TextStyle(
              decoration: TextDecoration.underline,
              decorationColor: t.link,
            ),
          ),
          onPressed: open,
        );

    final links = [
      if (onOpenReports != null)
        link(AyreGlyph.report, 'Weekly reports', onOpenReports!),
      if (lesson != null)
        link(
          AyreGlyph.learn,
          'Practice in Learn',
          () => openLearnLesson(context, lesson, lab: lesson.hasLab),
        ),
    ];
    if (links.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.sectionGap),
        Semantics(
          header: true,
          child: Text('Explore for free', style: AppTypo.sectionHeading(t)),
        ),
        Wrap(
          spacing: AppSpace.lg,
          children: links,
        ),
      ],
    );
  }
}
