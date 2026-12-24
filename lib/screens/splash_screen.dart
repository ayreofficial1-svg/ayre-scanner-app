import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_logo.dart';
import '../widgets/responsive.dart';

const _tagline = 'Market research and recommendations.';

TextStyle _taglineStyle(AppThemeTokens t) => AppTypo.ui(
  fontSize: 13,
  fontWeight: FontWeight.w600,
  color: t.foregroundMuted,
);

/// The splash screen: the approved lockup centred on the page canvas with the
/// tagline beneath it and a short decorative track near the bottom.
///
/// Keep the mark visible for the whole startup. The gate can replace this
/// screen as soon as the account is ready, even midway through the sweep.
class AyreSplashScreen extends StatelessWidget {
  const AyreSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.background,
      body: Semantics(
        label: 'Starting Investee',
        excludeSemantics: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gutter = AppSpace.gutterOf(context);
            final bottomInset = MediaQuery.paddingOf(context).bottom;
            final taglineHeight = measureText(
              context,
              _tagline,
              _taglineStyle(t),
              maxWidth: (constraints.maxWidth - 2 * gutter).clamp(
                0.0,
                constraints.maxWidth,
              ),
            ).height;
            final markHeight =
                const LogoMark(placement: LogoPlacement.splash).size.height +
                AppSpace.s21 +
                taglineHeight;
            final spaceBelow = (constraints.maxHeight - markHeight) / 2;
            final trackBottom =
                bottomInset +
                (spaceBelow >= bottomInset + AppSpace.s89 + AppSpace.s13
                    ? AppSpace.s89
                    : AppSpace.s13);
            return Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: gutter),
                    clipBehavior: Clip.none,
                    child: const _SplashMark(),
                  ),
                ),
                if (spaceBelow >= trackBottom + AppSpace.s13)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: trackBottom,
                    child: const Center(child: _SplashTrack()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SplashMark extends StatelessWidget {
  const _SplashMark();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LogoMark(placement: LogoPlacement.splash),
        const SizedBox(height: AppSpace.s21),
        Text(_tagline, textAlign: TextAlign.center, style: _taglineStyle(t)),
      ],
    );
  }
}

/// Only the 21×4 saffron segment moves. Its track and the logo stay laid out.
class _SplashTrack extends StatelessWidget {
  const _SplashTrack();

  static const double _width = 55;
  static const double _segment = 21;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final segment = SizedBox(
      width: _segment,
      height: 4,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.highlight,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );

    return RepaintBoundary(
      child: Container(
        width: _width,
        height: 4,
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: t.splashTrack,
          borderRadius: BorderRadius.circular(2),
        ),
        child: MediaQuery.disableAnimationsOf(context)
            ? segment
            : TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 720),
                curve: AppMotion.easeInOut,
                tween: Tween(begin: 0, end: _width - _segment),
                child: segment,
                builder: (context, dx, child) => Transform.translate(
                  offset: Offset(
                    Directionality.of(context) == TextDirection.ltr ? dx : -dx,
                    0,
                  ),
                  child: child,
                ),
              ),
      ),
    );
  }
}
