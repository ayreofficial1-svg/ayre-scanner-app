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
      padding: EdgeInsets.symmetric(
        horizontal: AppSpace.gutterOf(context),
        vertical: AppSpace.cardPadding,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonBlock(
                width: AppSpace.minTarget,
                height: AppSpace.minTarget,
                radius: AppRadius.iconTile,
              ),
              SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBlock(width: 112, height: 18),
                    SizedBox(height: AppSpace.xs),
                    SkeletonBlock(width: 164),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpace.md),
          SkeletonBlock(width: 130),
          SizedBox(height: AppSpace.lg),
          SkeletonBlock(width: 112, height: 16),
          SizedBox(height: AppSpace.xs),
          SkeletonBlock(),
          SizedBox(height: AppSpace.xs),
          SkeletonBlock(width: 184),
          SizedBox(height: AppSpace.lg),
          SkeletonBlock(
            height: RecommendationStyle.levelsHeight,
            radius: AppSpace.md,
          ),
          SizedBox(height: AppSpace.s13),
          SkeletonBlock(height: 64, radius: AppRadius.inset),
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
