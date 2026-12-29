import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Looks up a ticker by filename in the asset manifest of the running build.
/// Add or remove files in `assets/logos/` and rebuild to refresh the list.
class StockLogoService {
  const StockLogoService._();

  static const _directory = 'assets/logos/';
  static const _formats = ['png', 'webp', 'jpg', 'jpeg'];
  static Map<String, String>? _paths;
  static Future<void>? _loading;
  static final _broken = <String>{};

  static String _key(String symbol) => symbol.trim().toUpperCase();

  /// Keep the actual asset path, including its case and ticker punctuation.
  /// Prefer PNG if a replacement and an older format are both bundled.
  @visibleForTesting
  static Map<String, String> indexLogos(Iterable<String> assets) {
    final paths = <String, String>{};
    for (final path in assets) {
      if (!path.startsWith(_directory)) continue;
      final file = path.substring(_directory.length);
      final dot = file.lastIndexOf('.');
      if (dot <= 0 || file.contains('/')) continue;
      final symbol = _key(file.substring(0, dot));
      final rank = _formats.indexOf(file.substring(dot + 1).toLowerCase());
      if (symbol.isEmpty || rank < 0) continue;

      final previous = paths[symbol];
      if (previous != null) {
        final extension = previous.substring(previous.lastIndexOf('.') + 1);
        if (_formats.indexOf(extension.toLowerCase()) <= rank) continue;
      }
      paths[symbol] = path;
    }
    return paths;
  }

  static Future<void> _loadManifest() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _paths = indexLogos(manifest.listAssets());
    } catch (error) {
      // A later tile can retry if loading the manifest failed.
      debugPrint('Could not read the stock logo manifest: $error');
    } finally {
      _loading = null;
    }
  }

  /// Null while discovery is pending, empty for a missing or broken logo.
  static String? peek(String symbol) {
    final key = _key(symbol);
    if (key.isEmpty || _broken.contains(key)) return '';
    final paths = _paths;
    return paths == null ? null : paths[key] ?? '';
  }

  /// Tiles on the first screen share a single manifest read.
  static Future<String> resolve(String symbol, {String? name}) async {
    final cached = peek(symbol);
    if (cached != null) return cached;
    await (_loading ??= _loadManifest());
    return peek(symbol) ?? '';
  }

  /// Stop retrying an asset that failed to decode for this app session.
  static void reportBroken(String symbol) => _broken.add(_key(symbol));

  /// Contrast overrides for white artwork on transparent backgrounds.
  /// These affect presentation only. Availability comes from the manifest.
  static const Set<String> _lightArtwork = {
    'ASTRAL',
    'AXISBANK',
    'EMBASSY',
    'INDHOTEL',
    'JSWCEMENT',
    'LEMONTREE',
    'TATASTEEL',
  };

  /// Whether [symbol]'s logo needs a dark plate behind it to stay legible.
  static bool needsDarkPlate(String symbol) =>
      _lightArtwork.contains(_key(symbol));

  /// This monochrome asset has a solid black background baked into the PNG.
  /// An ivory backing alone cannot change the colour of that tile.
  static bool isWhiteOnBlack(String symbol) => _key(symbol) == 'LGEINDIA';
}
