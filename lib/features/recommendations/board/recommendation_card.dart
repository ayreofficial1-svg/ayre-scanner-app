part of 'ayre_signals_section.dart';

enum RecommendationField { identity, stop, entry, target, rationale, riskReward }

typedef RecommendationMarker = Widget Function(RecommendationField, Widget);

/// The same identity and price fields power live cards, Learn's interactive
/// walkthrough and the plan preview. Only real recommendations
/// receive publication metadata and current-status badges.
class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    super.key,
    this.marker,
    required this.signal,
    required this.status,
  }) : sample = false,
       showReason = true,
       reveal = null;

  const RecommendationCard.sample({
    super.key,
    required this.signal,
    this.reveal,
    this.showReason = false,
    bool publishedLayout = false,
  }) : sample = true,
       status = RecommendationStatus.preview,
       marker = publishedLayout ? null : _sampleMarker;

  static Widget _sampleMarker(RecommendationField field, Widget child) => child;

  final RecommendationMarker? marker;
  final Signal signal;
  final RecommendationStatus status;
  final bool sample;
  final bool showReason;
  final Animation<double>? reveal;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = RecommendationStyle(t);
    final name = signal.name?.trim();
    final symbolStyle = marker == null
        ? AppTypo.cardTitle(t).copyWith(fontSize: 18)
        : AppTypo.cardTitle(t);
    final secondaryStyle = AppTypo.body(t, color: t.foregroundMuted);
    final nameScaler = AppTextScaler.figuresOf(context);
    final range = _RecommendationRange.fromSignal(signal);
    final logoSize = marker == null ? AppSpace.minTarget : AppSpace.s34;
    final logoGap = marker == null ? AppSpace.sm : AppSpace.s8;
    final RecommendationPrices? calculation = range == null
        ? null
        : (entry: signal.entry!, target: signal.exitPrice!, stop: signal.stop!);
    final published = DateTime.tryParse(signal.addedOn ?? '')?.toLocal();
    final revised = _revisionDate(signal);
    // Older records can have a revision date without a time. In particular,
    // don't infer midnight just because DateTime.tryParse supplies it.
    final changed = revised != null;
    final revisionHasTime = RegExp(r'[Tt ]\d{2}:?\d{2}')
        .hasMatch(signal.revisedAt ?? '');
    final today = DateUtils.isSameDay(published, DateTime.now());
    final animation = MediaQuery.disableAnimationsOf(context) ? null : reveal;
    // Only the marked walkthrough replaces the standard risk panel with a bar.
    final walkthroughSample = sample && marker != null;
    ({Widget child, double width}) chip(AyreChip view) =>
        (child: view, width: view.singleLineWidth(context));
    final ({Widget child, double width})? badge;
    if (marker != null) {
      badge = chip(const AyreChip(label: 'Sample', tone: ChipTone.neutral));
    } else if (!sample && status != RecommendationStatus.current) {
      badge = chip(const AyreChip(label: 'Saved', tone: ChipTone.neutral));
    } else if (sample || changed) {
      final label = sample ? 'Sample' : 'Revised';
      const padding = EdgeInsets.symmetric(horizontal: 11, vertical: 6);
      final style = AppTypo.bodyStrong(t).copyWith(fontSize: 13);
      badge = (
        width: singleLineTextWidth(context, label, style) + padding.horizontal,
        child: Container(
          padding: padding,
          decoration: ShapeDecoration(
            color: t.accentSoft,
            shape: const StadiumBorder(),
          ),
          child: AyreText(label, style: style),
        ),
      );
    } else if (today) {
      badge = chip(const AyreChip(label: 'New', tone: ChipTone.badge));
    } else {
      badge = null;
    }

    final identity = Row(
      children: [
        AyreInstrumentTile(
          symbol: signal.symbol,
          name: signal.name,
          size: logoSize,
        ),
        SizedBox(width: logoGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(signal.symbol, style: symbolStyle, textScaler: nameScaler),
              if (name != null &&
                  name.isNotEmpty &&
                  name.toUpperCase() != signal.symbol.toUpperCase())
                Text(
                  name,
                  style: marker == null ? secondaryStyle : AppTypo.body(t),
                  textScaler: nameScaler,
                ),
            ],
          ),
        ),
      ],
    );

    Widget mark(RecommendationField part, Widget child) =>
        marker?.call(part, child) ?? child;

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        mark(
          RecommendationField.identity,
          LayoutBuilder(
            builder: (context, constraints) {
              if (badge == null) return identity;
              final tickerWidth = logoSize +
                  logoGap +
                  singleLineTextWidth(
                    context,
                    signal.symbol,
                    symbolStyle,
                    textScaler: nameScaler,
                  );
              final badgeWidth = badge.width;
              if (constraints.maxWidth <
                  tickerWidth + AppSpace.s8 + badgeWidth) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    identity,
                    const SizedBox(height: AppSpace.s8),
                    badge.child,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: identity),
                  const SizedBox(width: AppSpace.s8),
                  SizedBox(width: badgeWidth, child: badge.child),
                ],
              );
            },
          ),
        ),
        if (!sample && (published != null || changed)) ...[
          const SizedBox(height: AppSpace.md),
          if (published != null)
            AyreText(
              'Published ${formatDisplayDate(published)}',
              style: secondaryStyle,
            ),
          if (revised != null)
            AyreText(
              'Revised ${formatDisplayDate(revised)}'
              '${revisionHasTime ? ' · ${_revisionTime(revised)}' : ''}',
              style: secondaryStyle,
            ),
        ],
        if (showReason &&
            marker == null &&
            signal.rationale.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          Text(
            'Why this stock?',
            style: AppTypo.bodyStrong(t).copyWith(fontSize: 16),
          ),
          const SizedBox(height: AppSpace.xxs),
          _Rationale(
            key: ValueKey(signal.rationale),
            text: signal.rationale,
            expandable: true,
          ),
        ],
        SizedBox(height: walkthroughSample ? AppSpace.s8 : AppSpace.lg),
        if (marker case final markField?)
          _WalkthroughLevels(
            signal: signal,
            range: range,
            marker: markField,
            compact: sample,
            reveal: animation,
          )
        else
          RecommendationLevels(signal: signal),
      ],
    );

    final card = AyreCard(
      color: palette.cardFill,
      borderColor: palette.cardBorder,
      padding: EdgeInsets.symmetric(
        horizontal: walkthroughSample ? AppSpace.s13 : AppSpace.gutterOf(context),
        vertical: walkthroughSample ? AppSpace.s13 : AppSpace.cardPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          fields,
          if (range != null && walkthroughSample)
            _SampleRangeBar(
              signal: signal,
              ratio: range.rewardRatio,
              reveal: animation,
            ),
          if (marker != null &&
              showReason &&
              signal.rationale.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpace.s13),
            mark(
              RecommendationField.rationale,
              _Rationale(
                key: ValueKey(signal.rationale),
                text: signal.rationale,
                expandable: false,
              ),
            ),
          ],
          if (range != null && !walkthroughSample) ...[
            const SizedBox(height: AppSpace.s13),
            mark(
              RecommendationField.riskReward,
              RecommendationRiskReward(
                rewardRatio: range.rewardRatio,
                prices: calculation,
                interactive: marker == null,
                animateDial: status == RecommendationStatus.current && marker == null,
              ),
            ),
          ],
        ],
      ),
    );
    if (!sample && marker == null) return card;
    return Semantics(
      container: true,
      label: 'Sample, not a real recommendation',
      child: card,
    );
  }
}

