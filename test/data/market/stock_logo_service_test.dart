import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ayre_scanner/data/market/stock_logo_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('discovers new tickers and preserves the exact asset path', () {
    final paths = StockLogoService.indexLogos([
      'assets/logos/NewStock.PNG',
      'assets/logos/M&M.png',
      'assets/logos/BAJAJ-AUTO.png',
      'assets/logos/360ONE.png',
      'assets/logos/ABC.B.png',
      'assets/logos/other/NEW.png',
      'assets/logos/_missing.csv',
      'assets/logos/.png',
      'assets/brand/BRAND.png',
    ]);

    expect(paths, {
      'NEWSTOCK': 'assets/logos/NewStock.PNG',
      'M&M': 'assets/logos/M&M.png',
      'BAJAJ-AUTO': 'assets/logos/BAJAJ-AUTO.png',
      '360ONE': 'assets/logos/360ONE.png',
      'ABC.B': 'assets/logos/ABC.B.png',
    });
    expect(StockLogoService.indexLogos([]), isEmpty);
  });

  test('prefers PNG regardless of the order in the manifest', () {
    const files = [
      'assets/logos/ABC.webp',
      'assets/logos/ABC.png',
      'assets/logos/XYZ.jpg',
    ];
    for (final assets in [files, files.reversed]) {
      final paths = StockLogoService.indexLogos(assets);
      expect(paths['ABC'], 'assets/logos/ABC.png');
      expect(paths['XYZ'], 'assets/logos/XYZ.jpg');
    }
  });

  test(
    'resolves every bundled PNG and falls back for missing or broken files',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final png = RegExp(r'^assets/logos/[^/]+\.png$', caseSensitive: false);
      final logos = manifest.listAssets().where(png.hasMatch);
      final symbols = logos.map(
        (path) => path.substring('assets/logos/'.length, path.lastIndexOf('.')),
      );
      final results = await Future.wait(
        symbols.map((s) => StockLogoService.resolve(' ${s.toLowerCase()} ')),
      );
      expect(results, orderedEquals(logos));
      expect(await StockLogoService.resolve('NO/SUCH/TICKER'), isEmpty);
      expect(StockLogoService.peek('NO/SUCH/TICKER'), isEmpty);

      if (symbols.isNotEmpty) {
        final first = symbols.first;
        expect(StockLogoService.peek(first), logos.first);
        StockLogoService.reportBroken(first.toLowerCase());
        expect(StockLogoService.peek(first), isEmpty);
        expect(await StockLogoService.resolve(first), isEmpty);
      }
    },
  );
}
