import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/features/onboarding/onboarding_plans.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_store.dart';
import 'package:ayre_scanner/features/subscriptions/models/plan_choice.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('preview offers remain selectable without a store connection', () {
    final plans = OnboardingPlans.previewPlans;
    final monthly = PlanTerm.monthly.from(plans)!;
    final quarterly = PlanTerm.quarterly.from(plans)!;
    final yearly = PlanTerm.yearly.from(plans)!;
    expect(monthly.productId, 'preview-monthly');
    expect(quarterly.productId, 'preview-quarterly');
    expect(yearly.productId, 'preview-yearly');
    expect(plans.every(hasFreeWeek), isTrue);
    expect(savingsVsMonthly(quarterly, monthly), 16);
    expect(savingsVsMonthly(yearly, monthly), 24);
  });

  test(
    'registration passes the plan once and persists notification intent',
    () async {
      final store = OnboardingStore.forTest();
      final plan = PlanTerm.yearly.from(OnboardingPlans.previewPlans)!;
      final choice = choiceFor(PlanTerm.yearly, plan);
      store.beginRegistration(notificationsIntent: true, plan: choice);
      expect(store.takePlanChoice(), isNull);

      await store.markCompleted();
      final reloaded = OnboardingStore.forTest();
      await reloaded.load();
      expect(reloaded.completed, isTrue);
      expect(reloaded.notificationsIntent, isTrue);
      expect(reloaded.takePlanChoice(), isNull);
      expect(store.takePlanChoice(), choice);
      expect(store.takePlanChoice(), isNull);
    },
  );

  test(
    'cancelling registration discards the plan and notification intent',
    () async {
      final store = OnboardingStore.forTest();
      final plan = PlanTerm.monthly.from(OnboardingPlans.previewPlans)!;
      store.beginRegistration(
        notificationsIntent: true,
        plan: choiceFor(PlanTerm.monthly, plan),
      );
      store.endRegistration();
      await store.markCompleted();
      expect(store.takePlanChoice(), isNull);
      expect(store.notificationsIntent, isFalse);
    },
  );
}
