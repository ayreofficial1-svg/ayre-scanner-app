part of 'ayre_weekly_report.dart';

enum ReportField { identity, returns, entry, outcome, exit }

typedef ReportMarker = Widget Function(ReportField, Widget);

const _missingPerShare = 'Amount per share unavailable';
const _detailGap = AppSpace.xs;

TextStyle _symbolStyle(AppThemeTokens t) =>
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

typedef _ReportDetail = ({String label, String value, String? date, Color color});

/// Keep displayed strings and width calculations on the same formatting path.
extension _ReportValues on WeeklyReportStock {
  num? get percent => profitPct?.isFinite == true ? profitPct : null;
  num? get amount => pnlAmount?.isFinite == true ? pnlAmount : null;
  num? get entry => entryPrice?.isFinite == true ? entryPrice : null;
  num? get exit => exitPrice?.isFinite == true ? exitPrice : null;
  String get company => name?.trim() ?? '';
  bool get hasCompany =>
      company.isNotEmpty && company.toUpperCase() != symbol.toUpperCase();
  String get returnText =>
      percent == null ? 'Return —' : _reportPercent(percent!);
  String get perShare => amount == null
      ? '— per share'
      : '${_formatSignedRupees(amount!)} per share';
  String? get movement => entry != null && exit != null
      ? '${_compactRupees(entry!)} → ${_compactRupees(exit!)}'
      : null;

