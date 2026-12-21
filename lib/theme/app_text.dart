import 'package:flutter/material.dart';

/// Apply the preference after the platform's (possibly nonlinear) scaling.
/// Text and figures share the same three steps. Only prose gets the 5% lift.
enum AppTextSize {
  compact(label: 'Small', figureScale: 0.80),
  standard(label: 'Default', figureScale: 0.90),
  large(label: 'Large', figureScale: 1.00);

  const AppTextSize({required this.label, required this.figureScale});

  final String label;
  final double figureScale;
  double get scale => figureScale * 1.05;
}

class AppTextScaler extends TextScaler {
  const AppTextScaler(this.platform, this.preference) : _figuresOnly = false;
  const AppTextScaler._figures(this.platform, this.preference)
    : _figuresOnly = true;

  final TextScaler platform;
  final AppTextSize preference;
  final bool _figuresOnly;

  @override
  double scale(double fontSize) => platform.scale(fontSize) *
      (_figuresOnly ? preference.figureScale : preference.scale);

  @override
  double get textScaleFactor => scale(14) / 14;

  @override
  bool operator ==(Object other) =>
      other is AppTextScaler &&
      platform == other.platform &&
      preference == other.preference &&
      _figuresOnly == other._figuresOnly;

  @override
  int get hashCode => Object.hash(platform, preference, _figuresOnly);

  static TextScaler figuresOf(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return scaler is AppTextScaler ? scaler.figures : scaler;
  }

  TextScaler get figures => _figuresOnly
      ? this
      : AppTextScaler._figures(platform, preference);
}

/// Resolve the two sizes once for a paragraph. The same spans are used by
/// TextPainter for layout, by selectable documents and by inline lesson links.
class InlineSizes {
  InlineSizes(TextScaler scale, double size)
    : prose = scale.scale(size),
      figure = scale is AppTextScaler
          ? scale.figures.scale(size)
          : scale.scale(size);

  final double prose;
  final double figure;

  // Keep signs, currency symbols and separators with their digits.
  static final _amount = RegExp(
    r'(?:[↑↓]\s*)?[+−-]?[₹$€£]?\p{Nd}+(?:[.,:/–-]\p{Nd}+)*%?',
    unicode: true,
  );

  TextSpan span(String text, {TextStyle? style}) {
    final parts = <TextSpan>[];
    var start = 0;
    for (final match in _amount.allMatches(text)) {
      if (start < match.start) {
        parts.add(TextSpan(text: text.substring(start, match.start)));
      }
      parts.add(TextSpan(
        text: match[0],
        style: TextStyle(fontSize: figure),
      ));
      start = match.end;
    }
    if (start < text.length) parts.add(TextSpan(text: text.substring(start)));
    return TextSpan(
      style: (style ?? const TextStyle()).copyWith(fontSize: prose),
      children: parts,
    );
  }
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

  static final _digits = RegExp(r'\p{Nd}', unicode: true);

  /// A string containing only a numeric value uses the figure scaler for
  /// the entire run, including symbols, spaces and punctuation.
  static final _words = RegExp(r'\p{L}', unicode: true);

  static ({TextScaler scaler, TextSpan span}) layout(
    String text,
    TextStyle style,
    TextScaler scaler,
  ) {
    if (scaler is AppTextScaler && !scaler._figuresOnly && _digits.hasMatch(text)) {
      if (!_words.hasMatch(text)) {
        return (scaler: scaler.figures, span: TextSpan(text: text, style: style));
      }
      final sizes = InlineSizes(scaler, style.fontSize ?? 14);
      // Both sizes already include the OS adjustment and the chosen step.
      return (scaler: TextScaler.noScaling, span: sizes.span(text, style: style));
    }
    return (scaler: scaler, span: TextSpan(text: text, style: style));
  }

  @override
  Widget build(BuildContext context) {
    final defaults = DefaultTextStyle.of(context).style;
    final run = layout(
      data,
      defaults.merge(style),
      MediaQuery.textScalerOf(context),
    );
    // Apply the base style on Text so platform bold text still takes
    // precedence. Only the numeric children override its font size.
    if (!selectable && run.span.children == null) {
      return Text(
        data,
        style: style,
        textScaler: run.scaler,
        textAlign: textAlign,
        textDirection: textDirection,
        softWrap: softWrap,
        maxLines: maxLines,
        overflow: overflow,
        semanticsLabel: semanticsLabel,
      );
    }
    final content = TextSpan(text: run.span.text, children: run.span.children);
    if (selectable) {
      return SelectableText.rich(
        content,
        style: run.span.style,
        textScaler: run.scaler,
        textAlign: textAlign,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
      );
    }
    return Text.rich(
      content,
      style: run.span.style,
      textScaler: run.scaler,
      textAlign: textAlign,
      textDirection: textDirection,
      softWrap: softWrap,
      maxLines: maxLines,
      overflow: overflow,
      semanticsLabel: semanticsLabel,
    );
  }
}
