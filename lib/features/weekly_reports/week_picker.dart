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
              ('Selected', selected),
              ('Latest', widget.reports.first),
            ] else if (index > 0)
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
              selected: week.id == selected.id,
              latest: week.id == widget.reports.first.id,
            ),
          ],
          if (index > 0 || widget.selectedIndex > 0) ...[
            const SizedBox(height: AppSpace.xs),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(widget.reports.first.id),
              child: const Text('Go to latest week'),
            ),
          ],
        ],
      ),
    );
  }
}

class _WeekOption extends StatelessWidget {
  const _WeekOption({
    required this.week,
    required this.selected,
    required this.latest,
  });

  final WeeklyReport week;
  final bool selected;
  final bool latest;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final count = week.stocks.length;
    final range = formatWeekRange(
      week.weekStart,
      week.weekEnd,
      separator: ' to ',
    );
    final detail = '$count ${count == 1 ? 'stock' : 'stocks'}';
    final ink = selected ? t.accentInk : t.textPrimary;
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
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? t.accentSoft : Colors.transparent,
            borderRadius: AppShape.field,
            border: Border.all(
              color: selected ? t.accentInk : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _WeekDates(
                      week: week,
                      inPicker: true,
                      style: AppTypo.ticker(
                        fontSize: 15,
                        height: 1.35,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    Wrap(
                      spacing: AppSpace.xs,
                      runSpacing: AppSpace.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AyreText(detail, style: AppTypo.meta(t)),
                        if (latest)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: t.highlight,
                                  shape: BoxShape.circle,
                                ),
                                child: const SizedBox.square(dimension: 5),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  selected
                                      ? 'Latest week · Selected'
                                      : 'Latest week',
                                  style: AppTypo.fieldLabel(
                                    t,
                                    color: t.accentInk,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              if (selected)
                Container(
                  width: AppSpace.xl,
                  height: AppSpace.xl,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.accent,
                  ),
                  child: AyreIcon(AyreGlyph.check, size: 16, color: t.onAccent),
                )
              else
                AyreIcon(AyreGlyph.forward, size: 20, color: t.foregroundMuted),
            ],
          ),
        ),
      ),
    );
  }
}
