import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'legal_content.dart' show kResearchNotice;

/// One compact disclosure per research screen.
class ResearchDisclosure extends StatelessWidget {
  const ResearchDisclosure({super.key});

  @override
  Widget build(BuildContext context) =>
      Text(kResearchNotice, style: AppTypo.meta(context.tokens));
}
