import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/learning/glossary/learning_glossary.dart';
import 'package:ayre_scanner/features/learning/journal/learning_journal.dart';
import 'package:ayre_scanner/features/learning/labs/levels/levels_labs.dart';
import 'package:ayre_scanner/features/learning/labs/mechanics/mechanics_labs.dart';
import 'package:ayre_scanner/features/learning/labs/lesson_stage.dart';
import 'package:ayre_scanner/features/learning/lessons/lesson_screen.dart';
import 'package:ayre_scanner/features/learning/library/learning_library.dart';
import 'package:ayre_scanner/features/learning/practice/practice_screen.dart';
import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/features/learning/screens/learn_tab.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

class _SignedIn extends Fake implements AuthService {
  @override
  final phase = ValueNotifier(AuthPhase.signedIn);
  @override
  final user = ValueNotifier<AuthUser?>(
    const AuthUser(
      uid: 'reader',
      email: 'reader@example.com',
      displayName: 'Reader',
      emailVerified: true,
    ),
  );
  @override
  AuthUser? get currentUser => user.value;
}

class _Library extends LearningRepository {
  _Library() : super(openProduct: (_) {});

  final attempts = <String>[];

  // Keep review attempts local so the retry test can fail only the first
  // write, independently of the filesystem and the real scheduling queue.
  @override
  String? get reader => 'reader';

  @override
  Future<void> review(String key, int today, {required bool familiar}) async {
    attempts.add(key);
    if (attempts.length == 1) throw StateError('Storage unavailable');
  }
}

