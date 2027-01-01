import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/market_models.dart' show WeeklyReportStock;
import 'package:ayre_scanner/features/legal/legal_config.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'onboarding_art.dart';
import 'onboarding_sample_data.dart';

/// The three illustrated chapters share a mast and a fixed reading width.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.index,
    required this.active,
    required this.footer,
  }) : assert(index >= 0 && index < 3);

  final int index;
  final bool active;
  final Widget footer;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final _reveal = AnimationController(vsync: this, duration: AppMotion.pageTransition);

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _revealWhenVisible();
  }

  @override
  void didUpdateWidget(OnboardingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) _revealWhenVisible();
  }

  void _revealWhenVisible() {
    // The page stays alive for back navigation. Finish an interrupted reveal
    // once so a quick swipe cannot leave an offscreen animation running.
    if (MediaQuery.disableAnimationsOf(context) ||
        (!widget.active && _reveal.isAnimating)) {
      _reveal.value = 1;
    } else if (widget.active && _reveal.isDismissed) {
      _reveal.forward();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = context.tokens;
    final gutter = AppSpace.gutterOf(context);
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final largeType = scale > 1.25;
    return LayoutBuilder(
      builder: (context, viewport) {
        final compact = viewport.maxHeight < 570 || largeType;
        final fraction = switch (widget.index) {
          0 => .49,
          1 => .33,
          _ => .35,
        };
        final height = (viewport.maxHeight * fraction / scale.clamp(1.0, 2.0))
            .clamp(96.0, compact ? 210.0 : 356.0)
            .toDouble();
        final story = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipPath(
              clipper: const _MastEdge(),
              child: ColoredBox(
                color: t.mast.fill,
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SizedBox(
                    height: height,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 540),
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpace.s8,
                            bottom: AppSpace.s21,
                          ),
                          child: OnboardingArt(index: widget.index, reveal: _reveal),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              bottom: false,
              child: ContentWidth(
                maxWidth: 512,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    compact || widget.index != 0 ? AppSpace.s13 : AppSpace.s26,
                    gutter,
                    AppSpace.s13,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: switch (widget.index) {
                      0 => const _Introduction(),
                      1 => const _Recommendations(),
                      _ => const _WeeklyOverview(),
                    },
                  ),
                ),
              ),
            ),
          ],
        );
        // Keep the past-performance note ahead of Compare plans even if
        // the two sample outcomes need more space than the viewport.
        if (compact || widget.index == 2) {
          return SingleChildScrollView(
            primary: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [story, widget.footer],
              ),
            ),
          );
        }
        return Column(
          children: [
            Expanded(child: SingleChildScrollView(primary: false, child: story)),
            widget.footer,
          ],
        );
      },
    );
  }
}

class _MastEdge extends CustomClipper<Path> {
  const _MastEdge();

  @override
  Path getClip(Size size) => Path()
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height - 18)
    ..quadraticBezierTo(size.width * .39, size.height + 6, 0, size.height - 4)
    ..close();

  @override
  bool shouldReclip(_MastEdge oldClipper) => false;
}

