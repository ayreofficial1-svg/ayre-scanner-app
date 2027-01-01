part of 'ayre_weekly_report.dart';

enum ReportField { identity, returns, entry, outcome, exit }

typedef ReportMarker = Widget Function(ReportField, Widget);

const _missingPerShare = 'Amount per share unavailable';
const _detailGap = AppSpace.xs;

TextStyle _companyStyle(AppThemeTokens t) =>
    AppTypo.display(fontSize: 17, height: 1.3, color: t.textPrimary);
TextStyle _returnStyle(Color color) => AppTypo.ticker(
  fontSize: 18,
  fontWeight: FontWeight.w800,
  height: 1.3,
  color: color,
);
TextStyle _perShareStyle(Color color) =>
    AppTypo.ticker(fontSize: 14, height: 1.4, color: color);
TextStyle _detailStyle(AppThemeTokens t) =>
    AppTypo.value(t, fontSize: 16).copyWith(height: 1.35);

typedef _ReportDetail = ({
  String label,
  String value,
  String? date,
  Color color,
});

enum _Outcome {
  target('Target hit', AyreGlyph.target),
  stop('Stop loss hit', AyreGlyph.shield),
  unclassified('Unclassified', AyreGlyph.about),
  unavailable('Unavailable', AyreGlyph.empty);

  const _Outcome(this.label, this.glyph);

  final String label;
  final AyreGlyph glyph;

  Color color(AppThemeTokens t) => switch (this) {
    target => t.positiveText,
    stop => t.negativeText,
    _ => t.foregroundMuted,
  };
}

/// Keep displayed strings and width calculations on the same formatting path.
extension _ReportValues on WeeklyReportStock {
  num? get percent => profitPct?.isFinite == true ? profitPct : null;
  num? get amount => pnlAmount?.isFinite == true ? pnlAmount : null;
  num? get entry => entryPrice?.isFinite == true ? entryPrice : null;
  num? get exit => exitPrice?.isFinite == true ? exitPrice : null;
  _Outcome get classification => switch (outcome) {
    'target' => _Outcome.target,
    'stop_loss' => _Outcome.stop,
    _ when percent != null || amount != null => _Outcome.unclassified,
    _ => _Outcome.unavailable,
  };

  String get returnText =>
      percent == null ? 'Return —' : _reportPercent(percent!);
  String get perShare => amount == null
      ? '— per share'
      : '${_formatSignedRupees(amount!)} per share';
  String? get movement => entry != null && exit != null
      ? '${_compactRupees(entry!)} → ${_compactRupees(exit!)}'
      : null;

  List<_ReportDetail> details(WeeklyReport report, AppThemeTokens t) {
    String price(num? value) => value == null ? '—' : '₹${formatPrice(value)}';
    String date(DateTime? value) => value == null
        ? 'No date'
        : formatDisplayDate(
            value,
            includeYear: value.year != report.weekEnd.year,
          );
    return [
      (
        label: 'Entry price',
        value: price(entry),
        date: date(dateOfRecommendation),
        color: t.textPrimary,
      ),
      (
        label: 'Outcome',
        value: classification.label,
        date: null,
        color: classification.color(t),
      ),
      (
        label: 'Exit price',
        value: price(exit),
        date: date(exitDate),
        color: t.textPrimary,
      ),
    ];
  }
}

/// Share widths only for the lower price grid. One long company name must
/// never displace the return on another stock's header.
class _ReportColumns {
  _ReportColumns.measure(
    BuildContext context,
    WeeklyReport report,
    Iterable<WeeklyReportStock> stocks,
  ) {
    final t = context.tokens;
    final labelStyle = AppTypo.fieldLabel(t, color: t.foregroundMuted);
    final dateStyle = AppTypo.valueSmall(t).copyWith(height: 1.4);
    final valueStyle = _detailStyle(t);
    final widths = <(String, TextStyle), double>{};
    double width(String text, TextStyle style) => widths.putIfAbsent((
      text,
      style,
    ), () => singleLineTextWidth(context, text, style));
    for (final stock in stocks) {
      for (final (i, field) in stock.details(report, t).indexed) {
        final caption = math.max(
          width(field.label, labelStyle),
          field.date == null ? 0.0 : width(field.date!, dateStyle),
        );
        final value = width(field.value, valueStyle);
        final requiredWidth = math.max(caption, value);
        if (i != 1) side = math.max(side, requiredWidth);
        if (field.date != null) {
          datedLabel = math.max(
            datedLabel,
            width('${field.label} · ${field.date}', labelStyle),
          );
        }
        inline = math.max(inline, caption + _detailGap + value);
      }
    }
  }

