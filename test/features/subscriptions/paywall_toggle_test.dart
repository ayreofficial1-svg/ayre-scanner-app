import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/features/subscriptions/testing/paywall_test_switch.dart';
import 'package:ayre_scanner/features/subscriptions/testing/paywall_toggle_row.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

void main() {
  testWidgets('Testing row toggles the paywall and saves the device setting', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final paywall = PaywallTestSwitch.instance;
    await paywall.load();
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: PaywallTestingGroup()),
      ),
    );

    final row = find.byType(SettingRow);
    bool isOn() => tester.widget<AyreSwitch>(find.byType(AyreSwitch)).value;
    expect(tester.widget<SettingRow>(row).title, 'Paywall');
    expect(isOn(), isTrue);

    for (final enabled in [false, true]) {
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(isOn(), enabled);
      expect(paywall.enabled, enabled);
      expect(preferences.getBool('testing_paywall_enabled'), enabled);
    }
  });

  test('a previously disabled paywall stays disabled on startup', () async {
    SharedPreferences.setMockInitialValues({'testing_paywall_enabled': false});
    final paywall = PaywallTestSwitch.instance;
    await paywall.load();
    expect(paywall.enabled, isFalse);
  });
}