class _Introduction extends StatelessWidget {
  const _Introduction();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final title = AppTypo.pageTitle(t).copyWith(
      fontSize: (MediaQuery.sizeOf(context).width * .105).clamp(31.0, 48.0).toDouble(),
      letterSpacing: -1.2,
      height: 1.12,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          label: 'What’s behind a stock pick?',
          excludeSemantics: true,
          child: Text.rich(
            TextSpan(
              style: title,
              children: [
                const TextSpan(text: 'What’s behind a stock '),
                WidgetSpan(
                  style: title,
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  // WidgetSpan already applies this run's scaled font size.
                  child: MediaQuery.withNoTextScaling(
                    child: CustomPaint(
                      painter: _BrushStroke(t.notch),
                      child: Text(
                        'pick?',
                        style: title.copyWith(color: t.highlightText),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s21),
        Text(
          'See why an analyst chose a stock and which prices to watch. '
          'Follow the results in free weekly reports.',
          style: AppTypo.reading(t, color: t.foregroundMuted).copyWith(fontSize: 17),
        ),
      ],
    );
  }
}

/// The hand-drawn underline from the Investee website follows the word at
/// every text size, even when the heading wraps.
class _BrushStroke extends CustomPainter {
  const _BrushStroke(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(0, size.height * .92);
    canvas.scale(size.width / 112, size.height / 80);
    canvas.drawPath(
      Path()
        ..moveTo(2, 12)
        ..quadraticBezierTo(41, -4, 108, 4)
        ..quadraticBezierTo(114, 6, 109, 8)
        ..quadraticBezierTo(55, 4, 5, 15)
        ..quadraticBezierTo(0, 15, 2, 12)
        ..close(),
      Paint()..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BrushStroke old) => old.color != color;
}

class _Heading extends StatelessWidget {
  const _Heading(this.section, this.title);

  final String? section;
  final String title;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (section case final label?) ...[
            Text(label.toUpperCase(), style: AppTypo.label(t, color: t.accentInk)),
            const SizedBox(height: AppSpace.s8),
          ],
          Text(
            title,
            style: AppTypo.pageTitle(t).copyWith(
              fontSize: (MediaQuery.sizeOf(context).width * .08)
                  .clamp(26.0, 36.0)
                  .toDouble(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Recommendations extends StatelessWidget {
  const _Recommendations();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    const stock = OnboardingSamples.recommendation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Heading(null, 'Three prices to watch'),
        const SizedBox(height: AppSpace.sm),
        const _ExampleHeader(AyreGlyph.home, 'Home', 'Fictional stock pick'),
        const SizedBox(height: AppSpace.s8),
        AyreCard(
          padding: const EdgeInsets.all(AppSpace.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpace.s8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(stock.name!, style: AppTypo.sectionHeading(t)),
                  Text(stock.symbol, style: AppTypo.meta(t)),
                ],
              ),
              const SizedBox(height: AppSpace.xxs),
              Text(
                'The analyst picked it because repeat orders grew.',
                style: AppTypo.hint(t),
              ),
              const SizedBox(height: AppSpace.sm),
              ClipRRect(
                borderRadius: AppShape.field,
                child: Column(
                  children: [
                    _ExampleLine(
                      glyph: AyreGlyph.entry,
                      label: 'Entry',
                      detail: 'Suggested buy price',
                      amount: '₹${stock.entry}',
                    ),
                    _ExampleLine(
                      glyph: AyreGlyph.target,
                      label: 'Target',
                      detail: 'Price the analyst aims for',
                      amount: '₹${stock.exitPrice}',
                    ),
                    _ExampleLine(
                      glyph: AyreGlyph.shield,
                      label: 'Stop loss',
                      detail: 'Planned exit to limit a loss',
                      amount: '₹${stock.stop}',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!kRaName.startsWith('[') && !kRaRegistrationNumber.startsWith('[')) ...[
          const SizedBox(height: AppSpace.s13),
          Text(
            '$kRaName · SEBI registration $kRaRegistrationNumber',
            style: AppTypo.meta(t),
          ),
        ],
      ],
    );
  }
}

class _WeeklyOverview extends StatelessWidget {
  const _WeeklyOverview();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final stocks = OnboardingSamples.report.stocks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Heading('Free weekly reports', 'What happened next?'),
        const SizedBox(height: AppSpace.sm),
        Text(
          'See which stocks hit a target or stop loss each week, '
          'along with the gain or loss per share.',
          style: AppTypo.reading(t, color: t.foregroundMuted),
        ),
        const SizedBox(height: AppSpace.md),
        const _ExampleHeader(AyreGlyph.report, 'Reports', 'Fictional examples'),
        for (final stock in stocks) ...[
          const SizedBox(height: AppSpace.s8),
          _ExampleResult(stock),
        ],
        const SizedBox(height: AppSpace.sm),
        Text(
          'Past results don’t guarantee future performance.',
          style: AppTypo.bodyStrong(t),
        ),
      ],
    );
  }
}

class _ExampleHeader extends StatelessWidget {
  const _ExampleHeader(this.icon, this.tab, this.description);

  final AyreGlyph icon;
  final String tab;
  final String description;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return MergeSemantics(
      child: Wrap(
        spacing: AppSpace.s8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          AyreIcon(icon, size: 18, color: t.accentInk),
          Text(tab, style: AppTypo.rowLabel(t)),
          Text(description, style: AppTypo.hint(t)),
        ],
      ),
    );
  }
}

class _ExampleResult extends StatelessWidget {
  const _ExampleResult(this.stock);

  final WeeklyReportStock stock;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final amount = stock.pnlAmount!;
    final color = amount > 0 ? t.positiveText : t.negativeText;
    return MergeSemantics(
      child: AyreCard(
        padding: EdgeInsets.zero,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.sm),
          decoration: BoxDecoration(
            border: BorderDirectional(start: BorderSide(color: color, width: 4)),
          ),
          child: Wrap(
            spacing: AppSpace.s8,
            runSpacing: AppSpace.s8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stock.name!, style: AppTypo.sectionHeading(t)),
                  const SizedBox(height: AppSpace.xxs),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AyreIcon(
                        stock.targetHit ? AyreGlyph.target : AyreGlyph.shield,
                        size: 16,
                        color: color,
                      ),
                      const SizedBox(width: AppSpace.xxs),
                      Flexible(
                        child: Text(
                          stock.targetHit ? 'Target hit' : 'Stop loss hit',
                          style: AppTypo.fieldLabel(t, color: color),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${amount > 0 ? '+' : '−'}₹${amount.abs()} per share',
                    style: AppTypo.value(t, color: color, fontSize: 16),
                  ),
                  const SizedBox(height: AppSpace.xxs),
                  Text(stock.symbol, style: AppTypo.meta(t)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExampleLine extends StatelessWidget {
  const _ExampleLine({
    required this.glyph,
    required this.label,
    required this.detail,
    required this.amount,
  });

  final AyreGlyph glyph;
  final String label;
  final String detail;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final highlighted = glyph == AyreGlyph.target;
    final ink = highlighted ? t.mast.ink : t.textPrimary;
    final stacked =
        MediaQuery.textScalerOf(context).scale(16) > 21 ||
        MediaQuery.sizeOf(context).width < 340;
    final value = Text(
      amount,
      style: AppTypo.num(
        fontWeight: FontWeight.w800,
        fontSize: 20,
        color: glyph == AyreGlyph.shield ? t.negativeText : ink,
      ),
    );
    return MergeSemantics(
      child: Container(
        color: highlighted ? t.mast.fill : t.accentSoft,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.s8,
        ),
        child: Row(
          children: [
            ExcludeSemantics(
              child: AyreIcon(glyph, color: ink, size: 18),
            ),
            const SizedBox(width: AppSpace.s8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTypo.rowLabel(t, color: ink)),
                  if (stacked) value,
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    detail,
                    style: AppTypo.hint(t, color: highlighted ? t.mast.muted : null),
                  ),
                ],
              ),
            ),
            if (!stacked) ...[const SizedBox(width: AppSpace.s8), value],
          ],
        ),
      ),
    );
  }
}
