part of 'ayre_weekly_report.dart';

// ─── Skeleton ──────────────────────────────────────────────────────────────

class WeeklyReportSummarySkeleton extends StatelessWidget {
  const WeeklyReportSummarySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AyreCard(
      strongShadow: true,
      notch: true,
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++)
            const Expanded(
              child: Column(
                children: [
                  SkeletonBlock(width: 26, height: 21),
                  SizedBox(height: 3),
                  SkeletonBlock(width: 55, height: 12),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class WeeklyReportSkeleton extends StatelessWidget {
  const WeeklyReportSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _reportGuide,
      SkeletonGroup(child: _stockPlaceholders()),
    ],
  );

  Widget _stockPlaceholders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) const SizedBox(height: AppSpace.cardGap),
          _ReportStockFrame(
            published: true,
            header: const Row(
              children: [
                SkeletonBlock(
                  width: AppSpace.s34,
                  height: AppSpace.s34,
                  radius: AppRadius.iconTile,
                ),
                SizedBox(width: AppSpace.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBlock(width: 85, height: 16),
                      SizedBox(height: AppSpace.xxs),
                      SkeletonBlock(width: 96, height: 12),
                    ],
                  ),
                ),
                SizedBox(width: AppSpace.s8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SkeletonBlock(width: 63, height: 18),
                    SizedBox(height: AppSpace.xxs),
                    SkeletonBlock(width: 88, height: 14),
                  ],
                ),
              ],
            ),
            details: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final alignment in [
                  CrossAxisAlignment.start,
                  CrossAxisAlignment.center,
                  CrossAxisAlignment.end,
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: alignment,
                      children: [
                        const SkeletonBlock(width: 54, height: 12),
                        const SizedBox(height: AppSpace.xxs),
                        const SkeletonBlock(width: 68, height: 16),
                        if (alignment != CrossAxisAlignment.center) ...[
                          const SizedBox(height: AppSpace.xxs),
                          const SkeletonBlock(width: 36, height: 12),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
