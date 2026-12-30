import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:ayre_scanner/core/lifecycle/app_lifecycle.dart';
import 'package:ayre_scanner/core/network/reachability.dart';
import 'package:ayre_scanner/features/subscriptions/data/entitlement_cache.dart';
import 'package:ayre_scanner/features/subscriptions/data/subscription_gateway.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';

import 'subscription_config.dart';

/// The app's single source of truth for the subscription: entitlement, plans,
/// what operation is running, and the last failure.
///
/// Entitlement is cached per signed-in account so a start without the store
/// still knows. Going offline never downgrades a cached subscriber: only a
/// successful store answer (or a store update) changes a known state.
class SubscriptionService extends ChangeNotifier {
  SubscriptionService._();

  static final SubscriptionService instance = SubscriptionService._();

  /// Away at least this long, and a return to the app refreshes the
  /// entitlement (same threshold as the signals list).
  static const Duration _resumeThreshold = Duration(seconds: 30);

  SubscriptionGateway _gateway = const NoStoreSubscriptionGateway();
  StreamSubscription<GatewayUpdate>? _updates;
  bool _initialised = false;
  // Detaching or reattaching (even the same uid) invalidates earlier reads.
  int _attachment = 0;
  int? _refreshingAttachment;

  String? _uid;
  EntitlementState _entitlement = EntitlementState.unknown;
  bool _inactiveConfirmed = false;
  EntitlementState? _cachedEntitlement;
  String? _productId;
  DateTime? _expiresAt;
  List<SubscriptionPlan> _plans = const [];
  int _planRequest = 0;
  SubscriptionOperation _operation = SubscriptionOperation.idle;
  SubscriptionFailure? _lastFailure;
  final List<GatewayUpdate> _held = [];
  String? _checkoutProduct;
  SubscriptionOutcomeKind? _checkoutDecision;

  EntitlementState get entitlement => _entitlement;

  /// A store that cannot list purchases passively still allows checkout.
  /// In that case there is no confirmation that the account is free.
  bool get statusUnconfirmed =>
      _entitlement == EntitlementState.unknown ||
      (_entitlement == EntitlementState.inactive && !_inactiveConfirmed);

  /// A Google Play product can have several base plans. The ownership data
  /// does not identify which duration was bought, so only show a shared name.
  String? get activePlanName {
    final id = _productId;
    if (_entitlement != EntitlementState.active || id == null || id.isEmpty) {
      return null;
    }
    final titles = _plans
        .where((plan) => plan.productId == id)
        .map((plan) => plan.title.trim())
        .toSet();
    return titles.length == 1 && titles.single.isNotEmpty
        ? titles.single
        : null;
  }

  bool get checkingPlanName =>
      _entitlement == EntitlementState.active &&
      _operation == SubscriptionOperation.loadingPlans &&
      activePlanName == null;

  // Profile and Settings can be the first place someone sees a restored
  // subscription. Resolve its title without waiting for the details screen.
  void _loadActivePlanIfNeeded() {
    final id = _productId;
    if (_uid == null ||
        _entitlement != EntitlementState.active ||
        id == null ||
        id.isEmpty ||
        _plans.any((plan) => plan.productId == id) ||
        busy) {
      return;
    }
    unawaited(loadPlans());
  }

  /// The entitlement remembered for the signed-in account, if any. Used only as
  /// the fallback when resolving takes too long.
  EntitlementState? get cachedEntitlement => _cachedEntitlement;

  /// The product behind an active subscription, when known.
  String? get activeProductId => _productId;

  /// Only when the platform provides it reliably.
  DateTime? get expiresAt => _expiresAt;

  List<SubscriptionPlan> get plans => _plans;
  SubscriptionPlan? get trialPlan =>
      _plans.where((plan) => plan.trial != null).firstOrNull;
  String? get trialOffer => trialPlan?.offer;
  SubscriptionPlan? get suggestedPlan =>
      trialPlan ?? SubscriptionPlan.bestValue(_plans) ?? _plans.firstOrNull;
  SubscriptionOperation get operation => _operation;
  bool get busy => _operation != SubscriptionOperation.idle;
  SubscriptionFailure? get lastFailure => _lastFailure;
  bool get hasUser => _uid != null;

