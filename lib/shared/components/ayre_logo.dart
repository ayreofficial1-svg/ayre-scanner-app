import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Where the brand lockup is being used. Each placement has one fixed visible
/// size (at the 390 reference), so the logo never appears at an ad-hoc
/// dimension invented per screen.
enum LogoPlacement {
  /// Splash: ~208×52 visible lockup.
  splash,

  /// Auth / onboarding header: 96×24.
  auth,

  /// Top-level headers: 104×26.
  header,

  /// Home mast: 104×26.
  home,
}

/// Transparent Investee artwork with spacing before the wordmark.
class LogoGlyph extends StatelessWidget {
  const LogoGlyph({super.key, required this.height, this.wordmarkGap, this.ink});

  /// Rendered height of the square image.
  final double height;
  final double? wordmarkGap;
  final Color? ink;

  static const String assetPathDark = 'assets/brand/ayre_logo.png';
  static const String assetPathLight = 'assets/brand/ayre_logo_light.png';

  @override
  Widget build(BuildContext context) {
    // The light theme also places a light wordmark on its deep-green mast.
    final color = ink ?? context.tokens.textPrimary;
    final onDark = color.computeLuminance() > 0.4;
    final assetPath = onDark ? assetPathDark : assetPathLight;
    return Padding(
      padding: EdgeInsetsDirectional.only(end: wordmarkGap ?? height * 0.3),
      child: Image.asset(
        assetPath,
        gaplessPlayback: true,
        width: height,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        cacheWidth: (height * MediaQuery.devicePixelRatioOf(context)).round(),
        excludeFromSemantics: true,
        frameBuilder: (_, image, frame, _) => frame == null
            ? _instantMark(height, onDark)
            : image,
        errorBuilder: (context, _, _) => ExcludeSemantics(
          child: SizedBox.square(
            dimension: height,
            child: Center(
              child: Text(
                'in',
                style: AppTypo.display(
                  fontSize: height * 0.6,
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Use the same contours and transparent margins as the two 2048px brand
// assets. The first frame can draw the mark before any image is decoded.
Widget _instantMark(double edge, bool onDark) => CustomPaint(
  size: Size.square(edge),
  painter: _LaunchMarkPainter(onDark),
);

class _LaunchMarkPainter extends CustomPainter {
  const _LaunchMarkPainter(this.onDark);

  final bool onDark;

  static final _dot = Path()
    ..moveTo(204, 428)
    ..lineTo(583, 428)
    ..lineTo(583, 617)
    ..lineTo(204, 701)
    ..close();
  static final _letters = Path()
    ..moveTo(204, 786)
    ..lineTo(583, 701)
    ..lineTo(583, 1626)
    ..lineTo(204, 1626)
    ..close()
    ..moveTo(706, 677)
    ..lineTo(1844, 422)
    ..lineTo(1844, 1626)
    ..lineTo(1465, 1626)
    ..lineTo(1465, 928)
    ..lineTo(1085, 1013)
    ..lineTo(1085, 1626)
    ..lineTo(706, 1626)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = onDark ? const Color(0xFFF7F5EF) : const Color(0xFF0F3D2E);
    canvas.save();
    canvas.scale(size.width / 2048, size.height / 2048);
    canvas.drawPath(_dot, Paint()..color = const Color(0xFFFF9933));
    canvas.drawPath(_letters, Paint()..color = ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LaunchMarkPainter old) => old.onDark != onDark;
}

/// The Investee brand lockup: approved mark + Manrope 800 `investee`
/// wordmark, laid out at the placement's fixed visible size. Sized with a
/// scale-down fit so the text is never clipped, and independent of the OS /
/// in-app text scale (a logo does not reflow with reading size).
class LogoMark extends StatelessWidget {
  const LogoMark({
    super.key,
    this.placement = LogoPlacement.header,
    this.color,
  });

  final LogoPlacement placement;

  /// Wordmark colour; defaults to the primary ink.
  final Color? color;

  static const String assetPathDark = LogoGlyph.assetPathDark;
  static const String assetPathLight = LogoGlyph.assetPathLight;

  /// Visible lockup size for each placement.
  Size get size => switch (placement) {
    LogoPlacement.splash => const Size(208, 52),
    LogoPlacement.auth => const Size(96, 24),
    LogoPlacement.header => const Size(104, 26),
    LogoPlacement.home => const Size(104, 26),
  };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final s = size;
    final h = s.height;
    final isSplash = placement == LogoPlacement.splash;
    return Semantics(
      label: 'Investee',
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(
          width: s.width,
          height: h,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: isSplash ? Alignment.center : Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (isSplash) ...[
                  _instantMark(h, (color ?? t.textPrimary).computeLuminance() > .4),
                  const SizedBox(width: AppSpace.s8),
                ] else
                  LogoGlyph(height: h, ink: color),
                Text(
                  'investee',
                  textScaler: TextScaler.noScaling,
                  softWrap: false,
                  style: AppTypo.display(
                    fontSize: h * 0.64,
                    color: color ?? t.textPrimary,
                    height: 1.0,
                    letterSpacing: -h * 0.02,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The wordmark alone, for places where the full lockup would be too heavy —
/// a header beside live content, for instance. Manrope 800.
class LogoWordmark extends StatelessWidget {
  const LogoWordmark({super.key, this.fontSize = 19, this.color});

  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: 'Investee',
      child: ExcludeSemantics(
        child: Text(
          'investee',
          softWrap: false,
          style: AppTypo.display(
            fontSize: fontSize,
            color: color ?? t.textPrimary,
            height: 1.1,
            letterSpacing: -fontSize * 0.03,
          ),
        ),
      ),
    );
  }
}
