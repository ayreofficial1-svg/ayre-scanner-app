import 'package:flutter/material.dart';

import '../legal/legal_config.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import 'onboarding_art.dart';

/// The three illustrated chapters share a mast and a fixed reading width.
/// The account form has its own scroll area so the keyboard can resize it.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.index,
    required this.active,
    required this.notifications,
    required this.onNotificationsChanged,
    required this.footer,
  }) : assert(index >= 0 && index < 3);

  final int index;
  final bool active;
  final bool notifications;
  final ValueChanged<bool> onNotificationsChanged;
  final Widget footer;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final _reveal = AnimationController(
    vsync: this,
    duration: AppMotion.rangeDraw,
  );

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
    if (widget.active && !oldWidget.active) _revealWhenVisible();
  }

  void _revealWhenVisible() {
    if (MediaQuery.disableAnimationsOf(context)) {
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
    final largeType = MediaQuery.textScalerOf(context).scale(16) > 21;
    return LayoutBuilder(
      builder: (context, viewport) {
        final compact = viewport.maxHeight < 510 || largeType;
        final fraction = switch (widget.index) {
          0 => .46,
          1 => .34,
          _ => .41,
        };
        final height = (viewport.maxHeight * fraction)
            .clamp(158.0, compact ? 210.0 : 326.0)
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
                          padding: const EdgeInsets.only(bottom: AppSpace.s21),
                          child: OnboardingArt(
                            index: widget.index,
                            reveal: _reveal,
                          ),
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
                    compact || widget.index == 1 ? AppSpace.s13 : AppSpace.s26,
                    gutter,
                    AppSpace.s13,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: switch (widget.index) {
                      0 => const _Introduction(),
                      1 => _Recommendations(
                        notifications: widget.notifications,
                        onChanged: widget.onNotificationsChanged,
                      ),
                      _ => const _WeeklyOverview(),
                    },
                  ),
                ),
              ),
            ),
            if (compact) widget.footer,
          ],
        );
        final scroll = SingleChildScrollView(primary: false, child: story);
        if (compact) return scroll;
        return Column(
          children: [
            Expanded(child: scroll),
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
      fontSize: (MediaQuery.sizeOf(context).width * .105)
          .clamp(31.0, 48.0)
          .toDouble(),
      letterSpacing: -1.2,
      height: 1.12,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          label: 'Know your entry. Know your exit.',
          excludeSemantics: true,
          child: Text.rich(
            TextSpan(
              style: title,
              children: [
                const TextSpan(text: 'Know your entry.\nKnow your '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: CustomPaint(
                    painter: _BrushStroke(t.notch),
                    child: Text('exit.', style: title.copyWith(color: t.highlightText)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s21),
        Text(
          'Get stock recommendations with buy prices and profit targets. '
          'Follow the results week by week.',
          style: AppTypo.reading(t, color: t.foregroundMuted),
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

  final String section;
  final String title;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(section.toUpperCase(), style: AppTypo.label(t, color: t.accentInk)),
          const SizedBox(height: AppSpace.s8),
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
  const _Recommendations({required this.notifications, required this.onChanged});

  final bool notifications;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading('Stock recommendations', 'Three prices to watch.'),
        const SizedBox(height: AppSpace.s13),
        Text(
          'Read why the analyst picked a stock and see the plan for it.',
          style: AppTypo.reading(t, color: t.foregroundMuted),
        ),
        const SizedBox(height: AppSpace.s13),
        const _Price(AyreGlyph.entry, 'Entry', 'The suggested buy price.'),
        const SizedBox(height: AppSpace.s8),
        const _Price(AyreGlyph.target, 'Target', 'The price the analyst aims for.'),
        const SizedBox(height: AppSpace.s8),
        const _Price(AyreGlyph.shield, 'Stop loss', 'A planned exit to limit a loss.'),
        if (!kRaName.startsWith('[') && !kRaRegistrationNumber.startsWith('[')) ...[
          const SizedBox(height: AppSpace.s13),
          Text(
            '$kRaName · SEBI registration $kRaRegistrationNumber',
            style: AppTypo.meta(t),
          ),
        ],
        Divider(height: AppSpace.s26, color: t.hairline),
        MergeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => onChanged(!notifications),
            child: Row(
              children: [
                Expanded(
                  child: Text('New recommendation alerts', style: AppTypo.rowLabel(t)),
                ),
                const SizedBox(width: AppSpace.sm),
                AyreSwitch(value: notifications, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Price extends StatelessWidget {
  const _Price(this.glyph, this.label, this.description);

  final AyreGlyph glyph;
  final String label;
  final String description;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AyreIcon(glyph, color: t.accentInk),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: AppTypo.body(t, color: t.foregroundMuted),
              children: [
                TextSpan(text: '$label  ', style: AppTypo.rowLabel(t)),
                TextSpan(text: description),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WeeklyOverview extends StatelessWidget {
  const _WeeklyOverview();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final body = AppTypo.reading(t, color: t.foregroundMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading('Weekly overview', 'What happened next?'),
        const SizedBox(height: AppSpace.s13),
        Text(
          'Pick a week to see which stocks reached their targets and which '
          'hit their stop losses. Check the gain or loss per share for each one.',
          style: body,
        ),
        const SizedBox(height: AppSpace.s21),
        Row(
          children: [
            AyreIcon(AyreGlyph.report, color: t.accentInk),
            const SizedBox(width: AppSpace.s8),
            Expanded(
              child: Text(
                'Weekly reports are free with your account.',
                style: AppTypo.rowLabel(t, color: t.accentInk),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.s13),
        Text(
          'Past results are not an indication of future performance.',
          style: AppTypo.meta(t),
        ),
      ],
    );
  }
}