  double side = 0;
  double datedLabel = 0;
  double inline = 0;
}

class WeeklyResultCard extends StatelessWidget {
  const WeeklyResultCard({
    super.key,
    required this.stock,
    required this.report,
    this.marker,
  }) : sample = false,
       _columns = null;

  const WeeklyResultCard._published({
    required this.stock,
    required this.report,
    required _ReportColumns this._columns,
  }) : sample = false,
       marker = null;

  const WeeklyResultCard.sample({
    super.key,
    required this.stock,
    required this.report,
  }) : sample = true,
       _columns = null,
       marker = null;

  final _ReportColumns? _columns;
  final bool sample;
  final ReportMarker? marker;

  final WeeklyReportStock stock;
  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final loss = t.negativeText;
    final pct = stock.percent;
    final pnl = stock.amount;
    final name = stock.name?.trim() ?? '';
    final movement = sample || marker != null ? stock.movement : null;
    final returnText = stock.returnText;
    final profitPerShare = stock.perShare;
    final fields = stock.details(report, t);
    final outcome = fields[1].value;
    final outcomeColor = fields[1].color;
    final entryValue = fields.first.value;
    final exitValue = fields.last.value;
    final gain = t.positiveText;
    Color signedTone(num value) => !value.isFinite || value == 0
        ? t.textPrimary
        : (value > 0 ? gain : loss);

