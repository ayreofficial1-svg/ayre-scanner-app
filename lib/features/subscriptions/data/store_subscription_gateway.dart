import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart'
    show PurchaseStateWrapper, RecurrenceMode;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart'
    show SK2Product, SK2SubscriptionOfferPaymentMode, SK2SubscriptionOfferType;
import 'package:in_app_purchase_storekit/store_kit_wrappers.dart'
    show SKProductDiscountPaymentMode;

import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_config.dart';

import 'subscription_gateway.dart';

/// [SubscriptionGateway] on Flutter's official `in_app_purchase` plugin (D-1).
///
/// Platform-specific product details supply the billing interval, renewal
/// price and trial terms. The original product is used for checkout.
///
/// Platform notes:
///  * Android: owned subscriptions are read by asking the store to restore
///    (silent, no prompt); the result arrives on the purchase stream.
///  * iOS: owned subscriptions cannot be read passively. Restore runs only when
///    the person taps it, because it may prompt for the Apple ID. Passive
///    resolution relies on the transaction updates delivered at start-up.
class StoreSubscriptionGateway implements SubscriptionGateway {
  StoreSubscriptionGateway({this._store});

  final InAppPurchase? _store;
  InAppPurchase get _iap => _store ?? InAppPurchase.instance;

  /// Synchronous so the service has applied an update before the purchase is
  /// completed with the store.
  final StreamController<GatewayUpdate> _updates =
      StreamController<GatewayUpdate>.broadcast(sync: true);

  StreamSubscription<List<PurchaseDetails>>? _storeSub;
  bool _started = false;

  Completer<List<PurchaseDetails>>? _batchWaiter;
  Completer<SubscriptionOutcome>? _purchaseWaiter;
  String? _purchaseProductId;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Subscribing here (the service reads this at start-up) means purchases that
  /// finish while the app was closed, pending approvals and renewals are
  /// received, not only those made while the paywall is open.
  @override
  Stream<GatewayUpdate> get updates {
    _start();
    return _updates.stream;
  }

  void _start() {
    if (_started || !_supported) return;
    _started = true;
    try {
      _storeSub = _iap.purchaseStream.listen(
        _onPurchases,
        onError: (Object error) {
          debugPrint('Store purchase stream error.');
        },
      );
    } catch (_) {
      _started = false;
    }
  }

