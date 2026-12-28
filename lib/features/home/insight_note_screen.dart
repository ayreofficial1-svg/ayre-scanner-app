import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

class InsightNoteScreen extends StatelessWidget {
  const InsightNoteScreen({super.key, required this.note});

  final InsightNote note;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final category = note.category?.trim() ?? '';
    final body = note.body.trim();

    return AyrePageScaffold(
      title: 'Market insight',
      children: [
        if (category.isNotEmpty) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TagPill(label: category),
          ),
          const SizedBox(height: AppSpace.s13),
        ],
        Semantics(
          header: true,
          child: AyreText(
            note.title,
            style: note.title.length > 65
                ? AppTypo.sectionTitle(t)
                : AppTypo.pageTitle(t),
          ),
        ),
        const SizedBox(height: AppSpace.s21),
        const HairlineDivider(),
        const SizedBox(height: AppSpace.s21),
        AyreText(
          body.isEmpty ? 'This note has no written body yet.' : body,
          style: AppTypo.reading(t),
        ),
      ],
    );
  }
}
