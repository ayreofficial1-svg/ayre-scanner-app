part of 'ayre_signals_section.dart';

class _SavedNotice extends StatelessWidget {
  const _SavedNotice({required this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AyreCard(
      radius: AppRadius.control,
      color: t.neutralSoft,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s13,
        vertical: AppSpace.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                onRetry == null
                    ? 'Saved copy · checking for updates…'
                    : 'Saved copy · couldn’t check for updates.',
                style: AppTypo.hint(t, color: t.neutralText),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              minimumSize: const Size.square(AppSpace.minTarget),
              foregroundColor: t.neutralText,
            ),
            child: AyreActionContent(
              busy: onRetry == null,
              child: const Text('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every published signal, one identical card each. Single column below
/// [AppBreakpoints.twoColumn]; a multi-column grid at or above it — the same
/// column-count pattern `learn_tab.dart` applies to its course list.
class _SignalList extends StatelessWidget {
  const _SignalList({
    super.key,
    required this.columns,
    required this.signals,
    required this.status,
    required this.animate,
  });

  final int columns;
  final List<Signal> signals;
  final RecommendationStatus status;
  final bool animate;

  Widget _card(int index) =>
      card(signals[index], index, status: status, animate: animate);

  static Widget card(Signal signal, int index, {
    required RecommendationStatus status,
    required bool animate,
  }) {
    return Entrance(
      key: ValueKey((signal.seenKey, signal.addedOn)),
      index: index,
      animate: animate && index < 3,
      child: RecommendationCard(signal: signal, status: status),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < signals.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.cardGap),
            _card(i),
          ],
        ],
      );
    }

    // Cards carry variable content (rationale, levels), so rows size to their
    // tallest card instead of using a fixed aspect ratio.
    final rows = <Widget>[];
    for (var start = 0; start < signals.length; start += columns) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpace.cardGap));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < columns; i++) ...[
              if (i > 0) const SizedBox(width: AppSpace.cardGap),
              Expanded(
                child: start + i < signals.length
                    ? _card(start + i)
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
