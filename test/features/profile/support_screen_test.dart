import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/features/onboarding/onboarding_flow.dart';
import 'package:ayre_scanner/features/profile/support_screen.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

void main() {
  testWidgets('Support keeps both replays separate from the app tutorial', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var tutorialRequests = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SupportScreen(onPreviewTutorial: () => tutorialRequests++),
      ),
    );

    Future<void> open(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await open('App tutorial');
    expect(tutorialRequests, 1);
    expect(find.byType(OnboardingFlow), findsNothing);

    for (final (label, preview, count) in [
      ('Replay introduction', false, 3),
      ('Replay onboarding', true, 4),
    ]) {
      await open(label);
      final flow = tester.widget<OnboardingFlow>(find.byType(OnboardingFlow));
      expect(flow.preview, preview);
      expect(flow.onFinished, isNull);
      final pages = tester.widget<PageView>(find.byType(PageView));
      expect(pages.childrenDelegate.estimatedChildCount, count);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SupportScreen), findsOneWidget);
    }
    expect(tutorialRequests, 1);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('onboarding_completed'), isFalse);
  });
}
