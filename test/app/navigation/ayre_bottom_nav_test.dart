import 'package:ayre_scanner/app/navigation/ayre_bottom_nav.dart';
import 'package:ayre_scanner/shared/layout/ayre_nav_metrics.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Finder _tab(int index) =>
    find.byKey(navDestinationKey(kNavDestinations[index].label));

double _labelOpacity(WidgetTester tester, Finder label) => tester
    .widget<Opacity>(
      find.ancestor(of: label, matching: find.byType(Opacity)).first,
    )
    .opacity;

Future<void> _mount(
  WidgetTester tester, {
  bool dark = false,
  bool reduced = false,
  bool rtl = false,
  TextScaler textScaler = const TextScaler.linear(3),
  Size size = const Size(375, 812),
  EdgeInsets safe = const EdgeInsets.only(bottom: 34),
  ValueChanged<int>? reselect,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  var index = 0;
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          viewPadding: safe,
          padding: safe,
          disableAnimations: reduced,
          textScaler: textScaler,
        ),
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            bottomNavigationBar: StatefulBuilder(
              builder: (_, setState) => AyreBottomNav(
                selectedIndex: index,
                onSelected: (next) => setState(() => index = next),
                onReselected: reselect,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void Function(Canvas) _painting(WidgetTester tester) {
  final paint = find
      .descendant(
        of: find.byType(AyreBottomNav),
        matching: find.byType(CustomPaint),
      )
      .first;
  final painter = tester.widget<CustomPaint>(paint).painter!;
  final size = tester.getSize(paint);
  return (canvas) => painter.paint(canvas, size);
}

void _expectSelection(WidgetTester tester, int index) {
  final dock = find.byType(AyreBottomNav);
  final context = tester.element(dock);
  final scale = AyreNavMetrics.dockLayoutOf(context).scale;
  final center = tester.getCenter(_tab(index)).dx / scale;
  final inactive = tester.getCenter(_tab((index + 1) % 4)).dx / scale;
  final paint = _painting(tester);
  expect(paint, paintsExactlyCountTimes(#drawCircle, 1));
  expect(paint, paintsExactlyCountTimes(#drawRRect, 1));
  expect(
    paint,
    paints
      ..path(
        color: context.tokens.mast.fill,
        includes: [Offset(center, 4)],
        excludes: [Offset(inactive, 4)],
      )
      ..rrect(
        rrect: RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center, 12.75),
            width: 8 / scale,
            height: 2 / scale,
          ),
          Radius.circular(1 / scale),
        ),
        color: context.tokens.highlight,
      )
      ..circle(x: center, radius: 50, color: const Color(0xFFF7F5EF))
      ..path(color: context.tokens.mast.fill, style: PaintingStyle.stroke),
  );
  expect(
    tester.getSize(dock).height,
    closeTo(AyreNavMetrics.clearanceOf(context), .01),
  );
  final label = find.descendant(of: dock, matching: find.byType(Text));
  expect(tester.widget<Text>(label).data, kNavDestinations[index].label);
  final slot = tester.getRect(_tab(index));
  final text = tester.getRect(label);
  expect(text.center.dx, closeTo(slot.center.dx, .01));
  expect(text.width, lessThanOrEqualTo(slot.width));
  expect(text.top, greaterThan(tester.getTopLeft(dock).dy + 125.5 * scale));
  expect(text.bottom, lessThanOrEqualTo(slot.bottom - 5.99));
  expect(
    tester.getSemantics(_tab(index)),
    isSemantics(
      label: kNavDestinations[index].label,
      isButton: true,
      isSelected: true,
      hasSelectedState: true,
      hasTapAction: true,
      hint: 'Tab ${index + 1} of 4',
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader(AppTypo.family)
      ..addFont(rootBundle.load('assets/fonts/Manrope-Bold.ttf'));
    await font.load();
  });

  for (final dark in [false, true]) {
    testWidgets(
      'warm white circle and saffron dash in ${dark ? "dark" : "light"} mode',
      (tester) async {
        int? repeated;
        await _mount(tester, dark: dark, reselect: (i) => repeated = i);
        final tokens = tester.element(find.byType(AyreBottomNav)).tokens;
        final forest = tokens.mast.fill.computeLuminance() + .05;
        final style = tester.widget<Text>(find.text('Home')).style!;
        expect(style.color, tokens.mast.ink);
        expect(
          (style.color!.computeLuminance() + .05) / forest,
          greaterThanOrEqualTo(4.5),
        );
        for (final color in [
          AppThemeTokens.dockSelection,
          tokens.mast.ink,
          tokens.highlight,
        ]) {
          expect(
            (color.computeLuminance() + .05) / forest,
            greaterThanOrEqualTo(3),
          );
        }
        _expectSelection(tester, 0);
        for (final i in [1, 2, 3, 0]) {
          await tester.tap(_tab(i));
          await tester.pumpAndSettle();
          _expectSelection(tester, i);
          await tester.tap(_tab(i));
          await tester.pumpAndSettle();
          expect(repeated, i);
        }
      },
    );
  }

  testWidgets('the selected name rises 4dp on the preview timeline', (
    tester,
  ) async {
    await _mount(
      tester,
      size: const Size(390, 844),
      textScaler: TextScaler.noScaling,
    );
    final dock = find.byType(AyreBottomNav);
    final bounds = tester.getRect(dock);
    expect(bounds.height, closeTo(142 * 390 / 630 + 14 + 34, .01));
    final home = find.text('Home');
    final reports = find.text('Reports');
    final style = tester.widget<Text>(home).style!;
    expect(style.fontFamily, AppTypo.family);
    expect(style.fontSize, 13);
    expect(style.fontWeight, FontWeight.w700);
    expect(style.height, 16 / 13);
    expect(style.letterSpacing, .05);
    final resting = tester.getBottomLeft(home).dy;
    expect(resting, closeTo(bounds.bottom - 34 - 6, .01));

    await tester.tap(_tab(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 45));
    expect(_labelOpacity(tester, home), closeTo(.5, .001));
    expect(tester.getBottomLeft(home).dy, closeTo(resting + 2, .01));
    expect(reports, findsNothing);
    await tester.pump(const Duration(milliseconds: 65));
    expect(
      find.descendant(of: dock, matching: find.byType(Text)),
      findsNothing,
    );
    await tester.pump(const Duration(milliseconds: 120));
    expect(_labelOpacity(tester, reports), closeTo(.875, .001));
    expect(tester.getBottomLeft(reports).dy, closeTo(resting + .5, .01));
    await tester.pump(const Duration(milliseconds: 90));
    expect(_labelOpacity(tester, reports), 1);
    expect(tester.getBottomLeft(reports).dy, closeTo(resting, .01));
    expect(tester.getRect(dock), bounds);
    await tester.pumpAndSettle();
    _expectSelection(tester, 1);
  });

  testWidgets('reversing a tap preserves the partially visible name', (
    tester,
  ) async {
    await _mount(tester);
    final home = find.text('Home');
    await tester.tap(_tab(2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 45));
    expect(_labelOpacity(tester, home), closeTo(.5, .001));
    await tester.tap(_tab(0));
    await tester.pump();
    expect(_labelOpacity(tester, home), closeTo(.5, .001));
    expect(find.text('Learn'), findsNothing);
    await tester.pump(const Duration(milliseconds: 230));
    expect(_labelOpacity(tester, home), closeTo(.9375, .001));
    await tester.pumpAndSettle();
    _expectSelection(tester, 0);
  });

  testWidgets('a fast second tap redirects the moving crest and disc', (
    tester,
  ) async {
    await _mount(tester);
    await tester.tap(_tab(3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final before = _painting(tester);
    // The crest is crossing Learn while the new disc grows under Profile.
    expect(
      before,
      paints
        ..path(includes: [const Offset(394, 5)])
        ..something(
          (method, args) =>
              method == #drawRRect &&
              ((args.first as RRect).center.dx - 385.875).abs() < .01,
        )
        ..circle(radius: 26, color: AppThemeTokens.dockSelection),
    );
    await tester.tap(_tab(1));
    await tester.pump();
    expect(_painting(tester), paints..path(includes: [const Offset(394, 5)]));
    await tester.pumpAndSettle();
    _expectSelection(tester, 1);
  });

  testWidgets('reduced motion settles immediately on a narrow RTL phone', (
    tester,
  ) async {
    await _mount(tester, reduced: true, rtl: true, size: const Size(320, 640));
    expect(
      tester.getCenter(_tab(0)).dx,
      greaterThan(tester.getCenter(_tab(3)).dx),
    );
    final dock = find.byType(AyreBottomNav);
    final height = tester.getSize(dock).height;
    final lineHeight = tester.getRect(find.text('Home')).height;
    expect(lineHeight, greaterThan(16));
    for (var i = 0; i < 4; i++) {
      final bounds = tester.getRect(_tab(i));
      expect(bounds.height, greaterThanOrEqualTo(48));
      expect(bounds.width, greaterThanOrEqualTo(48));
      expect(bounds.bottom, closeTo(606, .01));
      await tester.tap(_tab(i));
      await tester.pump();
      _expectSelection(tester, i);
      expect(tester.getSize(dock).height, height);
      expect(
        tester.getRect(find.text(kNavDestinations[i].label)).height,
        closeTo(lineHeight, .01),
      );
    }
  });

  testWidgets('landscape keeps all targets between asymmetric safe insets', (
    tester,
  ) async {
    await _mount(
      tester,
      size: const Size(690, 320),
      safe: const EdgeInsets.fromLTRB(44, 0, 12, 21),
    );
    expect(tester.getRect(_tab(0)).left, closeTo(121, .01));
    expect(tester.getRect(_tab(3)).right, closeTo(601, .01));
    await tester.tap(_tab(3));
    await tester.pumpAndSettle();
    _expectSelection(tester, 3);
  });
}
