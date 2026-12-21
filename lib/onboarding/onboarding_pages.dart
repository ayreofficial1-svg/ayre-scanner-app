import 'package:flutter/material.dart';

import '../legal/legal_config.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_logo.dart';
import '../widgets/ayre_masthead.dart';
import 'onboarding_art.dart';
import 'onboarding_examples.dart';
import 'onboarding_start.dart';

const _chapters = [
  (
    section: 'Stock research',
    title: 'Why this stock?',
    body: 'See why a registered research analyst picked a stock, '
        'what price they’d consider and where the risks are.',
    action: 'Explore a sample idea',
    icon: AyreGlyph.search,
    note: '$kRaName · SEBI registration $kRaRegistrationNumber',
  ),
  (
    section: 'Weekly reports',
    title: 'What happened next?',
    body: 'Follow past recommendations from start to finish. Each free '
        'weekly report shows the gains and the losses side by side.',
    action: 'See two sample results',
    icon: AyreGlyph.report,
    note: 'Past results are not an indication of future performance.',
  ),
  (
    section: 'Learn for free',
    title: 'Start with one share.',
    body: 'What do you own when you buy a share? Try a short lesson, '
        'play with the numbers or look up a word as you go.',
    action: 'Try a quick question',
    icon: AyreGlyph.learn,
    note: '',
  ),
];

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.index,
    required this.total,
    required this.active,
    required this.notifications,
    required this.onNotificationsChanged,
    required this.onBack,
    required this.onSkip,
    required this.onSignIn,
    this.footer,
  });

  final int index;
  final int total;
  final bool active;
  final bool notifications;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onBack;
  final VoidCallback onSkip;
  final VoidCallback onSignIn;
  final Widget? footer;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  late final _reveal = AnimationController(
    vsync: this,
    duration: AppMotion.rangeDraw,
  );
  late final _rise = Tween<Offset>(
    begin: const Offset(0, .035),
    end: Offset.zero,
  ).animate(_reveal.drive(CurveTween(curve: AppMotion.ease)));
  late final _opacity = Tween<double>(
    begin: .65,
    end: 1,
  ).animate(_reveal.drive(CurveTween(curve: const Interval(0, .7))));
  bool _reduced = false;
  bool get _last => widget.index == _chapters.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced) {
      _reveal.value = 1;
    } else if (widget.active && _reveal.isDismissed) {
      _reveal.forward();
    }
  }

  @override
  void didUpdateWidget(OnboardingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A reversed drag can bring an already visible page back into focus.
    // Don't reset its illustration half way through that gesture.
    if (widget.active && !oldWidget.active && !_reduced && _reveal.isDismissed) {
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
    final media = MediaQuery.of(context);
    final gutter = AppSpace.gutterOf(context);
    final artHeight = (media.size.height * .30)
        .clamp(128.0, media.size.width < 360 ? 208.0 : 288.0)
        .toDouble();
    return SingleChildScrollView(
      primary: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _mast(context, artHeight),
          SafeArea(
            top: false,
            bottom: false,
            child: ContentWidth(
              maxWidth: 512,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  _last ? AppSpace.xs : AppSpace.s21,
                  gutter,
                  AppSpace.s21,
                ),
                child: SlideTransition(
                  position: _rise,
                  child: FadeTransition(
                    opacity: _opacity,
                    child: _last
                        ? OnboardingBenefits(
                            notifications: widget.notifications,
                            onChanged: widget.onNotificationsChanged,
                          )
                        : _Story(index: widget.index, active: widget.active),
                  ),
                ),
              ),
            ),
          ),
          ?widget.footer,
        ],
      ),
    );
  }

  Widget _mast(BuildContext context, double artHeight) {
    final t = context.tokens;
    final gutter = AppSpace.gutterOf(context);
    final ink = t.mast.ink;
    final replay = widget.total == _chapters.length;
    final largeSignIn = _last &&
        Theme.of(context).brightness == Brightness.dark &&
        MediaQuery.textScalerOf(context).scale(15) > 20;
    final bar = Row(
      children: [
        if (widget.index > 0)
          MastIconButton(
            onTap: widget.onBack,
            semanticLabel: 'Back',
            child: AyreIcon(AyreGlyph.back, color: ink, size: 20),
          ),
        if (_last)
          Expanded(
            flex: largeSignIn ? 1 : 2,
            child: AyreText(
              '${widget.index + 1} of ${widget.total}',
              textAlign: TextAlign.center,
              style: AppTypo.meta(t, color: t.mast.muted),
            ),
          )
        else
          Expanded(
            flex: 2,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: LogoMark(placement: LogoPlacement.auth, color: ink),
            ),
          ),
        const SizedBox(width: AppSpace.xs),
        Flexible(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: _last ? widget.onSignIn : widget.onSkip,
              style: TextButton.styleFrom(
                minimumSize: const Size.square(AppSpace.minTarget),
                foregroundColor: ink,
                overlayColor: ink,
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
              ),
              child: Text(_last ? 'Sign in' : replay ? 'Close' : 'Skip'),
            ),
          ),
        ),
      ],
    );

    return Stack(
      children: [
        // Preserve the mast's own status-bar contrast, diagonal and watermark.
        const Positioned.fill(
          child: AyreMasthead(
            height: 0,
            padding: EdgeInsets.zero,
            contentBottomClearance: 0,
          ),
        ),
        SafeArea(
          bottom: false,
          child: ContentWidth(
            maxWidth: 512,
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, AppSpace.s8, gutter, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  bar,
                  if (_last) ...[
                    const SizedBox(height: AppSpace.xs),
                    Semantics(
                      header: true,
                      liveRegion: widget.active,
                      child: Text(
                        'Choose how to start',
                        style: AppTypo.pageTitle(t, color: ink)
                            .copyWith(fontSize: 30, height: 1.12),
                      ),
                    ),
                    const SizedBox(height: AppShape.mastDiagonal + AppSpace.xs),
                  ] else ...[
                    SizedBox(
                      height: artHeight,
                      child: ExcludeSemantics(
                        child: OnboardingArt(index: widget.index, reveal: _reveal),
                      ),
                    ),
                    const SizedBox(height: AppSpace.s34),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Story extends StatelessWidget {
  const _Story({required this.index, required this.active});

  final int index;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final chapter = _chapters[index];
    final t = context.tokens;
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              height: AppShape.notchHeight,
              width: AppShape.notchWidth,
              decoration: BoxDecoration(
                color: t.notch,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
            const SizedBox(width: AppSpace.s8),
            Expanded(
              child: Text(
                chapter.section,
                style: AppTypo.bodyStrong(t, color: t.accentInk),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Semantics(
          header: true,
          liveRegion: active,
          child: Text(
            chapter.title,
            style: AppTypo.pageTitle(t).copyWith(
              fontSize: narrow ? 32 : 38,
              height: 1.1,
              letterSpacing: -.9,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s13),
        AyreText(
          chapter.body,
          style: AppTypo.reading(t, color: t.foregroundMuted)
              .copyWith(fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: AppSpace.s21),
        Material(
          color: t.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppShape.field,
            side: BorderSide(color: t.hairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => showOnboardingExample(context, index),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.md),
              child: Row(
                children: [
                  AyreIcon(chapter.icon, color: t.accentInk, size: 20),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(child: Text(chapter.action, style: AppTypo.rowLabel(t))),
                  const SizedBox(width: AppSpace.xs),
                  AyreIcon(AyreGlyph.forward, color: t.accentInk, size: 18),
                ],
              ),
            ),
          ),
        ),
        if (chapter.note.isNotEmpty) ...[
          const SizedBox(height: AppSpace.s13),
          AyreText(chapter.note, style: AppTypo.meta(t)),
        ],
      ],
    );
  }
}
