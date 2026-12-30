import 'dart:async';

import 'package:ayre_scanner/features/subscriptions/data/store_subscription_gateway.dart';
import 'package:ayre_scanner/features/subscriptions/models/subscription_models.dart';
import 'package:ayre_scanner/features/subscriptions/subscription_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart'
    show PurchaseStateWrapper, PurchaseWrapper;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

final _productId = kSubscriptionProductIds.first;
final _plan = SubscriptionPlan(
  productId: _productId,
  title: 'Test',
  price: '₹999',
  platformProduct: ProductDetails(
    id: _productId,
    title: 'Test',
    description: 'Test',
    price: '₹999',
    rawPrice: 999,
    currencyCode: 'INR',
  ),
);

class _Store extends Fake implements InAppPurchase {
  final events = StreamController<List<PurchaseDetails>>.broadcast(sync: true);
  final completed = <PurchaseDetails>[];
  List<PurchaseDetails> restoreRows = [];
  List<List<PurchaseDetails>> checkoutEvents = [];
  int restoreCalls = 0;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => events.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restoreCalls++;
    events.add(restoreRows);
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    checkoutEvents.forEach(events.add);
    return true;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completed.add(purchase);
  }
}

GooglePlayPurchaseDetails _play(PurchaseStateWrapper state) =>
    GooglePlayPurchaseDetails.fromPurchase(
      PurchaseWrapper(
        orderId: 'order',
        packageName: 'test',
        purchaseTime: 0,
        purchaseToken: 'token',
        signature: '',
        products: [_productId],
        isAutoRenewing: true,
        originalJson: '{}',
        isAcknowledged: false,
        purchaseState: state,
      ),
    ).single;

PurchaseDetails _row(PurchaseStatus status, {String product = ''}) =>
    PurchaseDetails(
      purchaseID: '',
      productID: product,
      status: status,
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: '',
        source: 'test',
      ),
      transactionDate: null,
    );

void main() {
  const timeout = Duration(seconds: 2);
  late _Store store;
  late StoreSubscriptionGateway gateway;
  late List<GatewayUpdate> updates;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    store = _Store();
    gateway = StoreSubscriptionGateway(store: store);
    updates = [];
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await gateway.dispose();
    await store.events.close();
  });

  test('Play restore keeps unpaid orders pending and unacknowledged', () async {
    gateway.updates.listen(updates.add);
    // The Android plugin overwrites the status on every restored row.
    final order = _play(PurchaseStateWrapper.pending)
      ..status = PurchaseStatus.restored;
    expect(order.pendingCompletePurchase, isTrue);
    store.restoreRows = [order];
    expect(await gateway.ownedSubscriptions().timeout(timeout), isEmpty);
    expect(
      (await gateway.restore().timeout(timeout)).kind,
      SubscriptionOutcomeKind.pending,
    );
    expect(updates.map((u) => u.state), [
      EntitlementState.pending,
      EntitlementState.pending,
    ]);
    expect(store.completed, isEmpty);
  });

  test('Play completes an order only once payment arrives', () async {
    gateway.updates.listen(updates.add);
    store.checkoutEvents = [
      [_play(PurchaseStateWrapper.pending)],
    ];
    expect(
      (await gateway.purchase(_plan).timeout(timeout)).kind,
      SubscriptionOutcomeKind.pending,
    );
    expect(store.completed, isEmpty);
    store.events.add([_row(PurchaseStatus.canceled)]);
    expect(updates.single.state, EntitlementState.pending);
    final paid = _play(PurchaseStateWrapper.purchased)
      ..status = PurchaseStatus.restored;
    store.restoreRows = [paid];
    final owned = await gateway.ownedSubscriptions().timeout(timeout);
    expect(owned!.single.productId, _productId);
    expect(updates.last.state, EntitlementState.active);
    expect(store.completed, [paid]);
  });

  for (final (status, expected) in [
    (PurchaseStatus.canceled, SubscriptionOutcomeKind.cancelled),
    (PurchaseStatus.error, SubscriptionOutcomeKind.failed),
  ]) {
    test('Play resolves active checkout for $status with no order', () async {
      gateway.updates.listen(updates.add);
      store.checkoutEvents = [
        [_row(status)],
      ];
      expect((await gateway.purchase(_plan).timeout(timeout)).kind, expected);
      expect(updates, isEmpty);
      expect(store.completed, isEmpty);
    });
  }

  test('iOS keeps explicit restoration and product matching', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    gateway.updates.listen(updates.add);
    expect(await gateway.ownedSubscriptions(), isNull);
    expect(store.restoreCalls, 0);
    store.checkoutEvents = [
      [_row(PurchaseStatus.canceled)],
      [_row(PurchaseStatus.purchased, product: _productId)],
    ];
    expect(
      (await gateway.purchase(_plan).timeout(timeout)).kind,
      SubscriptionOutcomeKind.success,
    );
    final restored = _row(PurchaseStatus.restored, product: _productId)
      ..pendingCompletePurchase = true;
    store.restoreRows = [restored];
    expect(
      (await gateway.restore().timeout(timeout)).kind,
      SubscriptionOutcomeKind.success,
    );
    expect(updates.map((u) => u.state), [
      EntitlementState.active,
      EntitlementState.active,
    ]);
    expect(store.completed, [restored]);
  });
}