  /// Swaps the store provider. Call before [init].
  void useGateway(SubscriptionGateway gateway) {
    if (_initialised) return;
    _gateway = gateway;
  }

  /// Starts listening to store updates and app resumes. Idempotent; needs no
  /// signed-in user. Failures are contained here.
  Future<void> init() async {
    if (_initialised) return;
    _initialised = true;
    try {
      _updates = _gateway.updates.listen(_onUpdate, onError: (Object _) {});
    } catch (_) {
      // The app must start without a store.
    }
    AppLifecycleService.instance.addListener(_onAppResumed);
  }

  void _onAppResumed() {
    if (_uid == null) return;
    if (AppLifecycleService.instance.lastAway < _resumeThreshold) return;
    unawaited(refresh());
  }

  /// Called when an account signs in: shows that account's cached entitlement
  /// at once, then confirms it with the store.
  Future<void> attachUser(String uid) async {
    final attachment = ++_attachment;
    // An introductory offer lookup can still be pending from onboarding.
    // Refresh it in the signed-in context and ignore the old result.
    ++_planRequest;
    if (_operation == SubscriptionOperation.loadingPlans) {
      _operation = SubscriptionOperation.idle;
    }
    _uid = uid;
    _entitlement = EntitlementState.unknown;
    _inactiveConfirmed = false;
    _cachedEntitlement = null;
    _productId = null;
    _expiresAt = null;
    _plans = const [];
    _lastFailure = null;
    notifyListeners();

    final cached = await EntitlementCache.read(uid);
    if (attachment != _attachment || uid != _uid) return;
    if (cached != null) {
      _cachedEntitlement = cached.state;
      // Only if nothing newer arrived while the cache was being read.
      if (_entitlement == EntitlementState.unknown) {
        _entitlement = cached.state;
        _productId = cached.productId;
        _expiresAt = cached.expiresAt;
        _loadActivePlanIfNeeded();
      }
      notifyListeners();
    }

    final held = List<GatewayUpdate>.of(_held);
    _held.clear();
    for (final update in held) {
      _applyUpdate(update);
    }
    await refresh();
  }

  /// Called when the account signs out or changes. Clears this account's
  /// in-memory state and cached entitlement.
  void detachUser() {
    ++_attachment;
    ++_planRequest;
    final leaving = _uid;
    _uid = null;
    _entitlement = EntitlementState.unknown;
    _inactiveConfirmed = false;
    _cachedEntitlement = null;
    _productId = null;
    _expiresAt = null;
    _plans = const [];
    _lastFailure = null;
    _held.clear();
    _checkoutProduct = null;
    _checkoutDecision = null;
    _operation = SubscriptionOperation.idle;
    notifyListeners();
    if (leaving != null) unawaited(EntitlementCache.clear(leaving));
    unawaited(EntitlementCache.clearAll());
  }

  /// Loads plans from the store.
  Future<void> loadPlans() async {
    if (_operation != SubscriptionOperation.idle) return;
    final request = ++_planRequest;
    _operation = SubscriptionOperation.loadingPlans;
    _lastFailure = null;
    notifyListeners();
    PlanLoadResult result;
    try {
      // A stalled catalogue would otherwise block both retry and restore.
      // Limit product lookup only, never an in-progress payment or restore.
      result = await _gateway
          .loadPlans(kSubscriptionProductIds)
          .timeout(const Duration(seconds: 12));
    } catch (_) {
      result = PlanLoadResult.failed(SubscriptionFailureKind.unknown);
    }
    if (request != _planRequest || _operation != SubscriptionOperation.loadingPlans) {
      return;
    }
    _plans = result.plans;
    _lastFailure = _adapt(result.failure);
    _operation = SubscriptionOperation.idle;
    notifyListeners();
  }