  @override
  Future<bool> isAvailable() async {
    if (!_supported) return false;
    try {
      return await _iap.isAvailable();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<PlanLoadResult> loadPlans(Set<String> productIds) async {
    if (!await isAvailable()) {
      return PlanLoadResult.failed(SubscriptionFailureKind.storeUnavailable);
    }
    try {
      final response = await _iap.queryProductDetails(productIds);
      if (response.notFoundIDs.isNotEmpty) {
        // Product IDs only: no personal data.
        debugPrint('Store products not found: ${response.notFoundIDs}');
      }
      if (response.productDetails.isEmpty) {
        return PlanLoadResult.failed(
          response.error == null
              ? SubscriptionFailureKind.noProducts
              : SubscriptionFailureKind.unknown,
        );
      }
      // Google Play can return a base plan and a separate eligible offer
      // for that same plan. Retain the trial's exact product/offer token.
      final plans = <String, SubscriptionPlan>{};
      for (final details in response.productDetails) {
        final plan = await _readPlan(details);
        final previous = plans[plan.selectionId];
        if (previous == null || previous.trial == null && plan.trial != null) {
          plans[plan.selectionId] = plan;
        }
      }
      return PlanLoadResult.plans(plans.values.toList(growable: false));
    } catch (_) {
      return PlanLoadResult.failed(SubscriptionFailureKind.unknown);
    }
  }

  Future<SubscriptionPlan> _readPlan(ProductDetails product) async {
    var price = product.price;
    var rawPrice = product.rawPrice;
    var currency = product.currencyCode;
    String? basePlanId;
    int? billingCycles;
    _StorePeriod? period;
    _StorePeriod? trial;
    final introductory = <String>[];
    if (product is GooglePlayProductDetails) {
      final index = product.subscriptionIndex;
      final offers = product.productDetails.subscriptionOfferDetails;
      if (offers != null && index != null && index < offers.length &&
          offers[index].pricingPhases.isNotEmpty) {
        final offer = offers[index];
        basePlanId = offer.basePlanId;
        final phases = offer.pricingPhases;
        // ProductDetails.price is the *first* phase, often zero.
        final recurring = phases.last;
        billingCycles = switch (recurring.recurrenceMode) {
          RecurrenceMode.infiniteRecurring => null,
          RecurrenceMode.finiteRecurring => recurring.billingCycleCount,
          RecurrenceMode.nonRecurring => 1,
        };
        price = recurring.formattedPrice;
        rawPrice = recurring.priceAmountMicros / 1000000;
        currency = recurring.priceCurrencyCode;
        period = _StorePeriod.parse(recurring.billingPeriod);
        for (final phase in phases.take(phases.length - 1)) {
          final interval = _StorePeriod.parse(phase.billingPeriod);
          if (interval == null) continue;
          final cycles = phase.billingCycleCount;
          if (phase.priceAmountMicros == 0 && phase == phases.first) {
            trial = interval.repeated(cycles);
          } else {
            introductory.add(
              '${phase.formattedPrice}/${interval.label}'
              '${cycles > 0 ? ' for ${interval.repeated(cycles).duration}' : ''}',
            );
          }
        }
      }
    } else if (product is AppStoreProduct2Details) {
      final info = product.sk2Product.subscription;
      if (info != null) {
        final renewal = info.subscriptionPeriod;
        period = _StorePeriod(renewal.value, renewal.unit.name);
        for (final offer in info.promotionalOffers) {
          if (offer.type == SK2SubscriptionOfferType.introductory &&
              offer.paymentMode == SK2SubscriptionOfferPaymentMode.freeTrial) {
            trial = _StorePeriod(
              offer.period.value, offer.period.unit.name,
            ).repeated(offer.periodCount);
            break;
          }
        }
      }
    } else if (product is AppStoreProductDetails) {
      final renewal = product.skProduct.subscriptionPeriod;
      if (renewal != null && renewal.numberOfUnits > 0) {
        period = _StorePeriod(renewal.numberOfUnits, renewal.unit.name);
      }
      final offer = product.skProduct.introductoryPrice;
      // StoreKit 1 spells the enum value "freeTrail".
      if (offer != null &&
          offer.paymentMode == SKProductDiscountPaymentMode.freeTrail) {
        final length = offer.subscriptionPeriod;
        trial = _StorePeriod(
          length.numberOfUnits, length.unit.name,
        ).repeated(offer.numberOfPeriods);
      }
    }
    if (trial != null && product is! GooglePlayProductDetails) {
      // An App Store introductory offer can be configured but unavailable
      // to this Apple ID. Never promise it on an inconclusive response.
      try {
        if (!await SK2Product.isIntroductoryOfferEligible(product.id)) {
          trial = null;
        }
      } catch (_) {
        trial = null;
      }
    }
    return SubscriptionPlan(
      productId: product.id,
      basePlanId: basePlanId,
      title: product.title,
      price: price,
      rawPrice: rawPrice,
      currencyCode: currency,
      period: period?.label,
      billingMonths: period?.months,
      billingDays: period?.days,
      billingCycles: billingCycles,
      trial: trial != null && trial.count > 0
          ? '${trial.count}-${trial.unit} free trial'
          : null,
      introductoryPrice: introductory.isEmpty ? null : introductory.join(', then '),
      platformProduct: product,
    );
  }

  @override
  Future<SubscriptionOutcome> purchase(
    SubscriptionPlan plan, {
    String? accountId,
  }) async {
    final product = plan.platformProduct;
    if (product is! ProductDetails) {
      return SubscriptionOutcome.failed(
        SubscriptionFailureKind.itemUnavailable,
      );
    }
    if (!await isAvailable()) {
      return SubscriptionOutcome.failed(SubscriptionFailureKind.storeUnavailable);
    }
    if (_purchaseWaiter != null) {
      return const SubscriptionOutcome(SubscriptionOutcomeKind.ignored);
    }
    _start();
    final waiter = Completer<SubscriptionOutcome>();
    _purchaseWaiter = waiter;
    _purchaseProductId = plan.productId;
    try {
      final started = await _iap.buyNonConsumable(
        // An opaque id only; never an email.
        purchaseParam: PurchaseParam(
          productDetails: product,
          applicationUserName: accountId,
        ),
      );
      if (!started && !waiter.isCompleted) {
        waiter.complete(
          SubscriptionOutcome.failed(SubscriptionFailureKind.itemUnavailable),
        );
      }
    } catch (_) {
      if (!waiter.isCompleted) {
        waiter.complete(
          SubscriptionOutcome.failed(SubscriptionFailureKind.unknown),
        );
      }
    }
    final outcome = await waiter.future;
    _purchaseWaiter = null;
    _purchaseProductId = null;
    return outcome;
  }

  @override
  Future<SubscriptionOutcome> restore() async {
    if (!await isAvailable()) {
      return SubscriptionOutcome.failed(SubscriptionFailureKind.storeUnavailable);
    }
    final batch = await _restoreBatch(const Duration(seconds: 30));
    if (batch == null) {
      return SubscriptionOutcome.failed(SubscriptionFailureKind.unknown);
    }
    final owned = _owned(batch);
    if (owned.isEmpty &&
        batch.any(
          (d) =>
              d is GooglePlayPurchaseDetails &&
              kSubscriptionProductIds.contains(d.productID) &&
              _status(d) == PurchaseStatus.pending,
        )) {
      return const SubscriptionOutcome(SubscriptionOutcomeKind.pending);
    }
    return SubscriptionOutcome(
      owned.isEmpty
          ? SubscriptionOutcomeKind.nothingFound
          : SubscriptionOutcomeKind.success,
    );
  }

  @override
  Future<List<OwnedSubscription>?> ownedSubscriptions() async {
    // iOS: never restored silently (it can raise an Apple ID prompt).
    if (!_isAndroid) return null;
    final batch = await _restoreBatch(const Duration(seconds: 8));
    if (batch == null) return null;
    return _owned(batch)
        .map((d) => OwnedSubscription(productId: d.productID))
        .toList();
  }

  /// Asks the store to restore and waits for the batch that answers.
  Future<List<PurchaseDetails>?> _restoreBatch(Duration timeout) async {
    if (!_supported) return null;
    _start();
    if (_batchWaiter != null) {
      try {
        return await _batchWaiter!.future.timeout(timeout);
      } catch (_) {
        return null;
      }
    }
    final waiter = Completer<List<PurchaseDetails>>();
    _batchWaiter = waiter;
    try {
      await _iap.restorePurchases();
      return await waiter.future.timeout(timeout);
    } catch (_) {
      return null;
    } finally {
      if (identical(_batchWaiter, waiter)) _batchWaiter = null;
    }
  }

  // Play's restore query labels every returned row "restored", including
  // orders still awaiting payment. Keep the raw status for batch matching,
  // but use the underlying purchase state for entitlement and checkout.
  PurchaseStatus _status(PurchaseDetails details) {
    if (details is GooglePlayPurchaseDetails &&
        details.status == PurchaseStatus.restored) {
      return switch (details.billingClientPurchase.purchaseState) {
        PurchaseStateWrapper.pending => PurchaseStatus.pending,
        PurchaseStateWrapper.purchased => PurchaseStatus.restored,
        _ => PurchaseStatus.error,
      };
    }
    return details.status;
  }

  List<PurchaseDetails> _owned(List<PurchaseDetails> batch) =>
      batch.where((details) {
        final status = _status(details);
        return kSubscriptionProductIds.contains(details.productID) &&
            (status == PurchaseStatus.purchased ||
                status == PurchaseStatus.restored);
      }).toList();

  Future<void> _onPurchases(List<PurchaseDetails> batch) async {
    // A cancellation listener may start a fresh ownership check. Its
    // waiter cannot be satisfied by the event that started that check.
    final waiter = _batchWaiter;
    for (final details in batch) {
      final configured = kSubscriptionProductIds.contains(details.productID);
      final status = _status(details);
      // Play can cancel or reject a checkout without creating any order.
      // Only resolve the active request, never a persisted pending purchase.
      final noOrder =
          _isAndroid &&
          batch.length == 1 &&
          details.productID.isEmpty &&
          (status == PurchaseStatus.canceled || status == PurchaseStatus.error);
      final forPurchase =
          _purchaseWaiter != null &&
          (details.productID == _purchaseProductId || noOrder);
      SubscriptionOutcome? outcome;

      switch (status) {
        case PurchaseStatus.pending:
          if (configured) {
            _updates.add(
              GatewayUpdate(
                state: EntitlementState.pending,
                productId: details.productID,
              ),
            );
          }
          if (forPurchase) {
            outcome = const SubscriptionOutcome(SubscriptionOutcomeKind.pending);
          }
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (configured) {
            // Applied (synchronously) before the purchase is completed below.
            _updates.add(
              GatewayUpdate(
                state: EntitlementState.active,
                productId: details.productID,
              ),
            );
          }
          if (forPurchase) {
            outcome = const SubscriptionOutcome(SubscriptionOutcomeKind.success);
          }
        case PurchaseStatus.canceled:
          if (configured) {
            _updates.add(GatewayUpdate.cancelled(details.productID));
          }
          if (forPurchase) {
            outcome = const SubscriptionOutcome(
              SubscriptionOutcomeKind.cancelled,
            );
          }
        case PurchaseStatus.error:
          if (forPurchase) {
            outcome = SubscriptionOutcome.failed(_kindOf(details.error));
          }
      }

      // Completing also acknowledges Android purchases; an unacknowledged
      // Android purchase is refunded by Google after a few days.
      if (details.pendingCompletePurchase &&
          (details is! GooglePlayPurchaseDetails ||
              details.billingClientPurchase.purchaseState ==
                  PurchaseStateWrapper.purchased)) {
        try {
          await _iap.completePurchase(details);
        } catch (_) {
          debugPrint('Could not complete a store purchase.');
        }
      }

      if (outcome != null && !(_purchaseWaiter?.isCompleted ?? true)) {
        _purchaseWaiter!.complete(outcome);
      }
    }

    if (waiter != null &&
        !waiter.isCompleted &&
        (batch.isEmpty || batch.any((d) => d.status == PurchaseStatus.restored))) {
      waiter.complete(batch);
    }
  }

  SubscriptionFailureKind _kindOf(IAPError? error) {
    final text = '${error?.code ?? ''} ${error?.message ?? ''}'.toLowerCase();
    if (text.contains('unavailable')) {
      return SubscriptionFailureKind.itemUnavailable;
    }
    if (text.contains('declin') || text.contains('payment')) {
      return SubscriptionFailureKind.declined;
    }
    return SubscriptionFailureKind.unknown;
  }

  @override
  Future<void> dispose() async {
    await _storeSub?.cancel();
    _storeSub = null;
    _started = false;
    await _updates.close();
  }
}

class _StorePeriod {
  const _StorePeriod(this.count, this.unit);

  final int count;
  final String unit;

  static _StorePeriod? parse(String iso) {
    final match = RegExp(r'^P([1-9]\d*)([DWMY])$').firstMatch(iso);
    if (match == null) return null;
    const units = {'D': 'day', 'W': 'week', 'M': 'month', 'Y': 'year'};
    return _StorePeriod(int.parse(match[1]!), units[match[2]]!);
  }

  _StorePeriod repeated(int cycles) =>
      _StorePeriod(count * (cycles > 0 ? cycles : 1), unit);

  String get label => count == 1 ? unit : duration;
  String get duration => '$count $unit${count == 1 ? '' : 's'}';
  int? get months => switch (unit) {
    'month' => count,
    'year' => count * 12,
    _ => null,
  };
  int? get days => switch (unit) {
    'day' => count,
    'week' => count * 7,
    _ => null,
  };
}