    final published = !sample && marker == null;
    final titleStyle = _companyStyle(t);
    final returnStyle = _returnStyle(
      pct == null ? t.foregroundMuted : signedTone(pct),
    ).copyWith(fontSize: published ? 21 : 18);
    final secondaryStyle = AppTypo.meta(t);
    final profitStyle = _perShareStyle(
      pnl == null ? t.foregroundMuted : signedTone(pnl),
    );
    final identity = AyreStockIdentity(
      symbol: stock.symbol,
      name: name,
      titleStyle: titleStyle,
      subtitleStyle: secondaryStyle,
      logoSize: published ? AppSpace.s34 : AppShape.iconTileSize,
      logoGap: published ? AppSpace.s8 : AppSpace.sm,
      sample: !published,
      fallbackSubtitle: marker != null ? movement : null,
    );
    final hasName = identity.hasCompany;
    final percentText = AyreText(
      returnText,
      style: returnStyle,
      textAlign: TextAlign.end,
      semanticsLabel: pct == null ? 'Return unavailable' : null,
    );
    final amountText = AyreText(
      profitPerShare,
      style: profitStyle,
      textAlign: TextAlign.end,
      semanticsLabel: pnl == null ? _missingPerShare : null,
    );
    final returns = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        percentText,
        if (pnl != null || marker == null) ...[
          const SizedBox(height: AppSpace.xxs),
          amountText,
        ],
      ],
    );
    const sampleChip = AyreChip(label: 'Sample', tone: ChipTone.neutral);
    if (sample) {
      return _ReportStockFrame(
        summary: [
          'Sample, not a real result',
          hasName ? name : stock.symbol,
          outcome,
          if (movement != null)
            'Entry price $entryValue, exit price $exitValue',
        ].join(', '),
        outcomeColor: outcomeColor,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.s8,
              runSpacing: AppSpace.xs,
              children: [
                AyreText(hasName ? name : stock.symbol, style: titleStyle),
                sampleChip,
              ],
            ),
            const SizedBox(height: AppSpace.s8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.s8,
              runSpacing: AppSpace.xs,
              children: [
                Text(
                  outcome,
                  style: AppTypo.bodyStrong(t, color: outcomeColor),
                ),
                if (movement != null)
                  AyreText(movement, style: AppTypo.value(t)),
              ],
            ),
          ],
        ),
      );
    }
    final header =
        marker?.call(
          ReportField.identity,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sampleChip,
              const SizedBox(height: AppSpace.xs),
              identity,
            ],
          ),
        ) ??
        identity;
    final result = marker?.call(ReportField.returns, returns) ?? returns;
    String changeLabel(num value) =>
        value > 0 ? 'Gain' : (value < 0 ? 'Loss' : 'No change');

    final widths = _columns ?? _ReportColumns.measure(context, report, [stock]);
    final details = _StockDetails(
      marker: marker,
      fields: fields,
      widths: widths,
    );
    if (marker != null) {
      return Semantics(
        container: true,
        label: 'Sample, not a real result',
        child: _ReportStockFrame(
          outcomeColor: outcomeColor,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: AppSpace.xs),
              result,
            ],
          ),
          details: details,
        ),
      );
    }

    final summary = [
      if (hasName) name,
      'NSE: ${stock.symbol}',
      if (pct != null)
        '${changeLabel(pct)} ${_absoluteDelta(pct, percent: true)}'
      else
        'Return unavailable',
      if (pnl != null)
        '${changeLabel(pnl)} per share '
            '${_absoluteDelta(pnl, percent: false)}'
      else
        _missingPerShare,
      if (stock.entry == null)
        'Entry price unavailable, ${fields.first.date}'
      else
        'Entry price, $entryValue, ${fields.first.date}',
      'Outcome, $outcome',
      if (stock.exit == null)
        'Exit price unavailable, ${fields.last.date}'
      else
        'Exit price, $exitValue, ${fields.last.date}',
    ].join(', ');

    final kind = stock.classification;
    final labelStyle = AppTypo.bodyStrong(t, color: outcomeColor);
    final status = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AyreIcon(kind.glyph, color: outcomeColor, size: 18),
        const SizedBox(width: AppSpace.s8),
        Flexible(child: Text(outcome, style: labelStyle)),
      ],
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: summary,
      child: AyreCard(
        padding: const EdgeInsets.all(AppSpace.md),
        borderColor: t.hairline,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // A long ticker or return can use a full line without reducing
            // the text size or clipping a digit.
            Widget pair(
              Widget leading,
              Widget trailing,
              double leadingWidth,
              double trailingWidth,
            ) {
              if (leadingWidth + AppSpace.s8 + trailingWidth <=
                  constraints.maxWidth) {
                return Row(
                  children: [
                    Expanded(child: leading),
                    const SizedBox(width: AppSpace.s8),
                    trailing,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  leading,
                  const SizedBox(height: AppSpace.xxs),
                  trailing,
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                pair(
                  identity,
                  percentText,
                  identity.minimumWidth(context),
                  singleLineTextWidth(context, returnText, returnStyle),
                ),
                const SizedBox(height: AppSpace.sm),
                pair(
                  status,
                  amountText,
                  18 + AppSpace.s8 +
                      singleLineTextWidth(context, outcome, labelStyle),
                  singleLineTextWidth(context, profitPerShare, profitStyle),
                ),
                const SizedBox(height: AppSpace.sm),
                const HairlineDivider(),
                const SizedBox(height: AppSpace.sm),
                details,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ReportStockFrame extends StatelessWidget {
  const _ReportStockFrame({
    required this.header,
    this.published = false,
    this.details,
    this.outcomeColor,
    this.summary,
  });

  final Widget header;
  final bool published;
  final Widget? details;
  final Color? outcomeColor;
  final String? summary;

  static const double _stripeWidth = 3;
  static const double _contentStart = AppSpace.md + _stripeWidth + AppSpace.xs;
  static const _padding = EdgeInsetsDirectional.fromSTEB(
    _contentStart,
    AppSpace.s13,
    AppSpace.md,
    AppSpace.s13,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    // Only the details sit on the tinted background in a published report.
    final tint = outcomeColor == t.negativeText
        ? Color.alphaBlend(t.negativeSoft, t.surface)
        : outcomeColor == null || outcomeColor == t.positiveText
        ? t.positiveSoft
        : t.surface;
    final fill = Color.lerp(t.surface, tint, .60)!;
    final edge = Color.lerp(fill, t.foregroundMuted, .19)!;
    Widget withStripe(Widget child, {required bool inDetails}) {
      if (outcomeColor == null || inDetails != published) return child;
      return Stack(
        children: [
          child,
          PositionedDirectional(
            start: inDetails ? AppSpace.sectionLabelBelow : AppSpace.md,
            top: AppSpace.s13,
            bottom: AppSpace.s13,
            width: _stripeWidth,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: outcomeColor,
                borderRadius: BorderRadius.circular(_stripeWidth),
              ),
            ),
          ),
        ],
      );
    }

    final top = Padding(
      padding: published ? const EdgeInsets.all(AppSpace.s13) : _padding,
      child: summary == null
          ? header
          : Semantics(
              container: true,
              excludeSemantics: true,
              label: summary,
              child: header,
            ),
    );

    return AyreCard(
      color: fill,
      borderColor: edge,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (published)
            ColoredBox(color: t.surface, child: top)
          else
            withStripe(top, inDetails: false),
          if (details case final body?) ...[
            if (!published)
              Divider(
                height: 1,
                thickness: 1,
                color: edge,
                indent: AppSpace.md,
                endIndent: AppSpace.md,
              ),
            withStripe(
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.s13,
                ),
                child: summary == null ? body : ExcludeSemantics(child: body),
              ),
              inDetails: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _StockDetails extends StatelessWidget {
  const _StockDetails({
    required this.fields,
    required this.widths,
    this.marker,
  });

  final ReportMarker? marker;
  static const _parts = [
    ReportField.entry,
    ReportField.outcome,
    ReportField.exit,
  ];
  final List<_ReportDetail> fields;
  final _ReportColumns widths;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final labelStyle = AppTypo.fieldLabel(t, color: t.foregroundMuted);
    final dateStyle = AppTypo.valueSmall(t).copyWith(height: 1.4);
    const gap = _detailGap;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const arrow = 18.0;
        final paired =
            marker == null && widths.side * 2 + 2 * gap + arrow <= width;
        // Keep both amounts on the same baseline even if one date has a year.
        final joinDates =
            paired && widths.datedLabel * 2 + 2 * gap + arrow <= width;
        final inline = widths.inline <= width;
        Widget detail(int i, {bool line = false}) {
          final field = fields[i];
          final align = switch (i) {
            _ when line || !paired => TextAlign.start,
            0 => TextAlign.start,
            1 => TextAlign.center,
            _ => TextAlign.end,
          };
          final joinDate = joinDates && field.date != null;
          final label = AyreText(
            joinDate ? '${field.label} · ${field.date}' : field.label,
            style: labelStyle,
            textAlign: align,
          );
          final value = AyreText(
            field.value,
            style: _detailStyle(t).copyWith(color: field.color),
            semanticsLabel: field.value == '—' ? 'Unavailable' : null,
            textAlign: line ? TextAlign.end : align,
          );
          final caption = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              label,
              if (!line) ...[const SizedBox(height: AppSpace.xxs), value],
              if (field.date != null && !joinDate) ...[
                const SizedBox(height: 2),
                AyreText(field.date!, style: dateStyle, textAlign: align),
              ],
            ],
          );
          final body = line
              ? Row(
                  children: [
                    Expanded(child: caption),
                    const SizedBox(width: gap),
                    value,
                  ],
                )
              : caption;
          return marker?.call(_parts[i], body) ?? body;
        }

        if (paired) {
          return Row(
            children: [
              Expanded(child: detail(0)),
              const SizedBox(width: gap),
              Icon(Icons.arrow_forward, color: t.foregroundMuted, size: arrow),
              const SizedBox(width: gap),
              Expanded(child: detail(2)),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < fields.length; i++)
              if (marker != null || i != 1) ...[
                if (i > 0) const SizedBox(height: AppSpace.sm),
                detail(i, line: inline),
              ],
          ],
        );
      },
    );
  }
}

// ─── See all ───────────────────────────────────────────────────────────────

/// "See all N stocks" / "Show less" — an in-place expand of the same week.
/// 48pt tall target.
class _ExpandToggle extends StatelessWidget {
  const _ExpandToggle({
    required this.expanded,
    required this.count,
    required this.onTap,
  });

  final bool expanded;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      expanded: expanded,
      child: PressableScaleRow(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
              child: AyreText(
                expanded
                    ? 'Show less'
                    : count == 1
                    ? 'See 1 stock'
                    : 'See all $count stocks',
                style: AppTypo.ui(
                  fontSize: AppTextScale.body,
                  fontWeight: FontWeight.w700,
                  color: t.link,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
