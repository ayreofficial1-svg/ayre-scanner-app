import 'package:flutter/material.dart';

import '../legal/legal_config.dart';
import '../legal/legal_content.dart';
import '../screens/learn_tab.dart' show SampleLearningPathCard;
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_logo.dart';
import '../widgets/ayre_masthead.dart';
import '../widgets/ayre_signals_section.dart' show RecommendationCard;
import '../widgets/ayre_weekly_report.dart' show WeeklyResultCard;
import '../widgets/plan_compare_card.dart';
import 'onboarding_sample_data.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.index,
    required this.total,
    required this.controller,
    required this.reveal,
    required this.notifications,
    required this.onNotificationsChanged,
    required this.onBack,
    required this.onSkip,
  });

  final int index;
  final int total;
  final PageController controller;
  final Animation<double> reveal;
  final bool notifications;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  static const _titles = [
    'Stock research, laid out clearly.',
    'Every idea gets a result.',
    'Learn how the market works.',
    'What you get.',
  ];
  static const _bodies = [
    'A registered Research Analyst publishes stock ideas with the entry '
        'price, exit price and stop loss, and the reasoning behind each one.',
    'Weekly reports show how past recommendations ended, including the ones '
        'that hit their stop loss.',
    'Short lessons with made-up examples, calculators and a glossary. '
        'Free for everyone.',
  ];
  static const _notes = [
    '$kRaName · SEBI registration $kRaRegistrationNumber',
    'Past results are not an indication of future performance.',
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final gutter = AppSpace.gutterOf(context);
    final media = MediaQuery.of(context);
    final title = Semantics(
      header: true,
      liveRegion: true,
      child: Text(
        _titles[index],
        style: AppTypo.pageTitle(
          t,
          color: index == 3 ? t.mast.ink : t.textPrimary,
        ).copyWith(fontSize: media.size.width < 360 ? 30 : 34),
      ),
    );
    return SingleChildScrollView(
      primary: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _stage(context, title),
          SafeArea(
            top: false,
            bottom: false,
            child: ContentWidth(
              maxWidth: 480,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  index == 3 ? AppSpace.s8 : AppSpace.s21,
                  gutter,
                  AppSpace.s21,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The progress bar provides this label to screen readers.
                    ExcludeSemantics(
                      child: Text(
                        '${index + 1} of $total',
                        style: AppTypo.meta(t),
                      ),
                    ),
                    const SizedBox(height: AppSpace.s8),
                    if (index < 3) ...[
                      title,
                      const SizedBox(height: AppSpace.s13),
                      Text(
                        _bodies[index],
                        style: AppTypo.reading(t, color: t.foregroundMuted)
                            .copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                      ),
                      if (index < _notes.length) ...[
                        const SizedBox(height: AppSpace.s13),
                        Text(_notes[index], style: AppTypo.meta(t)),
                      ],
                    ] else
                      _PlansAndAlerts(
                        notifications: notifications,
                        onChanged: onNotificationsChanged,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stage(BuildContext context, Widget title) {
    final media = MediaQuery.of(context);
    final t = context.tokens;
    final ink = t.mast.ink;
    final gutter = AppSpace.gutterOf(context);
    final bar = Row(
      children: [
        if (index == 0)
          LogoMark(placement: LogoPlacement.auth, color: ink)
        else
          MastIconButton(
            semanticLabel: 'Back',
            onTap: onBack,
            child: AyreIcon(AyreGlyph.back, size: 20, color: ink),
          ),
        const SizedBox(width: AppSpace.s8),
        if (index == 3)
          Expanded(child: title)
        else
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  minimumSize: const Size.square(AppSpace.minTarget),
                  foregroundColor: ink,
                  overlayColor: ink,
                ),
                child: Text(total == 3 ? 'Close' : 'Skip'),
              ),
            ),
          ),
      ],
    );
    // At large text the full-sized copy has priority over the illustration.
    final showSample = index < 3 && media.textScaler.scale(15) < 24;
    final stageHeight =
        (media.size.height * .42).clamp(260.0, 400.0).toDouble();
    final overlap = showSample ? AppShape.mastOverlap : 0.0;
    final topInset = media.padding.top + AppSpace.s8;
    return Stack(
      children: [
        // The mast and preview can grow together on short screens. The
        // sample participates in layout so no text or touch target is clipped.
        Positioned.fill(
          bottom: overlap,
          child: showSample
              ? const AyreMasthead(
                  height: 0,
                  padding: EdgeInsets.zero,
                  contentBottomClearance: 0,
                )
              : const AyreMasthead.tab(
                  height: 0,
                  contentBottomClearance: 0,
                  child: SizedBox.shrink(),
                ),
        ),
        SafeArea(
          top: false,
          bottom: false,
          child: ContentWidth(
            maxWidth: 480,
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, topInset, gutter, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpace.minTarget,
                    ),
                    child: bar,
                  ),
                  if (showSample)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: stageHeight + overlap -
                            topInset - AppSpace.minTarget,
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        heightFactor: 1,
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppSpace.s8),
                          child: _parallax(context),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: (120.0 - topInset - AppSpace.minTarget)
                          .clamp(AppShape.tabMastDiagonal, 120.0)
                          .toDouble(),
                    ),
                ],
              ),
            ),
          ),
        ),
        PositionedDirectional(
          top: media.padding.top,
          start: media.padding.left + gutter + AppShape.notchInset,
          width: AppShape.notchWidth,
          height: AppShape.notchHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.notch,
              borderRadius: AppShape.notch,
            ),
          ),
        ),
      ],
    );
  }

  Widget _parallax(BuildContext context) {
    final sample = switch (index) {
      0 => RecommendationCard.sample(
        signal: OnboardingSamples.recommendation,
        reveal: reveal,
      ),
      1 => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpace.s8,
        children: [
          for (final stock in OnboardingSamples.report.stocks)
            WeeklyResultCard.sample(
              stock: stock,
              report: OnboardingSamples.report,
            ),
        ],
      ),
      _ => Semantics(
        container: true,
        label: 'Sample, not a real learning path',
        child: const SampleLearningPathCard(),
      ),
    };
    if (MediaQuery.disableAnimationsOf(context)) return sample;
    return AnimatedBuilder(
      animation: controller,
      child: sample,
      builder: (context, child) {
        if (!controller.hasClients ||
            !controller.position.hasContentDimensions) {
          return child!;
        }
        final page = controller.page ?? index.toDouble();
        final direction =
            Directionality.of(context) == TextDirection.ltr ? 1.0 : -1.0;
        // Cancel 40% of PageView's displacement to move at 0.6× text speed.
        final offset =
            (page - index) * controller.position.viewportDimension * .4;
        return Transform.translate(
          offset: Offset(direction * offset, 0),
          child: child,
        );
      },
    );
  }
}

class _PlansAndAlerts extends StatelessWidget {
  const _PlansAndAlerts({required this.notifications, required this.onChanged});

  final bool notifications;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final store = SubscriptionService.instance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s13,
      children: [
        const PlanCompareCard(),
        ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final trial = store.trialOffer;
            return Text(
              [
                'Plans and prices are shown before you pay.',
                if (trial != null) trial,
              ].join('\n'),
              style: AppTypo.body(t),
            );
          },
        ),
        MergeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Notify me about new recommendations and lesson reminders.',
                  style: AppTypo.rowLabel(t),
                ),
              ),
              const SizedBox(width: AppSpace.s8),
              AyreSwitch(value: notifications, onChanged: onChanged),
            ],
          ),
        ),
        Text(kResearchDisclosure, style: AppTypo.meta(t)),
      ],
    );
  }
}
