import 'dart:async';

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
class AyreSplashScreen extends StatefulWidget {
  const AyreSplashScreen({super.key, this.status = 'Starting sign-in…'});

  final String status;

  @override
  State<AyreSplashScreen> createState() => _AyreSplashScreenState();
}

class _AyreSplashScreenState extends State<AyreSplashScreen> {
  late final Timer _delay;
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    _delay = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _waiting = true);
    });
  }

  @override
  void dispose() {
    _delay.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.background,
      body: Semantics(
        label: _waiting ? widget.status : 'Starting Investee',
        liveRegion: _waiting,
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _SplashMark(),
                        if (_waiting) ...[
                          const SizedBox(height: AppSpace.s21),
                          const _SplashTrack(),
                          const SizedBox(height: AppSpace.s8),
                          Text(
                            widget.status,
                            textAlign: TextAlign.center,
                            style: AppTypo.hint(t),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (!_waiting && spaceBelow >= trackBottom + AppSpace.s13)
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

/// A continuous indeterminate sweep, or a single accent with reduced motion.
class _SplashTrack extends StatelessWidget {
  const _SplashTrack();

  static const double _width = 55;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return RepaintBoundary(
      child: SizedBox(
        width: _width,
        height: 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: MediaQuery.disableAnimationsOf(context)
              ? ColoredBox(color: t.highlight)
              : LinearProgressIndicator(
                  color: t.highlight,
                  backgroundColor: t.splashTrack,
                ),
        ),
      ),
    );
  }
}
