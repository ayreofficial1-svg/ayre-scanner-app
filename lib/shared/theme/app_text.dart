import 'package:flutter/material.dart';

/// Apply one preference to prose and figures after platform scaling.
enum AppTextSize {
  compact(label: 'Small', scale: 0.90),
  standard(label: 'Default', scale: 1.00),
  large(label: 'Large', scale: 1.10);

  const AppTextSize({required this.label, required this.scale});
  final String label;
  final double scale;
  double get figureScale => scale;
}

class AppTextScaler extends TextScaler {
  const AppTextScaler(this.platform, this.preference, {this.viewportScale = 1});

  // Match the 390 logical-pixel type scale across narrow and wide phones.
  // Use the short side so rotating doesn't change type. Bound only this
  // optical adjustment, never the user's accessibility enlargement.
  factory AppTextScaler.forWindow(MediaQueryData media, AppTextSize preference) {
    final relativeWidth = media.size.shortestSide / 390;
    return AppTextScaler(
      media.textScaler,
      preference,
      viewportScale: relativeWidth.clamp(.96, 1.04).toDouble(),
    );
  }

  final TextScaler platform;
  final AppTextSize preference;
  final double viewportScale;

  @override
  double scale(double fontSize) =>
      platform.scale(fontSize * viewportScale) * preference.scale;

  @override
  double get textScaleFactor => scale(14) / 14;

  @override
  bool operator ==(Object other) =>
      other is AppTextScaler &&
      platform == other.platform &&
      preference == other.preference &&
      viewportScale == other.viewportScale;

  @override
  int get hashCode => Object.hash(platform, preference, viewportScale);

  static TextScaler figuresOf(BuildContext context) =>
      MediaQuery.textScalerOf(context);
  TextScaler get figures => this;
}

// Keep prices and short units together without making whole sentences unbreakable.
final _amountGap = RegExp(
  r'([₹$€£↑↓+−-]) +(?=[+−-]?[₹$€£]?\d)|(\d) +(?=(?:%|bps\b|kg\b|km\b|lakh\b|crore\b))',
);
final _perShare = RegExp(r'\bper share\b');
String _joinAmounts(String text) {
  // Both replacements require a literal space. Most prices, chart labels
  // and short controls can use the original string directly.
  if (!text.contains(' ')) return text;
  return text
      .replaceAllMapped(_amountGap, (match) => '${match[1] ?? match[2]!}\u00a0')
      .replaceAll(_perShare, 'per\u00a0share');
}

/// Inline glossary links share one pre-scaled size with the surrounding text.
class InlineSizes {
  InlineSizes(TextScaler scale, double size) : prose = scale.scale(size);

  final double prose;
  double get figure => prose;

  TextSpan span(String text, {TextStyle? style}) => TextSpan(
    text: _joinAmounts(text),
    style: (style ?? const TextStyle()).copyWith(fontSize: prose),
  );
}

/// Use for labels or reading material that may contain quantities. Ordinary
/// labels and standalone figures keep Flutter's native single-style Text.
class AyreText extends StatelessWidget {
  const AyreText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.maxLines,
    this.overflow,
    this.semanticsLabel,
    this.softWrap,
    this.selectable = false,
  });

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final int? maxLines;
  final TextOverflow? overflow;
  final String? semanticsLabel;
  final bool? softWrap;
  final bool selectable;

  static ({TextScaler scaler, TextSpan span}) layout(
    String text,
    TextStyle style,
    TextScaler scaler,
  ) => (scaler: scaler, span: TextSpan(text: _joinAmounts(text), style: style));

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    if (!selectable) {
      // Text merges its own defaults. Avoid creating a second merged style
      // and an intermediate TextSpan for every label in a scrolling row.
      return Text(
        _joinAmounts(data),
        style: style,
        textScaler: scaler,
        textAlign: textAlign,
        textDirection: textDirection,
        softWrap: softWrap,
        maxLines: maxLines,
        overflow: overflow,
        semanticsLabel: semanticsLabel,
      );
    }
    final defaults = DefaultTextStyle.of(context).style;
    final run = layout(data, defaults.merge(style), scaler);
    return SelectableText(
      run.span.text!,
      style: run.span.style,
      textScaler: run.scaler,
      textAlign: textAlign,
      textDirection: textDirection,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
    );
  }
}
