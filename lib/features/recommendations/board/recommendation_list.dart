part of 'ayre_signals_section.dart';

/// Every published signal, one identical card each. Single column below
/// [AppBreakpoints.twoColumn]; a multi-column grid at or above it — the same
/// column-count pattern `learn_tab.dart` applies to its course list.
class _SignalList extends StatelessWidget {
  const _SignalList({
    super.key,
    required this.columns,
    required this.signals,
    required this.anchor,
    required this.status,
    required this.savedNotice,
    required this.animate,
  });

  final GlobalKey Function(int) anchor;
  final int columns;
  final List<Signal> signals;
  final RecommendationStatus status;
  final Widget? Function(int) savedNotice;
  final bool animate;

  Widget _card(int index) => KeyedSubtree(
    key: anchor(index),
    child: card(
      signals[index],
      index,
      status: status,
      savedNotice: savedNotice(index),
      animate: animate,
    ),
  );

  static Widget card(Signal signal, int index, {
    required RecommendationStatus status,
    required Widget? savedNotice,
    required bool animate,
  }) {
    return Entrance(
      key: ValueKey((signal.seenKey, signal.addedOn)),
      index: index,
      animate: animate && index < 3,
      fade: index != 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (savedNotice != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s8),
              child: savedNotice,
            ),
          RecommendationCard(signal: signal, status: status),
        ],
      ),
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