  /// Buys [plan]. Ignored while a purchase or restore is running.
  Future<SubscriptionOutcome> purchase(SubscriptionPlan plan) async {
    if (_operation == SubscriptionOperation.purchasing ||
        _operation == SubscriptionOperation.restoring) {
      return const SubscriptionOutcome(SubscriptionOutcomeKind.ignored);
    }
    final uid = _uid;
    _checkoutProduct = plan.productId;
    _checkoutDecision = null;
    _operation = SubscriptionOperation.purchasing;
    _lastFailure = null;
    notifyListeners();
    SubscriptionOutcome outcome;
    try {
      // The Firebase uid is opaque; no email goes to either store (D-9).
      outcome = await _gateway.purchase(plan, accountId: _uid);
    } catch (_) {
      outcome = SubscriptionOutcome.failed(SubscriptionFailureKind.unknown);
    }
    if (uid != _uid || _operation != SubscriptionOperation.purchasing) {
      return const SubscriptionOutcome(SubscriptionOutcomeKind.ignored);
    }
    // A single store batch can contain a pending event and its resolution.
    // The stream has already applied that decision by the time we resume.
    final decision = _checkoutDecision;
    _checkoutProduct = null;
    _checkoutDecision = null;
    if (outcome.kind == SubscriptionOutcomeKind.pending && decision != null) {
      _operation = SubscriptionOperation.idle;
      _loadActivePlanIfNeeded();
      notifyListeners();
      return SubscriptionOutcome(decision);
    }
    return _finish(outcome, productId: plan.productId);
  }

  /// Restores purchases. Runs only on explicit user action; ignored while a
  /// purchase or restore is running.
  Future<SubscriptionOutcome> restore() async {
    if (_operation == SubscriptionOperation.purchasing ||
        _operation == SubscriptionOperation.restoring) {
      return const SubscriptionOutcome(SubscriptionOutcomeKind.ignored);
    }
    _operation = SubscriptionOperation.restoring;
    _lastFailure = null;
    notifyListeners();
    SubscriptionOutcome outcome;
    try {
      outcome = await _gateway.restore();
    } catch (_) {
      outcome = SubscriptionOutcome.failed(SubscriptionFailureKind.unknown);
    }
    return _finish(outcome);
  }

  SubscriptionOutcome _finish(SubscriptionOutcome outcome, {String? productId}) {
    _operation = SubscriptionOperation.idle;
    switch (outcome.kind) {
      case SubscriptionOutcomeKind.success:
        // The gateway can already have supplied the product and end date
        // through its update stream before the operation completes.
        _setEntitlement(
          EntitlementState.active,
          productId: productId,
          expiresAt: productId == null || productId == _productId
              ? _expiresAt
              : null,
        );
      case SubscriptionOutcomeKind.pending:
        _setEntitlement(EntitlementState.pending, productId: productId);
      case SubscriptionOutcomeKind.failed:
        _lastFailure = _adapt(outcome.failure);
      case SubscriptionOutcomeKind.nothingFound:
        // A restore that finds nothing proves nothing about a pending or
        // cached state; it only reports "nothing found".
        break;
      case SubscriptionOutcomeKind.cancelled:
      case SubscriptionOutcomeKind.ignored:
        break;
    }
    notifyListeners();
    return outcome;
  }

  /// Asks the store what is owned now and updates the entitlement. A store that
  /// cannot be reached leaves a known state alone.
  Future<void> refresh() async {
    final uid = _uid;
    final attachment = _attachment;
    if (uid == null || _refreshingAttachment == attachment) return;
    _refreshingAttachment = attachment;
    try {
      final available = await _gateway.isAvailable();
      if (attachment != _attachment || uid != _uid) return;
      if (!available) {
        _settleUnknown();
        return;
      }
      final owned = await _gateway.ownedSubscriptions();
      if (attachment != _attachment || uid != _uid) return;
      if (owned == null) {
        // Not readable passively (iOS) or the store did not answer: keep what
        // is known.
        _settleUnknown();
        return;
      }
      if (owned.isEmpty) {
        // Refund, expiry or revoke: an empty answer after active flips to
        // inactive at once. A pending purchase stays pending.
        if (_entitlement != EntitlementState.pending) {
          _setEntitlement(EntitlementState.inactive);
        }
        return;
      }
      _setEntitlement(
        EntitlementState.active,
        productId: owned.first.productId,
        expiresAt: owned.first.expiresAt,
      );
    } catch (_) {
      // Contained: a failed check never changes what is already known.
    } finally {
      if (_refreshingAttachment == attachment) _refreshingAttachment = null;
    }
  }

