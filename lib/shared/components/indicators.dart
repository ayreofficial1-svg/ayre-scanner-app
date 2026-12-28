import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

// ─── Signal strength ───────────────────────────────────────────────────────

/// Filled/unfilled bars — deliberately not a dial. Heights step at the Spec's
/// own 40/55/70/85/100% band (§11.6) rather than the previous formula-derived
/// curve — with the default `of: 4` this plan inherited from v3, the last
/// four of those five steps are used (55/70/85/100%) so the tallest bar still
/// reads as "full". Retinted to the caller's direction color (gain/loss) by
/// default via [color]; falls back to the brand accent only when no direction
/// applies.
class SignalStrength extends StatelessWidget {
  const SignalStrength({
    super.key,
    required this.level,
    this.of = 4,
    this.color,
    this.height = 14,
  });

  /// 0..[of]
  final int level;
  final int of;
  final Color? color;
  final double height;

  /// The Spec's exact bar-height percentages (§11.6), tallest last.
  static const List<double> _heightSteps = [0.40, 0.55, 0.70, 0.85, 1.00];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tone = color ?? t.accentInk;
    // Sample the last `of` steps of the Spec's 5-step band so a smaller bar
    // count still ends on "full height" rather than re-deriving a new curve.
    final steps = _heightSteps.sublist(
      (_heightSteps.length - of).clamp(0, _heightSteps.length),
    );
    return Semantics(
      label: 'Recommendation strength $level of $of',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < of; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Container(
              width: 3,
              height: height * (i < steps.length ? steps[i] : 1.0),
              decoration: BoxDecoration(
                color: i < level ? tone : Color.lerp(t.hairline, t.fieldBorder, .42),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A thin progress rule using the same colour as the progress ring.
class ProgressRule extends StatelessWidget {
  const ProgressRule({
    super.key,
    required this.value,
    this.height = 3,
    this.color,
  });

  /// 0..1
  final double value;
  final double height;

  /// Optional custom progress ink.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: t.surfaceRaised,
        valueColor: AlwaysStoppedAnimation(color ?? t.progress),
      ),
    );
  }
}
