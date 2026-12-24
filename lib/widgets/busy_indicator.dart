import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'ayre_icons.dart';

/// An indeterminate wait. Keep the announcement and footprint even when
/// movement is disabled, without reporting a made-up percentage.
class AyreBusyIndicator extends StatelessWidget {
  const AyreBusyIndicator({
    super.key,
    this.semanticsLabel = 'Loading',
    this.color,
    this.size = 32,
    this.strokeWidth = 3,
  }) : _linear = false,
       backgroundColor = null;

  const AyreBusyIndicator.linear({
    super.key,
    this.semanticsLabel = 'Loading',
    this.color,
    this.backgroundColor,
    double height = 3,
  }) : _linear = true,
       size = height,
       strokeWidth = 0;

  final bool _linear;
  final String semanticsLabel;
  final Color? color;
  final Color? backgroundColor;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final ink = color ?? context.tokens.progress;
    final track = backgroundColor ?? context.tokens.surfaceRaised;
    final Widget indicator;
    if (_linear) {
      indicator = SizedBox(
        width: double.infinity,
        height: size,
        child: still
            ? ColoredBox(
                color: track,
                child: Center(
                  child: SizedBox(
                    width: 21,
                    height: size,
                    child: ColoredBox(color: ink),
                  ),
                ),
              )
            : LinearProgressIndicator(
                color: ink,
                backgroundColor: track,
                minHeight: size,
              ),
      );
    } else {
      indicator = SizedBox.square(
        dimension: size,
        child: still
            ? AyreIcon(AyreGlyph.delayed, size: size, color: ink)
            : CircularProgressIndicator(color: ink, strokeWidth: strokeWidth),
      );
    }
    return Semantics(
      label: semanticsLabel,
      liveRegion: true,
      excludeSemantics: true,
      child: still ? indicator : RepaintBoundary(child: indicator),
    );
  }
}
