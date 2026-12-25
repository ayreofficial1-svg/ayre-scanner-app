import '../services/subscription_models.dart';

/// Only the identity and displayed terms cross registration. Store product
/// objects and offer tokens must always come from the signed-in catalogue.
typedef PlanChoice = ({
  String id,
  PlanTerm term,
  String offer,
  String? currency,
  int? cycles,
});

enum PlanTerm {
  monthly(1, '1 month', 'Monthly', 999),
  quarterly(3, '3 months', 'Quarterly', 2499),
  yearly(12, '1 year', 'Annual', 8999);

  const PlanTerm(this.months, this.title, this.frequency, this.inrListPrice);
  final int months;
  final String title;
  final String frequency;

  /// Full Indian list price for comparison only. Purchases use store offers.
  final int inrListPrice;

  SubscriptionPlan? from(List<SubscriptionPlan> plans, {SubscriptionPlan? preferred}) {
    // Never infer a calendar term from a product name or a number of days.
    // A refreshed catalogue can contain several base plans in a new order.
    if (preferred?.billingMonths == months) return preferred;
    for (final plan in plans) {
      if (plan.billingMonths == months && _hasTerms(plan)) return plan;
    }
    return null;
  }
}

bool _hasTerms(SubscriptionPlan plan) =>
    plan.productId.trim().isNotEmpty &&
    plan.price.trim().isNotEmpty &&
    plan.period?.trim().isNotEmpty == true &&
    plan.billingMonths != null &&
    (plan.billingCycles ?? 1) > 0 &&
    plan.trial?.trim().isEmpty != true &&
    plan.introductoryPrice?.trim().isEmpty != true;

PlanChoice choiceFor(PlanTerm term, SubscriptionPlan plan) => (
  id: plan.selectionId,
  term: term,
  offer: plan.offer,
  currency: plan.currencyCode,
  cycles: plan.billingCycles,
);

SubscriptionPlan? matchChoice(List<SubscriptionPlan> plans, PlanChoice choice) {
  for (final plan in plans) {
    if (plan.billingMonths == choice.term.months &&
        _hasTerms(plan) &&
        choiceFor(choice.term, plan) == choice) {
      return plan;
    }
  }
  return null;
}

/// The stores can express the same introductory week as P1W or P7D.
bool hasFreeWeek(SubscriptionPlan plan) =>
    plan.trial == '7-day free trial' || plan.trial == '1-week free trial';

/// Compare regular recurring prices after identical trial periods only.
/// Round down so the advertised saving never exceeds the real saving.
int? savingsVsMonthly(SubscriptionPlan plan, SubscriptionPlan? monthly) {
  if (monthly == null ||
      monthly.billingMonths != 1 ||
      (plan.billingMonths ?? 0) <= 1 ||
      plan.currencyCode?.isNotEmpty != true ||
      plan.currencyCode != monthly.currencyCode ||
      hasFreeWeek(plan) != hasFreeWeek(monthly)) {
    return null;
  }
  for (final p in [plan, monthly]) {
    final price = p.rawPrice;
    if (price == null ||
        !price.isFinite ||
        price <= 0 ||
        (p.trial != null && !hasFreeWeek(p)) ||
        p.introductoryPrice != null ||
        p.billingCycles != null) {
      return null;
    }
  }
  // Work in store micros. A floating-point ratio just under .2 would
  // otherwise understate an exact 20% saving by a full percentage point.
  final baseline = (monthly.rawPrice! * 1000000).round() * plan.billingMonths!;
  final amount = (plan.rawPrice! * 1000000).round();
  if (amount <= 0 || amount >= baseline) return null;
  final percent = ((baseline - amount) * 100) ~/ baseline;
  return percent > 0 ? percent : null;
}
