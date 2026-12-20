import '../services/subscription_models.dart';
import '../services/subscription_service.dart';

/// Onboarding may only advertise an offer with complete store terms. After
/// sign-in the same plan must still qualify in the new store catalogue.
SubscriptionPlan? eligibleTrial(
  SubscriptionService store, {
  String? selectionId,
}) {
  if (store.busy ||
      store.entitlement == EntitlementState.active ||
      store.entitlement == EntitlementState.pending) {
    return null;
  }
  for (final plan in store.plans) {
    if (selectionId != null && selectionId != plan.selectionId) continue;
    if (plan.trial?.trim().isNotEmpty == true &&
        plan.price.trim().isNotEmpty &&
        plan.period?.trim().isNotEmpty == true) {
      return plan;
    }
  }
  return null;
}
