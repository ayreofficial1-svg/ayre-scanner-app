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
    final titleStyle = marker == null
        ? AppTypo.sectionHeading(t)
        : AppTypo.cardTitle(t);
    final secondaryStyle = marker == null
        ? AppTypo.meta(t)
        : AppTypo.body(t, color: t.foregroundMuted);
    final range = _RecommendationRange.fromSignal(signal);
    final logoSize = marker == null
        ? RecommendationStyle.logoSize
        : AppSpace.s34;
    final logoGap = marker == null ? RecommendationStyle.logoGap : AppSpace.s8;
    final RecommendationPrices? calculation = range == null
        ? null
        : (entry: signal.entry!, target: signal.exitPrice!, stop: signal.stop!);
    final published = _localSignalDate(signal.addedOn);
    final revised = _revisionDate(signal);
    // Older records can have a revision date without a time. In particular,
    // don't infer midnight just because DateTime.tryParse supplies it.
    final changed = revised != null;
    // A ticker without a distinct company name has room for its publication
    // date. Keep publication and revision together when both are present.
    final publication = !sample && published != null
        ? 'Published ${formatDisplayDate(published)}'
        : null;
    final animation = MediaQuery.disableAnimationsOf(context) ? null : reveal;
    // Only the marked walkthrough replaces the standard risk panel with a bar.
    final walkthroughSample = sample && marker != null;
    ({Widget child, double width}) chip(AyreChip view) =>
        (child: view, width: view.singleLineWidth(context));
    final ({Widget child, double width})? badge;
    if (marker != null) {
      badge = chip(const AyreChip(label: 'Sample', tone: ChipTone.neutral));
    } else if (sample) {
      badge = chip(const AyreChip(label: 'Sample', uppercase: false));
    } else if (status != RecommendationStatus.current) {
      badge = chip(const AyreChip(label: 'Saved', tone: ChipTone.attention));
    } else if (changed) {
      badge = chip(const AyreChip(label: 'Revised', tone: ChipTone.brand, uppercase: false));
    } else if (published != null &&
        DateUtils.isSameDay(published, DateTime.now())) {
      badge = chip(const AyreChip(label: 'New', tone: ChipTone.badge, uppercase: false));
    } else {
      badge = null;
    }

    final identity = AyreStockIdentity(
      symbol: signal.symbol,
      name: signal.name,
      titleStyle: titleStyle,
      subtitleStyle: secondaryStyle,
      logoSize: logoSize,
      logoGap: logoGap,
      sample: sample || marker != null,
      fallbackSubtitle: marker == null && !changed ? publication : null,
    );
    final dateByTicker = !identity.hasCompany && identity.fallbackSubtitle != null;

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
              final available = constraints.maxWidth - AppSpace.s8 - badge.width;
              if (available < identity.minimumWidth(context)) {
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
                  SizedBox(width: badge.width, child: badge.child),
                ],
              );
            },
          ),
        ),
        if (!sample && !dateByTicker && (publication != null || changed)) ...[
          SizedBox(height: marker == null ? AppSpace.xs : AppSpace.md),
          if (publication != null)
            AyreText(publication, style: secondaryStyle),
          if (revised != null)
            _RevisionLine(
              date: revised,
              includeTime: _revisionTimePattern.hasMatch(signal.revisedAt ?? ''),
              style: secondaryStyle,
            ),
        ],
        if (!sample && status == RecommendationStatus.preview) ...[
          const SizedBox(height: AppSpace.xs),
          Semantics(
            liveRegion: true,
            child: Text(
              'Checking for updates…',
              style: AppTypo.fieldLabel(t, color: t.neutralText),
            ),
          ),
        ],
        if (showReason &&
            marker == null &&
            signal.rationale.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpace.sm),
          Text('Why this stock?', style: AppTypo.rowLabel(t)),
          const SizedBox(height: AppSpace.xxs),
          _Rationale(
            key: ValueKey(signal.rationale),
            text: signal.rationale,
            expandable: true,
          ),
        ],
        SizedBox(
          height: marker == null
              ? AppSpace.md
              : (walkthroughSample ? AppSpace.s8 : AppSpace.lg),
        ),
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
      padding: marker == null
          ? RecommendationStyle.pickPadding(context)
          : EdgeInsets.symmetric(
              horizontal: sample ? AppSpace.s13 : AppSpace.gutterOf(context),
              vertical: sample ? AppSpace.s13 : AppSpace.cardPadding,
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
            if (marker == null) ...[
              Text('Per ₹1 at risk', style: AppTypo.fieldLabel(t)),
              if (calculation != null &&
                  (signal.entryRange != null || signal.exitRange != null))
                AyreText(
                  'Based on entry ${recommendationPrice(calculation.entry)} '
                  'and target ${recommendationPrice(calculation.target)}.',
                  style: AppTypo.meta(t),
                ),
              const SizedBox(height: AppSpace.s8),
            ],
            mark(
              RecommendationField.riskReward,
              Theme(
                data: AppTheme.riskPanelThemeOf(context),
                child: RecommendationRiskReward(
                  rewardRatio: range.rewardRatio,
                  prices: calculation,
                  interactive: marker == null,
                  animateDial: status == RecommendationStatus.current && marker == null,
                ),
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

/// Keep the time and zone on the same line when a revision date is long.
class _RevisionLine extends StatelessWidget {
  const _RevisionLine({
    required this.date,
    required this.includeTime,
    required this.style,
  });

  final DateTime date;
  final bool includeTime;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final day = 'Revised ${formatDisplayDate(date)}';
    if (!includeTime) return AyreText(day, style: style);
    final time = _revisionTime(date);
    final line = '$day · $time';
    return LayoutBuilder(
      builder: (context, constraints) {
        final fits =
            singleLineTextWidth(context, line, style) <= constraints.maxWidth;
        return AyreText(fits ? line : '$day\n$time', style: style);
      },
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
  static const _lines = 5;
  bool _expanded = false;
  bool _overflows = false;
  ({
    String text,
    TextStyle style,
    TextScaler scaler,
    TextDirection direction,
    Locale? locale,
    double width,
  })? _measured;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_fontsChanged);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_fontsChanged);
    super.dispose();
  }

  void _fontsChanged() => setState(() => _measured = null);

  // Expansion and board refreshes often leave the five-line cutoff intact.
  // Retain only the last answer for this row, never the native text painter.
  bool _exceedsPreview(BuildContext context, TextStyle style, double width) {
    final effective = DefaultTextStyle.of(context).style.merge(style);
    final inputs = (
      text: widget.text,
      style: MediaQuery.boldTextOf(context)
          ? effective.copyWith(fontWeight: FontWeight.bold)
          : effective,
      scaler: MediaQuery.textScalerOf(context),
      direction: Directionality.of(context),
      locale: Localizations.maybeLocaleOf(context),
      width: width,
    );
    if (inputs == _measured) return _overflows;
    final run = AyreText.layout(inputs.text, inputs.style, inputs.scaler);
    final painter = TextPainter(
      text: run.span,
      maxLines: _lines,
      textDirection: inputs.direction,
      textScaler: run.scaler,
      locale: inputs.locale,
    )..layout(maxWidth: width);
    _overflows = painter.didExceedMaxLines;
    painter.dispose();
    _measured = inputs;
    return _overflows;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (!widget.expandable) {
      return AyreText(widget.text, style: AppTypo.reading(t));
    }
    final style = AppTypo.reading(t).copyWith(fontSize: 15, height: 1.45);
    return LayoutBuilder(
      builder: (context, constraints) {
        final text = AyreText(
          widget.text,
          style: style,
          maxLines: _expanded ? null : _lines,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        );
        if (!_exceedsPreview(context, style, constraints.maxWidth)) return text;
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
