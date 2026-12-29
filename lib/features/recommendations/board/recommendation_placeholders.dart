part of 'ayre_signals_section.dart';

class _EmptyRecommendations extends StatelessWidget {
  const _EmptyRecommendations();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Column(
          children: [
            Text(
              'No active recommendations right now',
              style: AppTypo.sectionHeading(t),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 3),
            Text(
              'New ones appear here as soon as they are published.',
              style: AppTypo.hint(t),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Reserve the first unlocked pick's header, dates, rationale, price rows
/// and collapsed risk summary.
class RecommendationsSkeleton extends StatelessWidget {
  const RecommendationsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final card = AyreCard(
      padding: RecommendationStyle.pickPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              SkeletonBlock(
                width: RecommendationStyle.logoSize,
                height: RecommendationStyle.logoSize,
                radius: AppRadius.iconTile,
              ),
              SizedBox(width: RecommendationStyle.logoGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBlock(width: 112, height: 17),
                    SizedBox(height: AppSpace.xxs),
                    SkeletonBlock(width: 140),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          const SkeletonBlock(width: 112, height: 15),
          const SizedBox(height: AppSpace.xs),
          const SkeletonBlock(),
          const SizedBox(height: AppSpace.xs),
          const SkeletonBlock(width: 184),
          const SizedBox(height: AppSpace.md),
          SkeletonBlock(
            height: RecommendationStyle.levelHeight(context) * 3,
            radius: AppSpace.md,
          ),
          const SizedBox(height: AppSpace.s13),
          const SkeletonBlock(height: 64, radius: AppRadius.inset),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CardLessonLink.recommendation(),
        const SizedBox(height: AppSpace.s8),
        SkeletonGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              card,
              const SizedBox(height: AppSpace.cardGap),
              card,
            ],
          ),
        ),
      ],
    );
  }
}