class _Rationale extends StatefulWidget {
  const _Rationale({
    super.key,
    required this.text,
    required this.expandable,
  });

  final String text;
  final bool expandable;

  @override
  State<_Rationale> createState() => _RationaleState();
}

class _RationaleState extends State<_Rationale> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = AppTypo.reading(t);
    if (!widget.expandable) return AyreText(widget.text, style: style);
    return LayoutBuilder(
      builder: (context, constraints) {
        const lines = 5;
        final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);
        final run = AyreText.layout(
          widget.text,
          MediaQuery.boldTextOf(context)
              ? effectiveStyle.copyWith(fontWeight: FontWeight.bold)
              : effectiveStyle,
          MediaQuery.textScalerOf(context),
        );
        final painter = TextPainter(
          text: run.span,
          maxLines: lines,
          textDirection: Directionality.of(context),
          textScaler: run.scaler,
          locale: Localizations.maybeLocaleOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        final text = AyreText(
          widget.text,
          style: style,
          maxLines: _expanded ? null : lines,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        );
        if (!overflows) return text;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppMotion.resize(
              context,
              alignment: AlignmentDirectional.topStart,
              duration: AppMotion.expand,
              curve: AppMotion.easeInOut,
              child: text,
            ),
            Semantics(
              expanded: _expanded,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: t.link,
                  minimumSize: const Size.square(AppSpace.minTarget),
                ),
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(
                  _expanded ? 'Read less' : 'Read more',
                  style: const TextStyle(decoration: TextDecoration.underline),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