  /// Nothing could be learned from the store. A state already known (including
  /// one from the cache) is kept; an unknown one becomes inactive, since
  /// nothing says the person owns anything.
  void _settleUnknown() {
    if (_entitlement == EntitlementState.unknown) {
      _setEntitlement(EntitlementState.inactive, confirmed: false);
    }
  }

  void _onUpdate(GatewayUpdate update) {
    if (_uid == null) {
      _held.add(update);
      return;
    }
    _applyUpdate(update);
  }

  void _applyUpdate(GatewayUpdate update) {
    if (_checkoutProduct != null && update.productId == _checkoutProduct) {
      if (update.state == EntitlementState.active) {
        _checkoutDecision = SubscriptionOutcomeKind.success;
      } else if (update.cancelledPending && _entitlement != EntitlementState.active) {
        _checkoutDecision = SubscriptionOutcomeKind.cancelled;
      }
    }
    if (update.cancelledPending) {
      if (_entitlement == EntitlementState.pending && _productId == update.productId) {
        _setEntitlement(EntitlementState.inactive, confirmed: false);
        // Re-check ownership separately. A cancelled order says nothing
        // about any other subscription in the same store account.
        unawaited(refresh());
      }
      return;
    }
    if (update.failure != null) _lastFailure = _adapt(update.failure);
    _setEntitlement(
      update.state,
      productId: update.productId,
      expiresAt: update.expiresAt,
    );
  }

  /// Offline is reported as offline, not as a store error.
  SubscriptionFailure? _adapt(SubscriptionFailure? failure) {
    if (failure == null) return null;
    final generic =
        failure.kind == SubscriptionFailureKind.unknown ||
        failure.kind == SubscriptionFailureKind.noProducts;
    if (generic && ReachabilityStore.instance.offline) {
      return SubscriptionFailure.of(SubscriptionFailureKind.offline);
    }
    return failure;
  }

  /// Applies a store-derived state, writes the cache, and notifies listeners
  /// only when something changed.
  void _setEntitlement(
    EntitlementState state, {
    String? productId,
    DateTime? expiresAt,
    bool confirmed = true,
  }) {
    final keepsProduct =
        state == EntitlementState.active || state == EntitlementState.pending;
    final nextProduct = keepsProduct ? (productId ?? _productId) : null;
    final nextExpiry = state == EntitlementState.active ? expiresAt : null;
    final confirmedInactive = confirmed && state == EntitlementState.inactive;
    final changed =
        _inactiveConfirmed != confirmedInactive ||
        _entitlement != state ||
        _productId != nextProduct ||
        _expiresAt != nextExpiry;
    _entitlement = state;
    _inactiveConfirmed = confirmedInactive;
    _productId = nextProduct;
    _expiresAt = nextExpiry;
    _persist();
    _loadActivePlanIfNeeded();
    if (changed) notifyListeners();
  }

  void _persist() {
    final uid = _uid;
    if (uid == null || _entitlement == EntitlementState.unknown) return;
    _cachedEntitlement = _entitlement;
    unawaited(
      EntitlementCache.write(
        uid,
        CachedEntitlement(
          state: _entitlement,
          verifiedAt: DateTime.now(),
          productId: _productId,
          expiresAt: _expiresAt,
        ),
      ),
    );
  }

  @override
  void dispose() {
    AppLifecycleService.instance.removeListener(_onAppResumed);
    unawaited(_updates?.cancel());
    unawaited(_gateway.dispose());
    super.dispose();
  }
}