Future<void> _mount(
  WidgetTester tester,
  LearningRepository library,
  Widget page, {
  bool dark = false,
  AppTextSize size = AppTextSize.large,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 690);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return LearningScope(
          repository: library,
          child: MediaQuery(
            data: media.copyWith(
              textScaler: AppTextScaler.forWindow(media, size),
              disableAnimations: true,
            ),
            child: child!,
          ),
        );
      },
      home: page,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label, findRichText: true).last;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Manrope');
    for (final weight in ['Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      loader.addFont(rootBundle.load('assets/fonts/Manrope-$weight.ttf'));
    }
    await loader.load();
  });

  void signIn() {
    final previous = AuthService.instance;
    AuthService.instance = _SignedIn();
    SharedPreferences.setMockInitialValues({});
    addTearDown(() => AuthService.instance = previous);
  }

  LearningRepository createLibrary() {
    final library = LearningRepository(openProduct: (_) {});
    addTearDown(library.dispose);
    return library;
  }

  testWidgets('journal keeps the draft on failure, Back, and retry', (
    tester,
  ) async {
    final library = createLibrary();
    signIn();
    final prefs = await SharedPreferences.getInstance();
    const key = 'learning_trade_journal_v1::reader';
    await _mount(
      tester,
      library,
      const Scaffold(body: SingleChildScrollView(child: TradeJournalLab())),
    );
    await _tap(tester, 'New entry');
    await tester.enterText(find.byType(TextFormField).first, 'What changed');
    await tester.enterText(find.byType(TextFormField).last, 'My decision');
    await _tap(tester, 'Calm');
    // The next write must fail while reading the damaged store.
    await prefs.setString(key, '{');
    await _tap(tester, 'Save entry');
    expect(find.text('Retry saving'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await _tap(tester, 'Keep editing');
    expect(find.text('What changed'), findsOneWidget);
    await prefs.remove(key);
    await _tap(tester, 'Retry saving');
    final entries = jsonDecode(prefs.getString(key)!) as List;
    expect(entries, hasLength(1));
    expect(entries.single, containsPair('title', 'My decision'));
    expect(entries.single, containsPair('note', 'What changed'));
    expect(entries.single, containsPair('emotion', 'Calm'));

    await _mount(
      tester,
      library,
      const Scaffold(body: SingleChildScrollView(child: ReviewChecklist())),
    );
    await _tap(tester, 'Considered');
    await _tap(tester, 'Clear marks');
    expect(find.text('Clear 1 mark?'), findsOneWidget);
    await _tap(tester, 'Keep marks');
    await _tap(tester, 'Add to journal');
    await _tap(tester, 'Save entry');
    final journal = jsonDecode(prefs.getString(key)!) as List;
    expect(journal, hasLength(2));
    expect(journal.first['note'], contains('Considered'));
    await _tap(tester, 'Clear marks');
    await _tap(tester, 'Clear marks');
    expect(find.text('Clear marks'), findsNothing);
    expect(jsonDecode(prefs.getString(key)!), journal);
  });

  testWidgets('read a saved note directly and require explicit removal', (
    tester,
  ) async {
    signIn();
    final library = createLibrary();
    final lesson = library.find('shares')!;
    await library.saveNote(lesson.id, 'Keep this note');
    await _mount(
      tester,
      library,
      const SavedLibrary(notesOnly: true),
      dark: true,
    );
    expect(find.text('Open lesson'), findsOneWidget);
    await _tap(tester, 'Read note');
    await tester.enterText(find.byType(TextField), '');
    await _tap(tester, 'Save note');
    expect(library.progress.notes[lesson.id], 'Keep this note');
    await _tap(tester, 'Remove note');
    expect(find.text('Remove note?'), findsOneWidget);
    await _tap(tester, 'Remove note');
    expect(library.progress.notes, isEmpty);
  });

  testWidgets('failed review dates stay separate from cards to practise', (
    tester,
  ) async {
    final library = _Library();
    addTearDown(library.dispose);
    await _mount(tester, library, const PracticeScreen(topic: 'cost_drag'));
    await _tap(tester, 'Show answer');
    await _tap(tester, 'Next');
    expect(find.text('Retry saving'), findsOneWidget);
    await _tap(tester, 'Continue without saving');
    await _tap(tester, 'Show answer');
    await _tap(tester, 'Next');
    await _tap(tester, 'Show answer');
    await _tap(tester, 'Finish practice');
    expect(library.attempts, hasLength(3));
    await _tap(tester, 'Retry saving');
    expect(library.attempts, hasLength(4));
    expect(library.attempts.first, library.attempts.last);
    expect(find.text('Retry saving'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('all search counts stay visible on a narrow phone', (
    tester,
  ) async {
    final library = createLibrary();
    await _mount(tester, library, const LearningSearch());
    await tester.enterText(find.byType(TextField), 'stock');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    for (final label in ['All', 'Lessons', 'Terms']) {
      final rect = tester.getRect(find.text(label, findRichText: true).first);
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320));
    }
  });

  testWidgets('the example cards identify companies before their tickers', (
    tester,
  ) async {
    final library = createLibrary();
    for (final topic in ['recommendation_card', 'weekly_report_card']) {
      await _mount(
        tester,
        library,
        Scaffold(body: SingleChildScrollView(child: buildLevelsLab(topic)!)),
      );
      expect(
        tester.getTopLeft(find.text('Fablegrove')).dy,
        lessThan(tester.getTopLeft(find.text('DEMO')).dy),
      );
      if (topic == 'weekly_report_card') {
        expect(
          tester.getTopLeft(find.text('Paperhollow')).dy,
          lessThan(tester.getTopLeft(find.text('SAMPLE')).dy),
        );
      }
    }
  });

  testWidgets('Practice and Reference align group headings with their cards', (
    tester,
  ) async {
    final library = createLibrary();
    await _mount(
      tester,
      library,
      const Scaffold(body: LearnTab(active: false)),
    );
    await _tap(tester, 'Practice');
    final exercises = tester.getTopLeft(
      find.text('Exercises', findRichText: true),
    );
    expect(exercises.dx, 13);
    await _tap(tester, 'Reference');
    expect(
      tester.getTopLeft(find.text('Investee guides', findRichText: true)).dx,
      exercises.dx,
    );
    expect(
      tester
          .getTopLeft(find.text('Terms and definitions', findRichText: true))
          .dx,
      exercises.dx,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('price controls retain their hit areas when prices coincide', (
    tester,
  ) async {
    final library = createLibrary();
    await _mount(
      tester,
      library,
      Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: buildMechanicsLab('candlesticks')!,
          ),
        ),
      ),
    );
    final handles = find.byType(LabHandle);
    expect(handles, findsNWidgets(4));
    final high = handles.at(1);
    final low = handles.at(2);
    final open = handles.at(0);
    final close = handles.at(3);
    for (final handle in [open, high, low]) {
      final item = tester.widget<LabHandle>(handle);
      final goUp = item.price < 106;
      for (var i = 0; i < (item.price - 106).abs(); i++) {
        final current = tester.widget<LabHandle>(handle);
        (goUp ? current.raise : current.lower)!();
        await tester.pump();
      }
    }
    for (final handle in [open, high, low, close]) {
      expect(tester.widget<LabHandle>(handle).price, 106);
      expect(tester.getSize(handle).height, greaterThanOrEqualTo(48));
    }
    expect(tester.getRect(high).overlaps(tester.getRect(low)), isFalse);
    expect(tester.getRect(open).overlaps(tester.getRect(close)), isFalse);
    await _mount(
      tester,
      library,
      Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: buildMechanicsLab('support_trend')!,
          ),
        ),
      ),
    );
    expect(find.byType(LabHandle), findsNWidgets(3));
  });

  for (final dark in [false, true]) {
    testWidgets(
      'Recommendation stays on one line in the definition · dark $dark',
      (tester) async {
        final library = createLibrary();
        await _mount(
          tester,
          library,
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDefinition(
                  context,
                  glossaryTerms.firstWhere(
                    (term) => term.name == 'Recommendation',
                  ),
                ),
                child: const Text('Define'),
              ),
            ),
          ),
          dark: dark,
        );
        await _tap(tester, 'Define');
        expect(
          tester.getSize(find.text('Recommendation')).height,
          lessThan(46),
        );
      },
    );

    for (final size in AppTextSize.values) {
      testWidgets('candle lab · ${dark ? "dark" : "light"} ${size.label}', (
        tester,
      ) async {
        final library = createLibrary();
        await _mount(
          tester,
          library,
          LessonScreen(lesson: library.find('candlesticks')!, lab: true),
          dark: dark,
          size: size,
        );
        expect(find.text('Explain'), findsOneWidget);
        expect(find.text('Reset'), findsOneWidget);
        expect(
          tester.getCenter(find.text('Build a candle', findRichText: true)).dy,
          closeTo(tester.getCenter(find.text('Reset')).dy, 4),
        );
        await _tap(tester, 'Explain');
        expect(find.text('Key terms', findRichText: true), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }
}
