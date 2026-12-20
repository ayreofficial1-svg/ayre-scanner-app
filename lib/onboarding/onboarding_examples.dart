import 'package:flutter/material.dart';

import '../screens/learn_tab.dart' show SampleLearningPathCard;
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_sheet.dart';
import '../widgets/ayre_signals_section.dart' show RecommendationCard;
import '../widgets/ayre_weekly_report.dart' show WeeklyResultCard;
import 'onboarding_sample_data.dart';

/// Local examples only. Opening a sheet never touches the watch history,
/// learning repository, recommendations feed or notification preferences.
Future<void> showOnboardingExample(BuildContext context, int index) async {
  await showAyreSheet<void>(
    context: context,
    builder: (sheet) {
      final t = sheet.tokens;
      const titles = ['Inside a stock idea', 'Two different outcomes', 'A share of a bakery'];
      return AyreSheet(
        child: ContentWidth(
          maxWidth: 480,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(titles[index], style: AppTypo.sectionTitle(t)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close example',
                    onPressed: () => Navigator.of(sheet).pop(),
                    constraints: const BoxConstraints(
                      minWidth: AppSpace.minTarget,
                      minHeight: AppSpace.minTarget,
                    ),
                    icon: AyreIcon(AyreGlyph.close, color: t.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              if (index == 0) ...[
                Text(
                  'Imagine a company called Fablegrove. Its customers keep '
                  'coming back. That’s what caught the analyst’s eye.',
                  style: AppTypo.reading(t),
                ),
                const SizedBox(height: AppSpace.md),
                const _SampleIdea(),
                const SizedBox(height: AppSpace.md),
                Text(
                  'Entry is the starting price. The target is where the '
                  'analyst hopes the price will go. A stop loss is a plan '
                  'to exit if it falls. The actual sale price can differ.',
                  style: AppTypo.reading(t),
                ),
              ] else if (index == 1) ...[
                Text(
                  'Both made-up stocks started at ₹100. Fablegrove reached '
                  'its target. Paperhollow fell to its stop loss.',
                  style: AppTypo.reading(t),
                ),
                for (final stock in OnboardingSamples.report.stocks) ...[
                  const SizedBox(height: AppSpace.sm),
                  WeeklyResultCard.sample(
                    stock: stock,
                    report: OnboardingSamples.report,
                  ),
                ],
                const SizedBox(height: AppSpace.sm),
                Text(
                  'These examples are fictional. Past results are not an '
                  'indication of future performance.',
                  style: AppTypo.meta(t),
                ),
              ] else ...[
                Semantics(
                  container: true,
                  label: 'Sample learning path',
                  child: const SampleLearningPathCard(),
                ),
                const SizedBox(height: AppSpace.s21),
                const _BakeryQuestion(),
              ],
              const SizedBox(height: AppSpace.s21),
              AyreButton(
                label: 'Back to the introduction',
                kind: AyreButtonKind.outline,
                onPressed: () => Navigator.of(sheet).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SampleIdea extends StatefulWidget {
  const _SampleIdea();

  @override
  State<_SampleIdea> createState() => _SampleIdeaState();
}

class _SampleIdeaState extends State<_SampleIdea> with SingleTickerProviderStateMixin {
  late final _reveal = AnimationController(
    vsync: this,
    duration: AppMotion.entranceStagger * 3 + AppMotion.rangeDraw,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
    } else if (_reveal.isDismissed) {
      _reveal.forward();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RecommendationCard.sample(
    signal: OnboardingSamples.recommendation,
    reveal: _reveal,
  );
}

class _BakeryQuestion extends StatefulWidget {
  const _BakeryQuestion();

  @override
  State<_BakeryQuestion> createState() => _BakeryQuestionState();
}

class _BakeryQuestionState extends State<_BakeryQuestion> {
  int? _choice;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.controlChange;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'A bakery is split into 100 equal shares. You own 10. '
          'How much of the bakery is yours?',
          style: AppTypo.reading(t),
        ),
        const SizedBox(height: AppSpace.sm),
        Wrap(
          spacing: AppSpace.xs,
          runSpacing: AppSpace.xs,
          children: [
            for (final percent in const [1, 10, 50])
              Semantics(
                selected: _choice == percent,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(78, AppSpace.minTarget),
                    foregroundColor: _choice == percent ? t.onAccent : t.accentInk,
                    backgroundColor: _choice == percent ? t.accent : t.surface,
                    side: BorderSide(color: _choice == percent ? t.accent : t.fieldBorder),
                    shape: const RoundedRectangleBorder(borderRadius: AppShape.field),
                  ),
                  onPressed: () => setState(() => _choice = percent),
                  child: Text('$percent%'),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Semantics(
          liveRegion: true,
          child: AnimatedSize(
            duration: duration,
            alignment: AlignmentDirectional.topStart,
            curve: AppMotion.ease,
            child: Text(
              switch (_choice) {
                null => 'Pick an answer to see how it works.',
                10 => 'That’s it! Ten out of 100 is 10%. Each share gives you '
                    'a small piece of the business.',
                _ => 'Each share is 1% of the bakery. You own ten of them. '
                    'Want to try again?',
              },
              style: AppTypo.bodyStrong(
                t,
                color: _choice == null ? t.foregroundMuted : t.accentInk,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
