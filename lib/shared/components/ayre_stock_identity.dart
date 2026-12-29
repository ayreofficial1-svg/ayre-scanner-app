import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/components/ayre_instrument_tile.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';

/// Home and Reports share the same company-first heading. The original
/// symbol remains the logo key, even when a company has a shorter title.
class AyreStockIdentity extends StatelessWidget {
  const AyreStockIdentity({
    super.key,
    required this.symbol,
    required this.name,
    required this.titleStyle,
    required this.subtitleStyle,
    required this.logoGap,
    this.logoSize = AyreInstrumentTile.defaultSize,
    this.sample = false,
    this.fallbackSubtitle,
  });

  final String symbol;
  final String? name;
  final TextStyle titleStyle;
  final TextStyle subtitleStyle;
  final double logoSize;
  final double logoGap;
  final bool sample;
  final String? fallbackSubtitle;

  static final _spaces = RegExp(r'\s+');
  static final _limited = RegExp(r'\s+(limited|ltd\.?)$', caseSensitive: false);

  /// Leave room for the distinguishing part of a name. A short legal suffix
  /// fits in "Infosys Ltd" but adds little to "Tata Consultancy Services".
  static String compactName(String name) {
    final label = name
        .trim()
        .replaceAll(_spaces, ' ')
        .replaceFirst(_limited, ' Ltd');
    if (label.endsWith(' Ltd') &&
        (label.length > 21 || label.split(' ').length > 3)) {
      return label.substring(0, label.length - 4);
    }
    return label;
  }

  String get _symbol => symbol.trim().toUpperCase();
  bool get hasCompany =>
      name?.trim().isNotEmpty == true && name!.trim().toUpperCase() != _symbol;
  String get _title => hasCompany ? compactName(name!) : _symbol;
  String? get _subtitle =>
      hasCompany ? (sample ? _symbol : 'NSE: $_symbol') : fallbackSubtitle;

  /// Let badges and return figures move down before they squeeze the ticker.
  double minimumWidth(BuildContext context) {
    final subtitle = _subtitle;
    final titleWidth = hasCompany
        ? widestWordWidth(context, _title, titleStyle)
        : singleLineTextWidth(context, _title, titleStyle);
    return logoSize +
        logoGap +
        math.max(
          titleWidth,
          subtitle == null
              ? 0.0
              : singleLineTextWidth(context, subtitle, subtitleStyle),
        );
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = _subtitle;
    return Row(
      children: [
        AyreInstrumentTile(symbol: symbol, name: name, size: logoSize),
        SizedBox(width: logoGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _title,
                style: titleStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                semanticsLabel: hasCompany ? name : null,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle, style: subtitleStyle),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
