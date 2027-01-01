part of 'ayre_weekly_report.dart';

// ─── Week picker ───────────────────────────────────────────────────────────

class _WeekPickerSheet extends StatefulWidget {
  const _WeekPickerSheet({required this.reports, required this.selectedIndex});

  final List<WeeklyReport> reports;
  final int selectedIndex;

  @override
  State<_WeekPickerSheet> createState() => _WeekPickerSheetState();
}

class _WeekPickerSheetState extends State<_WeekPickerSheet> {
  // Only offer months with published reports. A week belongs to its start month.
  final _months = <DateTime, List<WeeklyReport>>{};
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    for (final (i, report) in widget.reports.indexed) {
      final start = report.weekStart;
      final month = DateTime(start.year, start.month);
      (_months[month] ??= []).add(report);
      if (i == widget.selectedIndex) _month = month;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dates = MaterialLocalizations.of(context);
    final selected = widget.reports[widget.selectedIndex];
    final months = _months.keys.toList();
    final index = months.indexOf(_month);
    final weeks = _months[_month]!;
    final selectedInView = weeks.any((week) => week.id == selected.id);
    final latestInView = weeks.any((week) => week.id == widget.reports.first.id);
    // Use a single layout for the month, including weeks that span two years.
    final dateStyle = AppTypo.ticker(fontSize: 15, height: 1.35);
    final minDateWidth = weeks.map((week) {
      final short = formatWeekRange(
        week.weekStart,
        week.weekEnd,
        abbreviated: true,
        showYear: false,
      );
      return singleLineTextWidth(context, short, dateStyle);
    }).reduce(math.max);
    final countWidth = weeks
        .map((week) => singleLineTextWidth(
              context,
              _stockCount(week),
              AppTypo.meta(t),
            ))
        .reduce(math.max);
    final monthStyle = AppTypo.rowLabel(t, color: t.accentInk);

    Widget monthButton(int offset) {
      final next = index + offset;
      return IconButton(
        tooltip: offset > 0 ? 'Earlier month' : 'Later month',
        onPressed: next < 0 || next >= months.length
            ? null
            : () => setState(() => _month = months[next]),
        icon: FinanceIcon(
          FinanceGlyph.chevron,
          quarterTurns: offset > 0 ? 2 : 0,
          size: 18,
        ),
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppSpace.minTarget),
          foregroundColor: t.accentInk,
          disabledForegroundColor: t.textDisabled.withValues(alpha: .45),
        ),
      );
    }

    return AyreSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Choose a week', style: AppTypo.sectionTitle(t)),
                ),
              ),
              IconButton(
                tooltip: dates.closeButtonTooltip,
                onPressed: () => Navigator.of(context).pop(),
                icon: AyreIcon(AyreGlyph.close, color: t.foregroundMuted),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          for (final (label, report) in [
            if (widget.selectedIndex > 0) ...[
              if (!selectedInView) ('Selected', selected),
              if (!latestInView) ('Latest', widget.reports.first),
            ] else if (!selectedInView)
              ('Latest week · Selected', selected),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s8),
              child: AyreText(
                '$label · ${formatWeekRange(report.weekStart, report.weekEnd, abbreviated: true)}',
                style: AppTypo.body(t),
              ),
            ),
          if (months.length > 1)
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.sheetOption,
                borderRadius: AppShape.field,
              ),
              child: Row(
                children: [
                  monthButton(1),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<DateTime>(
                        value: _month,
                        isExpanded: true,
                        alignment: Alignment.center,
                        borderRadius: AppShape.field,
                        itemHeight: null,
                        menuMaxHeight: MediaQuery.sizeOf(context).height * .5,
                        dropdownColor: t.surface,
                        icon: AyreIcon(
                          AyreGlyph.down,
                          size: 16,
                          color: t.accentInk,
                        ),
                        items: [
                          for (final month in months)
                            DropdownMenuItem(
                              value: month,
                              alignment: Alignment.center,
                              child: AyreText(
                                dates.formatMonthYear(month),
                                style: monthStyle,
                                textAlign: TextAlign.center,
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _month = value);
                        },
                      ),
                    ),
                  ),
                  monthButton(-1),
                ],
              ),
            )
          else
            AyreText(dates.formatMonthYear(_month), style: monthStyle),
          const SizedBox(height: AppSpace.s13),
          for (final (i, week) in weeks.indexed) ...[
            if (i > 0 &&
                week.id != selected.id &&
                weeks[i - 1].id != selected.id)
              const HairlineDivider(
                indent: AppSpace.md,
                endIndent: AppSpace.md,
              ),
            _WeekOption(
              week: week,
              dateStyle: dateStyle,
              minDateWidth: minDateWidth,
              countWidth: countWidth,
              selected: week.id == selected.id,
              latest: week.id == widget.reports.first.id,
            ),
          ],
          if (index > 0 || widget.selectedIndex > 0) ...[
            const SizedBox(height: AppSpace.xs),
            AyreButton(
              kind: AyreButtonKind.outline,
              label: 'Go to latest week',
              onPressed: () =>
                  Navigator.of(context).pop(widget.reports.first.id),
            ),
          ],
        ],
      ),
    );
  }
}

String _stockCount(WeeklyReport week) {
  final count = week.stocks.length;
  return '$count ${count == 1 ? 'stock' : 'stocks'}';
}

class _WeekOption extends StatelessWidget {
  const _WeekOption({
    required this.week,
    required this.dateStyle,
    required this.minDateWidth,
    required this.countWidth,
    required this.selected,
    required this.latest,
  });

  final WeeklyReport week;
  final TextStyle dateStyle;
  final double minDateWidth;
  final double countWidth;
  final bool selected;
  final bool latest;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final range = formatWeekRange(
      week.weekStart,
      week.weekEnd,
      separator: ' to ',
    );
    final detail = _stockCount(week);
    final ink = selected ? t.accentInk : t.textPrimary;
    final statusStyle = AppTypo.fieldLabel(t, color: t.accentInk);
    final statusWidth = math.max(
      singleLineTextWidth(context, 'Latest week', statusStyle),
      singleLineTextWidth(context, 'Selected', statusStyle) + 20,
    );
    final date = _WeekDates(
      week: week,
      inPicker: true,
      style: dateStyle.copyWith(color: ink),
    );
    final status = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (latest) Text('Latest week', style: statusStyle),
        if (selected)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text('Selected', style: statusStyle)),
              const SizedBox(width: AppSpace.xxs),
              AyreIcon(AyreGlyph.check, size: 16, color: ink),
            ],
          ),
      ],
    );
    void choose() => Navigator.of(context).pop(week.id);

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      label: '$range, $detail${latest ? ', latest week' : ''}',
      onTap: choose,
      child: PressableScale(
        onTap: choose,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.sm,
            vertical: AppSpace.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? t.accentSoft : Colors.transparent,
            borderRadius: AppShape.field,
          ),
          child: LayoutBuilder(
            builder: (context, bounds) {
              final dateWidth = bounds.maxWidth -
                  countWidth - statusWidth - 2 * AppSpace.s8;
              final count = Text(detail, style: AppTypo.meta(t));
              if (dateWidth >= minDateWidth) {
                return Row(
                  children: [
                    Expanded(child: date),
                    const SizedBox(width: AppSpace.s8),
                    SizedBox(width: countWidth, child: count),
                    const SizedBox(width: AppSpace.s8),
                    SizedBox(width: statusWidth, child: status),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  date,
                  const SizedBox(height: AppSpace.xxs),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.xxs,
                    children: [count, if (selected || latest) status],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
