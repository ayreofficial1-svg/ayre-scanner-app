import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:ayre_scanner/features/settings/settings_store.dart';

/// Feedback belongs to the committed action, never to a rebuild, touch-down,
/// or animation tick. The platform chooses the pattern and device support.
abstract final class AppHaptics {
  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  static final _sinceSelection = Stopwatch();

  static void selection(BuildContext context) {
    if (!_enabled(context)) return;
    // Coalesce rapid detents without queuing a buzz after the gesture.
    if (_sinceSelection.isRunning && _sinceSelection.elapsedMilliseconds < 80) {
      return;
    }
    _sinceSelection
      ..reset()
      ..start();
    unawaited(_play(HapticFeedback.selectionClick));
  }

  static void success(BuildContext context) {
    if (_enabled(context)) unawaited(_play(HapticFeedback.successNotification));
  }

  static void error(BuildContext context) {
    if (_enabled(context)) unawaited(_play(HapticFeedback.errorNotification));
  }

  // A request may finish after switching tabs, leaving a route or backgrounding.
  static bool _enabled(BuildContext context) =>
      supported &&
      SettingsStore.instance.haptics &&
      context.mounted &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
      TickerMode.getValuesNotifier(context).value.enabled &&
      ModalRoute.isCurrentOf(context) != false;

  static Future<void> _play(Future<void> Function() feedback) async {
    try {
      await feedback();
    } on MissingPluginException {
      // Visual feedback is always available.
    } on PlatformException {
      // Optional device feedback must never fail the user's action.
    }
  }
}
