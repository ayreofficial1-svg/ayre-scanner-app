import 'package:flutter/material.dart';

import '../learning/contextual_learning.dart';
import '../learning/learning_repository.dart';
import '../theme/app_theme.dart';
import 'ayre_components.dart';
import 'ayre_icons.dart';

/// These destinations stay available even when the store is offline.
class FreeResearchLinks extends StatelessWidget {
  const FreeResearchLinks({super.key, this.onOpenReports});

  final VoidCallback? onOpenReports;

  @override
  Widget build(BuildContext context) {
    final lesson = LearningScope.maybeOf(context)?.find('levels');
    final links = [
      if (onOpenReports != null)
        SettingRow(
          glyph: AyreGlyph.report,
          title: 'Weekly reports',
          subtitle: 'See how past picks performed.',
          onTap: onOpenReports,
        ),
      if (lesson != null)
        SettingRow(
          glyph: AyreGlyph.learn,
          title: 'Practice in Learn',
          subtitle: 'Compare risk and potential gain.',
          onTap: () => openLearnLesson(context, lesson, lab: lesson.hasLab),
        ),
    ];
    if (links.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.sectionGap),
        const SectionLabel(label: 'Explore for free'),
        RowGroup(
          indent:
              AppSpace.gutterOf(context) + AppShape.iconTileSize + AppSpace.s13,
          children: links,
        ),
      ],
    );
  }
}
