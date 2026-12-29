import 'package:flutter/material.dart';

import 'package:ayre_scanner/data/market/stock_logo_service.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Shows the bundled logo for [symbol] in a rounded square. Initials appear
/// while [StockLogoService] reads the manifest and if the logo is unavailable.
class AyreInstrumentTile extends StatefulWidget {
  const AyreInstrumentTile({
    super.key,
    required this.symbol,
    this.size = defaultSize,
    this.name,
  });

  /// The tile's default edge length. Public so a list can size its divider
  /// indent from the same number (`RowGroup.indent`).
  static const double defaultSize = AppShape.iconTileSize;

  final String symbol;
  final double size;

  /// Optional company name. Logo matching uses only the trading symbol.
  final String? name;

  /// Up to two letters/digits of [symbol], upper-cased: `RELIANCE` → `RE`,
  /// `M&M` → `MM`. Falls back to an em dash when nothing usable remains, so the
  /// tile is never blank.
  static String monogram(String symbol) {
    final cleaned = symbol.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    if (cleaned.isEmpty) return '—';
    final take = cleaned.length < 2 ? cleaned.length : 2;
    return cleaned.substring(0, take).toUpperCase();
  }

  @override
  State<AyreInstrumentTile> createState() => _AyreInstrumentTileState();
}

class _AyreInstrumentTileState extends State<AyreInstrumentTile> {
  /// The bundled path, null while loading, or empty for the monogram.
  String? _logoUrl;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant AyreInstrumentTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.symbol != widget.symbol) _load();
  }

  void _load() {
    _logoUrl = StockLogoService.peek(widget.symbol);
    if (_logoUrl != null) return;
    final requestedFor = _key;
    StockLogoService.resolve(widget.symbol, name: widget.name).then((url) {
      if (!mounted || _key != requestedFor) return;
      if (url.isNotEmpty) setState(() => _logoUrl = url);
    });
  }

  String get _key => widget.symbol.trim().toUpperCase();

  void _onLoadFailed(String failedPath) {
    if (!mounted || _logoUrl != failedPath) return;
    StockLogoService.reportBroken(widget.symbol);
    setState(() => _logoUrl = '');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final size = widget.size;
    final logoUrl = _logoUrl;
    final showLogo = logoUrl != null && logoUrl.isNotEmpty;

    // Decorative: the ticker is spelled out in text beside the tile, so a
    // screen reader gains nothing from hearing the monogram/logo as well.
    if (!showLogo) {
      return ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: t.isDark ? t.surfaceOverlay : t.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadius.iconTile),
          ),
          child: _Monogram(symbol: widget.symbol, size: size, t: t),
        ),
      );
    }

    // Keep the original full-bleed crop. In dark mode, cap white backdrops at
    // ivory, print transparent white marks in dark ink, and reverse the opaque
    // black-and-white mark. A backing alone only affects transparent pixels.
    final lightArtwork = StockLogoService.needsDarkPlate(widget.symbol);
    final plate = lightArtwork && !t.isDark ? t.mast.fill : t.homeAvatarFill;
    final (Color? tint, BlendMode? blend) = switch (t.isDark) {
      false => (null, null),
      true when lightArtwork => (t.surface, BlendMode.srcIn),
      true when StockLogoService.isWhiteOnBlack(widget.symbol) => (
        t.textPrimary,
        BlendMode.difference,
      ),
      true => (t.textPrimary, BlendMode.darken),
    };
    final radius = BorderRadius.circular(AppRadius.iconTile);
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            // Hairline edge so a white logo plate doesn't dissolve into a
            // light card, and so every logo shares one outline.
            border: Border.all(color: t.hairline),
          ),
          child: ClipRRect(
            // Clip to the shared control radius so the artwork meets
            // the hairline with no gap.
            borderRadius: radius,
            child: Container(
              color: plate,
              padding: t.isDark && lightArtwork
                  ? EdgeInsets.all(size * 0.05)
                  : EdgeInsets.zero,
              child: Image.asset(
                logoUrl,
                key: ValueKey(logoUrl),
                color: tint,
                colorBlendMode: blend,
                cacheWidth: size > 0
                    ? (size * MediaQuery.devicePixelRatioOf(context)).ceil()
                    : null,
                width: double.infinity,
                height: double.infinity,
                // Aspect ratio is always preserved. For the square artwork
                // shipped today `contain` fills the frame exactly; a future
                // wide or tall logo is letterboxed on the plate instead of
                // being stretched or cropped.
                fit: BoxFit.contain,
                alignment: Alignment.center,
                filterQuality: FilterQuality.medium,
                isAntiAlias: true,
                // A bundled logo that somehow fails to decode reports
                // itself broken and this build falls through to the
                // monogram on the next frame — never a broken-image icon.
                errorBuilder: (_, _, _) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _onLoadFailed(logoUrl);
                  });
                  return ColoredBox(
                    color: t.isDark ? t.surfaceOverlay : t.surfaceRaised,
                    child: Center(
                      child: _Monogram(symbol: widget.symbol, size: size, t: t),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Monogram extends StatelessWidget {
  const _Monogram({required this.symbol, required this.size, required this.t});

  final String symbol;
  final double size;
  final AppThemeTokens t;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(size * 0.12),
      // Scales down rather than overflowing the tile at large accessibility
      // text sizes.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          AyreInstrumentTile.monogram(symbol),
          textScaler: AppTextScaler.figuresOf(context),
          style: AppTypo.ui(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: t.textPrimary,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
