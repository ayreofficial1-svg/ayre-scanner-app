import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/app/navigation/ayre_bottom_nav.dart';
import 'package:ayre_scanner/app/navigation/home_shell.dart';
import 'package:ayre_scanner/data/market/market_data_service.dart';
import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/notifications/notification_copy.dart';
import 'package:ayre_scanner/features/notifications/notification_log.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_sample_data.dart';
import 'package:ayre_scanner/features/subscriptions/testing/paywall_test_switch.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';
import 'package:ayre_scanner/shared/theme/app_theme_controller.dart';

class _Board implements MarketDataService {
  @override
  Future<DataResult<List<Signal>>> getSignals() async =>
      const DataResult.ready([
        OnboardingSamples.recommendation,
        Signal(
          name: 'Tata Consultancy Services Limited',
          symbol: 'TCS',
          id: 'second',
          addedOn: '2026-06-09',
          revisedAt: '2026-06-10',
          entry: 250,
          exitPrice: 280,
          stop: 240,
          rationale: 'Fictional stock levels for a layout test.',
        ),
      ]);

  @override
  Future<DataResult<List<WeeklyReport>>> getWeeklyReports({
    bool forceRefresh = false,
  }) async => DataResult.ready([OnboardingSamples.report]);

  @override
  Future<DataResult<ComplianceInfo>> getComplianceInfo({
    bool forceRefresh = false,
  }) async => const DataResult.empty();
}

const _frame = ValueKey('app-frame');
const _bell = ValueKey('tutorial-home-alerts');
final _log = NotificationLog.instance;

Future<void> _start(
  WidgetTester tester, {
  Size window = const Size(390, 844),
  bool dark = false,
  AppTextSize size = AppTextSize.standard,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = window;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'testing_paywall_enabled': false});
  await PaywallTestSwitch.instance.load();
  await _log.load();
  final copy = NotificationCopy.exitSignal(
    stock: 'Paperhollow · SAMPLE',
    profit: -10,
    outcome: 'stop_loss',
  );
  await _log.add(
    Notice(
      kind: NoticeKind.exit,
      at: DateTime.now().subtract(const Duration(minutes: 20)),
      title: copy.title,
      body: copy.body,
    ),
  );
  await tester.pumpWidget(
    RepaintBoundary(
      key: _frame,
      child: AppThemeController(
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        setThemeMode: (_) {},
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: dark ? AppTheme.dark : AppTheme.light,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: AppTextScaler.forWindow(media, size),
              ),
              child: child!,
            );
          },
          home: HomeShell(marketData: _Board()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester, String name) =>
    _tap(tester, find.byKey(navDestinationKey(name)));

