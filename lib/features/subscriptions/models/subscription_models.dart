// Plain data types for the subscription layer. Pure Dart, no widgets.

/// What the store says about the person's subscription.
enum EntitlementState {
  /// Not resolved yet.
  unknown,

  /// No active subscription.
  inactive,

  /// An active subscription.
  active,

  /// A purchase is waiting for approval (Ask to Buy, pending payment).
  pending,
}

/// What the subscription service is busy doing. Separate from
/// [EntitlementState].
enum SubscriptionOperation { idle, loadingPlans, purchasing, restoring }

/// Why a store operation did not work.
enum SubscriptionFailureKind {
  storeUnavailable,
  noProducts,
  offline,
  declined,
  itemUnavailable,
  cancelled,
  unknown,
}

/// A failure with a message that is ready to show.
class SubscriptionFailure {
  const SubscriptionFailure(this.kind, this.message);

  static const unknownMessage =
      'Something went wrong. Try again, or contact support.';

  /// The failure with its standard plain-words message.
  factory SubscriptionFailure.of(SubscriptionFailureKind kind) =>
      SubscriptionFailure(kind, _messageFor(kind));

  final SubscriptionFailureKind kind;
  final String message;

  /// A person-cancelled purchase is not an error and is never shown.
  bool get silent => kind == SubscriptionFailureKind.cancelled;

  static String _messageFor(SubscriptionFailureKind kind) => switch (kind) {
    SubscriptionFailureKind.storeUnavailable =>
      "Purchases aren’t available on this device.",
    SubscriptionFailureKind.noProducts => "Plans couldn’t load.",
    SubscriptionFailureKind.offline =>
      "You’re offline. Check your connection and try again.",
    SubscriptionFailureKind.declined =>
      "The payment didn’t go through. Try again or use another payment "
          'method.',
    SubscriptionFailureKind.itemUnavailable =>
      "This plan isn’t available right now. Try again later.",
    SubscriptionFailureKind.cancelled => 'Purchase cancelled',
    SubscriptionFailureKind.unknown => unknownMessage,
  };
}

/// One plan as the store reports it. Prices represent the regular charge,
/// even when the first billing phase is a free trial.
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.productId,
    required this.title,
    required this.price,
    this.basePlanId,
    this.rawPrice,
    this.currencyCode,
    this.billingMonths,
    this.billingDays,
    this.billingCycles,
    this.period,
    this.trial,
    this.introductoryPrice,
    this.platformProduct,
  });

  final String productId;
  final String? basePlanId;

  // Multiple Google Play base plans can share an entitlement product ID.
  String get selectionId =>
      basePlanId == null ? productId : '$productId/$basePlanId';

  /// The store's title for the plan.
  final String title;

  /// The store's localised price string.
  final String price;
  final double? rawPrice;
  final String? currencyCode;

  /// Calendar periods and fixed-day periods are compared separately.
  final int? billingMonths;
  final int? billingDays;

  /// Null for auto-renewing plans, one for a prepaid period.
  final int? billingCycles;

  /// The billing period in words, when the store reports it.
  final String? period;

  /// Only present for an eligible free trial.
  final String? trial;
  final String? introductoryPrice;

  /// A store response can include a product without its billing period.
  /// Only complete offers can be advertised or purchased.
  bool get hasBillingTerms =>
      productId.trim().isNotEmpty &&
      price.trim().isNotEmpty &&
      period?.trim().isNotEmpty == true &&
      (billingCycles ?? 1) > 0 &&
      trial?.trim().isEmpty != true &&
      introductoryPrice?.trim().isEmpty != true;

  String get renewalPrice => period == null ? price : '$price/$period';
  String get offer =>
      [?trial, ?introductoryPrice, renewalPrice].join(', then ');
  String get purchaseLabel => trial != null
      ? 'Start free trial'
      : 'Subscribe · ${introductoryPrice ?? renewalPrice}';

  /// A tie, missing metadata or mixed currencies cannot support a value claim.
  static SubscriptionPlan? bestValue(List<SubscriptionPlan> plans) {
    if (plans.length < 2) return null;
    final currency = plans.first.currencyCode;
    if (currency == null || currency.isEmpty) return null;
    final compareMonths = plans.first.billingMonths != null;
    SubscriptionPlan? best;
    var lowest = double.infinity;
    for (final plan in plans) {
      final amount = plan.rawPrice;
      final units = compareMonths ? plan.billingMonths : plan.billingDays;
      if (plan.currencyCode != currency ||
          amount == null || !amount.isFinite || amount <= 0 ||
          units == null || units <= 0) {
        return null;
      }
      final perUnit = amount / units;
      if ((perUnit - lowest).abs() < 1e-9) {
        best = null;
      } else if (perUnit < lowest) {
        best = plan;
        lowest = perUnit;
      }
    }
    return best;
  }

  /// Opaque reference to the platform product, used at purchase time.
  final Object? platformProduct;
}

/// The result of asking the store for plans.
class PlanLoadResult {
  const PlanLoadResult.plans(this.plans) : failure = null;

  PlanLoadResult.failed(SubscriptionFailureKind kind)
    : plans = const [],
      failure = SubscriptionFailure.of(kind);

  final List<SubscriptionPlan> plans;
  final SubscriptionFailure? failure;
}

/// A subscription the store says is currently owned.
class OwnedSubscription {
  const OwnedSubscription({required this.productId, this.expiresAt});

  final String productId;

  /// Only when the platform provides it reliably.
  final DateTime? expiresAt;
}

enum SubscriptionOutcomeKind {
  /// Purchase or restore worked and a subscription is active.
  success,

  /// Waiting for approval.
  pending,

  /// The person backed out. Silent.
  cancelled,

  /// Restore found nothing.
  nothingFound,

  /// See [SubscriptionOutcome.failure].
  failed,

  /// Another operation was already running; nothing was started.
  ignored,
}

/// The result of a purchase or restore.
class SubscriptionOutcome {
  const SubscriptionOutcome(this.kind, {this.failure});

  factory SubscriptionOutcome.failed(SubscriptionFailureKind kind) =>
      SubscriptionOutcome(
        SubscriptionOutcomeKind.failed,
        failure: SubscriptionFailure.of(kind),
      );

  final SubscriptionOutcomeKind kind;
  final SubscriptionFailure? failure;
}

/// A change the store pushed on its own (a purchase finished while the app was
/// closed, a renewal, a refund).
class GatewayUpdate {
  const GatewayUpdate({
    required this.state,
    this.productId,
    this.expiresAt,
    this.failure,
  }) : cancelledPending = false;

  /// A store cancellation only ends the corresponding pending order.
  /// It is not proof that the account has no other subscription.
  const GatewayUpdate.cancelled(String product)
      : state = EntitlementState.inactive,
        productId = product,
        cancelledPending = true,
        expiresAt = null,
        failure = null;

  final bool cancelledPending;
  final EntitlementState state;
  final String? productId;
  final DateTime? expiresAt;
  final SubscriptionFailure? failure;
}