  List<_ReportDetail> details(WeeklyReport report, AppThemeTokens t) {
    String price(num? value) =>
        value == null ? '—' : '₹${formatPrice(value)}';
    String date(DateTime? value) => value == null
        ? 'No date'
        : formatDisplayDate(
            value,
            includeYear: value.year != report.weekEnd.year,
          );
    final (result, ink) = switch (outcome) {
      'target' => ('Target hit', t.positiveText),
      'stop_loss' => ('Stop loss hit', t.negativeText),
      _ when percent != null || amount != null =>
        ('Unclassified', t.foregroundMuted),
      _ => ('Unavailable', t.foregroundMuted),
    };
    return [
      (
        label: 'Entry price',
        value: price(entry),
        date: date(dateOfRecommendation),
        color: t.textPrimary,
      ),
      (label: 'Outcome', value: result, date: null, color: ink),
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
    double width(String text, TextStyle style) => widths.putIfAbsent(
      (text, style),
      () => singleLineTextWidth(context, text, style),
    );
    for (final stock in stocks) {
      for (final (i, field) in stock.details(report, t).indexed) {
        final caption = math.max(
          width(field.label, labelStyle),
          field.date == null ? 0.0 : width(field.date!, dateStyle),
        );
        final value = width(field.value, valueStyle);
        final requiredWidth = math.max(caption, value);
        if (i == 1) {
          middle = math.max(middle, requiredWidth);
        } else {
          side = math.max(side, requiredWidth);
        }
        inline = math.max(inline, caption + _detailGap + value);
      }
    }
  }

  double side = 0;
  double middle = 0;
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
    final name = stock.company;
    final hasName = stock.hasCompany;
    final movement = stock.movement;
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
    final symbolStyle = _symbolStyle(t);
    final returnStyle = _returnStyle(
      pct == null ? t.foregroundMuted : signedTone(pct),
    );
    final secondaryStyle = AppTypo.meta(t);
    final profitStyle = _perShareStyle(
      pnl == null ? t.foregroundMuted : signedTone(pnl),
    );
    final identity = Row(
      children: [
        AyreInstrumentTile(
          symbol: stock.symbol,
          name: hasName ? name : null,
          size: published ? AppSpace.s34 : AyreInstrumentTile.defaultSize,
        ),
        SizedBox(width: published ? AppSpace.s8 : AppSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AyreText(stock.symbol, style: symbolStyle),
              if (hasName) ...[
                const SizedBox(height: 2),
                AyreText(name, style: secondaryStyle),
              ] else if (marker != null && movement != null) ...[
                const SizedBox(height: 2),
                AyreText(movement, style: secondaryStyle),
              ],
            ],
          ),
        ),
      ],
    );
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
          if (movement != null) 'Entry price $entryValue, exit price $exitValue',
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
                AyreText(hasName ? name : stock.symbol, style: symbolStyle),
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
                Text(outcome, style: AppTypo.bodyStrong(t, color: outcomeColor)),
                if (movement != null) AyreText(movement, style: AppTypo.value(t)),
              ],
            ),
          ],
        ),
      );
    }
    final header = marker?.call(
      ReportField.identity,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [sampleChip, const SizedBox(height: AppSpace.xs), identity],
      ),
    ) ?? identity;
    final result = marker?.call(ReportField.returns, returns) ?? returns;
    String changeLabel(num value) =>
        value > 0 ? 'Gain' : (value < 0 ? 'Loss' : 'No change');

    final widths = _columns ?? _ReportColumns.measure(context, report, [stock]);
    final frame = _ReportStockFrame(
      published: published,
      summary: marker != null
          ? null
          : [
              stock.symbol,
              if (hasName) name,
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
            ].join(', '),
      outcomeColor: outcomeColor,
      header: LayoutBuilder(
        builder: (context, constraints) {
          final returnWidth = math.max(
            singleLineTextWidth(context, returnText, returnStyle),
            singleLineTextWidth(context, profitPerShare, profitStyle),
          );
          const gapsAndLogo = AppSpace.s34 + 2 * AppSpace.s8;
          final nameRoom = constraints.maxWidth - gapsAndLogo - returnWidth;
          final symbolWidth = singleLineTextWidth(
            context,
            stock.symbol,
            symbolStyle,
          );
          // Reserve the two signed values first. Allow a long ticker or
          // company to wrap without forcing all other rows into a new layout.
          final minimumName = math.min(
            symbolWidth,
            MediaQuery.textScalerOf(context).scale(17) * 5,
          );
          if (published && nameRoom >= minimumName) {
            return Row(
              children: [
                Expanded(child: header),
                const SizedBox(width: AppSpace.s8),
                SizedBox(width: returnWidth, child: result),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: AppSpace.xs),
              result,
            ],
          );
        },
      ),
      details: _StockDetails(marker: marker, fields: fields, widths: widths),
    );
    if (marker == null) return frame;
    return Semantics(
      container: true,
      label: 'Sample, not a real result',
      child: frame,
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
    final fill = Color.lerp(t.surface, t.positiveSoft, .60)!;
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
        final columns =
            marker == null &&
            widths.side * 2 + widths.middle + 2 * gap <= width;
        // Keep the two prices on one baseline even when the outcome
        // needs its own row. At very large sizes, switch to a list.
        final paired =
            !columns && marker == null && widths.side * 2 + gap <= width;
        final inline = !columns && widths.inline <= width;
        Widget detail(int i, {bool line = false}) {
          final field = fields[i];
          final align = switch (i) {
            _ when line || (!columns && !paired) => TextAlign.start,
            0 => TextAlign.start,
            1 => TextAlign.center,
            _ => TextAlign.end,
          };
          final label = AyreText(
            field.label,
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
              if (field.date case final date?) ...[
                const SizedBox(height: 2),
                AyreText(date, style: dateStyle, textAlign: align),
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

        // The middle stays on the card's centerline even for unequal prices.
        if (columns) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: detail(0)),
              const SizedBox(width: gap),
              SizedBox(width: widths.middle, child: detail(1)),
              const SizedBox(width: gap),
              Expanded(child: detail(2)),
            ],
          );
        }
        if (paired) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: detail(0)),
                  const SizedBox(width: gap),
                  Expanded(child: detail(2)),
                ],
              ),
              const SizedBox(height: AppSpace.sm),
              detail(1, line: inline),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < fields.length; i++) ...[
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
                    : count == 1 ? 'See 1 stock' : 'See all $count stocks',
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