// Optional local inspection of the actual Flutter rendering with example data.
Future<void> _capture(WidgetTester tester, String name) async {
  const directory = String.fromEnvironment('FOREST_PREVIEWS');
  if (directory.isEmpty) return;
  final frame = tester.renderObject<RenderRepaintBoundary>(find.byKey(_frame));
  await tester.runAsync(() async {
    final image = await frame.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await Directory(directory).create(recursive: true);
    await File('$directory/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final fonts = FontLoader(AppTypo.family);
    for (final weight in ['Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      fonts.addFont(rootBundle.load('assets/fonts/Manrope-$weight.ttf'));
    }
    await fonts.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  for (final dark in [false, true]) {
    for (final size in AppTextSize.values) {
      final mode = '${dark ? "dark" : "light"}-${size.name}';
      testWidgets('Forest $mode on a small phone reads and clears alerts', (
        tester,
      ) async {
        await _start(
          tester,
          window: const Size(320, 640),
          dark: dark,
          size: size,
        );
        expect(_log.hasUnread, isTrue);
        await _capture(tester, '$mode-home');
        await _tap(tester, find.byKey(_bell).hitTestable());
        expect(_log.hasUnread, isFalse);
        expect(find.textContaining('Open Alert history'), findsNothing);
        expect(find.textContaining('Stop loss hit'), findsOneWidget);
        expect(find.text('NEW'), findsOneWidget);
        if (size != AppTextSize.large) {
          final title = tester.getCenter(find.text('Alert history'));
          final action = tester.getCenter(find.text('Clear all'));
          expect(action.dy, closeTo(title.dy, 2));
        }
        await _capture(tester, '$mode-history');
        await _tap(tester, find.text('Clear all'));
        expect(
          find.byKey(navDestinationKey('Reports')).hitTestable(),
          findsNothing,
        );
        await _capture(tester, '$mode-clear');
        await _tap(tester, find.text('Cancel'));
        expect(_log.entries, isNotEmpty);
        await _tab(tester, 'Reports');
        await _capture(tester, '$mode-reports');
        await _log.add(
          Notice(
            kind: NoticeKind.general,
            title: 'New arrival',
            body: 'Update',
            at: DateTime.now(),
          ),
        );
        await tester.pumpAndSettle();
        expect(_log.hasUnread, isTrue);
        await _tab(tester, 'Home');
        expect(_log.hasUnread, isFalse);
        await _tap(tester, find.text('Clear all'));
        await _tap(tester, find.text('Clear history'));
        expect(_log.entries, isEmpty);
        expect(find.text('No alerts yet'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }

  testWidgets('a pick opens the correct company and Back keeps history', (
    tester,
  ) async {
    await _start(tester);
    await _tap(tester, find.byKey(_bell).hitTestable());
    final copy = NotificationCopy.signal(
      stock: NotificationCopy.stockLabel(
        'TCS',
        'Tata Consultancy Services Limited',
      ),
      revised: true,
    );
    await _log.add(
      Notice(
        kind: NoticeKind.revised,
        title: copy.title,
        body: copy.body,
        signalKey: 'id:second',
        at: DateTime.now(),
      ),
    );
    await tester.pumpAndSettle();
    expect(_log.hasUnread, isFalse);
    await _tap(tester, find.text(copy.title));
    expect(find.text('NSE: TCS').hitTestable(), findsOneWidget);
    expect(find.text('NSE: DEMO'), findsNothing);
    expect(find.text('₹2.00'), findsNothing);
    await _capture(tester, 'linked-card');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Alert history'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Back from a report lesson restores the report and position', (
    tester,
  ) async {
    await _start(tester, dark: true);
    await _tab(tester, 'Reports');
    final guide = find.text('How to read this report');
    await _tap(tester, guide);
    final before = tester.getTopLeft(guide.first);
    await _tap(tester, find.text('Learn more'));
    expect(find.text('Back to Reports'), findsOneWidget);
    await _capture(tester, 'report-lesson');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(guide, findsOneWidget);
    expect(tester.getTopLeft(guide), before);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'View path keeps the report link until Back, but reselecting Learn stays in Learn',
    (tester) async {
      await _start(tester);
      await _tab(tester, 'Reports');
      final guide = find.text('How to read this report');
      Future<void> openLesson() async {
        await _tap(tester, guide);
        await _tap(tester, find.text('Learn more'));
        expect(find.text('Back to Reports'), findsOneWidget);
      }

      await openLesson();
      await _tap(tester, find.textContaining('Contents'));
      await _tap(tester, find.text('View path'));
      expect(guide, findsNothing);
      expect(find.text('Back to Reports'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(guide, findsOneWidget);
      await openLesson();
      await _tab(tester, 'Learn');
      expect(find.text('Reference'), findsOneWidget);
      expect(guide, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'A closed pick keeps its original Profile history and offers Reports',
    (tester) async {
      await _start(tester);
      await _log.add(
        Notice(
          kind: NoticeKind.revised,
          title: 'Earlier update',
          body: 'No longer on the board',
          signalKey: 'id:closed',
          at: DateTime.now(),
        ),
      );
      await _tab(tester, 'Profile');
      await _tap(tester, find.text('Alert history'));
      await _tap(tester, find.text('No longer on the board'));
      expect(find.text('This pick is no longer active'), findsOneWidget);
      expect(find.text('NSE: DEMO'), findsNothing);
      await _capture(tester, 'closed-pick');
      await _tap(tester, find.text('View weekly reports'));
      expect(find.text('How to read this report'), findsOneWidget);
      await _tab(tester, 'Profile');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('No longer on the board'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Skip restores Help and the tablet rail fills the screen', (
    tester,
  ) async {
    await _start(tester, window: const Size(820, 1100));
    expect(tester.getSize(find.byType(AyreNavRail)).height, 1100);
    await _tab(tester, 'Profile');
    await _tap(tester, find.text('Help and support'));
    await _tap(tester, find.text('App tutorial'));
    await _tap(tester, find.text('Try the bell'));
    await _tap(tester, find.text('Open Reports'));
    await _capture(tester, 'tablet-tour');
    await _tap(tester, find.text('Skip'));
    expect(find.text('App tutorial'), findsOneWidget);
    expect(_log.hasUnread, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
