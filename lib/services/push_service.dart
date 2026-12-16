import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../learning/daily_concepts.dart';
import '../theme/app_theme.dart';
import 'api_service.dart';
import 'app_lifecycle.dart';
import 'auth_service.dart';
import 'firebase_bootstrap.dart';
import 'notification_copy.dart';
import 'recommendation_access.dart';
import 'settings_store.dart';

/// Push notifications (Firebase Cloud Messaging).
///
/// This plugs into the app's existing alert system rather than running a
/// second one:
///
///  * **Background / terminated** — the OS shows the notification itself (the
///    backend sends an FCM `notification` payload). Four kinds arrive, told
///    apart by the `type` in the message data:
///      - `signal`        a new pick → tap opens Home, scrolled to Signals. The Alerts
///                        list fills in through the [SeenSignalsStore] diff
///                        when Signals loads, so there is no duplicate entry.
///      - `signal_update` an already-announced pick that changed → tap opens
///                        Home (Signals) and the change is added to Alerts.
///      - `exit`          a call to exit a pick (`symbol`, `profit`,
///                        `exit_price`) → tap opens the Alerts screen, where
///                        the entry is added.
///    A push of the retired `entry_reached` type (from an older backend) is
///    ignored: nothing is recorded or shown for it.
///  * **Foreground** — FCM shows nothing while the app is open, so the message
///    is recorded straight into [NotificationLog] (the list behind Home's
///    bell) and surfaced as an in-app banner.
///  * **Preferences** — the Settings switches decide what is registered with
///    the backend. "Push notifications" off unregisters the device; "New
///    signal alerts" off keeps the device registered but opts it out of
///    signal pushes (see `signals` in the register call).
///
///  * **Locked recommendations** — while the paywall applies and there is no
///    subscription, the device registers with `signals: false`, pick and exit
///    pushes leave no banner or log entry, and an exit tap opens Home.
///
/// Everything here degrades to a no-op. If Firebase isn't configured for this
/// build (no `google-services.json` / `GoogleService-Info.plist`), or the
/// platform has no FCM (desktop, web), [init] returns quietly and the rest of
/// the app behaves exactly as it did before push existed.
class PushService extends ChangeNotifier {
  PushService._();

  static final PushService instance = PushService._();

  /// Owned here (and handed to `MaterialApp` in main.dart) so a notification
  /// tap can dismiss whatever is on top of the tab shell before switching tab.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Owned here so a foreground message can show a banner without a
  /// BuildContext.
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Bumps when the user taps a notification that should land on Signals.
  /// `HomeShell` listens and switches tab.
  final ValueNotifier<int> openSignalsRequests = ValueNotifier<int>(0);

  /// Bumps when the user taps a notification that should land on the Alerts
  /// screen (exit calls). `HomeShell` listens and opens it.
  final ValueNotifier<int> openAlertsRequests = ValueNotifier<int>(0);
  final ValueNotifier<int> openDailyConceptRequests = ValueNotifier<int>(0);

  static const _learningChannel = MethodChannel('investee/daily_learning');

  bool _started = false;
  bool _available = false;
  bool _permissionChecked = false;
  bool _denied = false;
  bool _pendingOpenSignals = false;
  bool _pendingOpenAlerts = false;
  bool _pendingOpenDailyConcept = false;
  String? _token;
  String? _lastSynced;

  /// True when this build can receive push at all.
  bool get available => _available;

  /// True when push is wanted but the OS permission was refused, so Settings
  /// can point the user at the system settings instead of a dead switch.
  bool get permissionDenied => _denied;

  bool get dailyReminderAvailable => !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

  bool consumePendingOpenDailyConcept() {
    final pending = _pendingOpenDailyConcept;
    _pendingOpenDailyConcept = false;
    return pending;
  }

  Future<T?> _learningCall<T>(String method, [Object? args]) async {
    if (!dailyReminderAvailable) return null;
    try {
      return await _learningChannel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<TimeOfDay?> getDailyReminderTime() async {
    final result = await _learningCall<Map<Object?, Object?>>('getReminderTime');
    final hour = result?['hour'];
    final minute = result?['minute'];
    if (hour is! int || hour < 0 || hour > 23 ||
        minute is! int || minute < 0 || minute > 59) {
      return null;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  // Only bundled public titles cross the channel. Android can then show
  // the right topic even after a reboot or several days away from the app.
  Future<void> _syncDailyTopics() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await _learningCall<bool>('setDailyTopics', {
      'startDay': dailyStartDay,
      'titles': [for (final concept in dailyConcepts) concept.headline],
    });
  }

  Future<bool> setDailyReminderTime(TimeOfDay time) async {
    await _syncDailyTopics();
    return await _learningCall<bool>('setReminderTime', {
      'hour': time.hour,
      'minute': time.minute,
    }) == true;
  }

  Future<bool> cancelDailyReminder() async =>
      await _learningCall<bool>('cancelReminder') == true;

  Future<void> _consumeNativeDailyConcept() async {
    if (await _learningCall<bool>('consumeOpen') == true) {
      _requestOpenDailyConcept();
    }
  }

  void _requestOpenDailyConcept() {
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _pendingOpenDailyConcept = true;
    openDailyConceptRequests.value++;
  }

  /// A tap that arrived before `HomeShell` existed (cold start). The shell
  /// consumes it on first build.
  bool consumePendingOpenSignals() {
    final pending = _pendingOpenSignals;
    _pendingOpenSignals = false;
    return pending;
  }

  /// Same as [consumePendingOpenSignals], for the Alerts screen.
  bool consumePendingOpenAlerts() {
    final pending = _pendingOpenAlerts;
    _pendingOpenAlerts = false;
    return pending;
  }

  /// Call once after [SettingsStore.load] has completed.
  Future<void> init() async {
    if (_started) return;
    _started = true;

    if (dailyReminderAvailable) {
      _learningChannel.setMethodCallHandler((call) async {
        if (call.method == 'dailyConceptOpened') {
          await _consumeNativeDailyConcept();
        }
      });
      unawaited(_consumeNativeDailyConcept());
      unawaited(_syncDailyTopics());
      AppLifecycleService.instance.addListener(_onDailyReminderResume);
    }

    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    // Firebase is normally already initialised by authentication at startup;
    // this is idempotent.
    if (!await FirebaseBootstrap.ensureInitialised()) {
      // No Firebase config in this build. Push stays off; nothing else cares.
      debugPrint('Push disabled — Firebase is not configured.');
      return;
    }

    _available = true;
    final messaging = FirebaseMessaging.instance;

    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpened);
    messaging.onTokenRefresh.listen((token) {
      _token = token;
      unawaited(_sync());
    });

    SettingsStore.instance.addListener(_onSettingsChanged);
    // Whether this device is registered for pick pushes follows the access to
    // recommendations, so a change re-registers.
    RecommendationAccess.instance.addListener(_onAccessChanged);
    // A registration that failed offline is retried whenever the app returns.
    AppLifecycleService.instance.addListener(_onResumed);

    // The notification that launched the app from a terminated state.
    final initial = await messaging.getInitialMessage();
    if (initial != null) _onMessageOpened(initial);

    // Push registration only happens while someone is signed in.
    AuthService.instance.phase.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  bool get _signedIn => AuthService.instance.phase.value == AuthPhase.signedIn;

  void _onDailyReminderResume() => unawaited(_consumeNativeDailyConcept());

  void _onAuthChanged() {
    if (!_signedIn) return;
    // A different account may now own this device: register again.
    _lastSynced = null;
    if (SettingsStore.instance.pushEnabled && !_permissionChecked) {
      unawaited(_enable());
    } else {
      unawaited(_sync());
    }
  }

  /// Best-effort removal of this device's token, called just before sign out
  /// (while the sign-in is still valid).
  Future<void> unregisterForSignOut() async {
    final token = _token;
    if (!_available || token == null) return;
    final ok = await ApiService.unregisterDevice(token);
    if (ok) _lastSynced = 'off|$token';
  }

  // ── Registration ─────────────────────────────────────────────────────────

  Future<void> _enable() async {
    _permissionChecked = true;
    final messaging = FirebaseMessaging.instance;
    try {
      // Shows the system prompt on Android 13+ and iOS; a no-op grant on older
      // Android.
      final settings = await messaging.requestPermission();
      final denied = settings.authorizationStatus == AuthorizationStatus.denied;
      if (denied != _denied) {
        _denied = denied;
        notifyListeners();
      }
      if (denied) return;
      _token = await messaging.getToken();
    } catch (e) {
      // On iOS the APNs token can arrive after the first call; onTokenRefresh
      // covers that case, so a failure here is not fatal.
      debugPrint('Push token unavailable: $e');
    }
    await _sync();
  }

  void _onSettingsChanged() {
    if (!_signedIn) return;
    final settings = SettingsStore.instance;
    if (settings.pushEnabled && !_permissionChecked) {
      unawaited(_enable());
    } else {
      unawaited(_sync());
    }
  }

  void _onAccessChanged() {
    if (_signedIn) unawaited(_sync());
  }

  /// True while recommendations are locked on this device.
  bool get _recommendationsLocked => RecommendationAccess.instance.isLocked;

  void _onResumed() {
    if (_signedIn) unawaited(_sync());
  }

  /// Brings the backend's record of this device in line with Settings. Cheap
  /// to call repeatedly: it does nothing unless something actually changed
  /// since the last successful sync.
  Future<void> _sync() async {
    final token = _token;
    if (!_available || token == null || !_signedIn) return;

    final settings = SettingsStore.instance;
    final wantPush = settings.pushEnabled && !_denied;
    final access = RecommendationAccess.instance;
    // While the entitlement is still being worked out, keep whatever is
    // registered; the access listener syncs again once it is known.
    if (wantPush && access.isResolving) return;
    // New-pick and revised-pick pushes only for devices that may have them.
    final signals = settings.newSignalAlerts && access.isUnlocked;
    final signature = wantPush ? '$token|$signals' : 'off|$token';
    if (signature == _lastSynced) return;

    final ok = wantPush
        ? await ApiService.registerDevice(
            token: token,
            platform: defaultTargetPlatform == TargetPlatform.iOS
                ? 'ios'
                : 'android',
            signals: signals,
          )
        : await ApiService.unregisterDevice(token);
    if (ok) _lastSynced = signature;
  }

  // ── Incoming messages ────────────────────────────────────────────────────

  static const _typeSignal = 'signal';
  static const _typeRevised = 'signal_update';
  static const _typeExit = 'exit';
  static const _typeDailyConcept = 'daily_concept';
  /// Retired push type; messages of this type are ignored.
  static const _typeEntryReached = 'entry_reached';

  /// Turns a push into an Alerts entry. The wording the backend put in the
  /// notification is used as-is, so the list matches what the phone showed;
  /// the app's own copy only fills in if that text is missing.
  Notice? _noticeFrom(RemoteMessage message) {
    final data = message.data;
    final type = data['type']?.toString();
    final title = message.notification?.title?.trim() ?? '';
    final body = message.notification?.body?.trim() ?? '';
    final symbol = (data['symbol'] ?? '').toString().trim().toUpperCase();

    // While recommendations are locked, a pick or exit push leaves no notice,
    // no banner and no log entry. Custom messages are unaffected.
    if (_recommendationsLocked &&
        (type == _typeSignal || type == _typeRevised || type == _typeExit)) {
      return null;
    }

    switch (type) {
      case _typeSignal:
      case _typeRevised:
        if (symbol.isEmpty) return null;
        final name = data['stock_name']?.toString().trim() ?? '';
        final fallback = NotificationCopy.signal(
          stock: name.isEmpty ? symbol : name,
          revised: type == _typeRevised,
          potentialReturnPct: NotificationCopy.parseAmount(
            data['potential_return_pct'],
          ),
        );
        return Notice(
          kind: type == _typeSignal ? NoticeKind.signal : NoticeKind.revised,
          title: title.isNotEmpty ? title : fallback.title,
          body: body.isNotEmpty ? body : fallback.body,
          at: DateTime.now(),
        );

      case _typeEntryReached:
        // Retired: an in-flight push from an older backend must not turn
        // into a general alert.
        return null;

      case _typeExit:
        if (title.isNotEmpty && body.isNotEmpty) {
          return Notice(
            kind: NoticeKind.exit,
            title: title,
            body: body,
            at: DateTime.now(),
          );
        }
        final profit = NotificationCopy.parseAmount(data['profit']);
        if (symbol.isEmpty || profit == null || !profit.isFinite) return null;
        final copy = NotificationCopy.exitSignal(
          stock: symbol,
          profit: profit,
        );
        return Notice(
          kind: NoticeKind.exit,
          title: copy.title,
          body: copy.body,
          at: DateTime.now(),
        );
    }

    if (title.isEmpty) return null;
    return Notice(
      kind: NoticeKind.general,
      title: title,
      body: body,
      at: DateTime.now(),
    );
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    if (message.data['type']?.toString() == _typeDailyConcept) {
      if (_signedIn && SettingsStore.instance.pushEnabled) {
        _showBanner(
          Notice(
            kind: NoticeKind.general,
            title: 'Your one-minute lesson',
            body: 'Open Investee for today’s concept.',
            at: DateTime.now(),
          ),
          onOpen: _requestOpenDailyConcept,
        );
      }
      return;
    }
    final notice = _noticeFrom(message);
    if (notice == null) return;

    final settings = SettingsStore.instance;
    if (!settings.pushEnabled) return;
    final isSignalKind =
        notice.kind == NoticeKind.signal || notice.kind == NoticeKind.revised;
    if (isSignalKind && !settings.newSignalAlerts) return;

    await NotificationLog.instance.add(notice);
    if (notice.kind == NoticeKind.signal && !_recommendationsLocked) {
      // Already recorded above; stop Signals from recording it a second time
      // when it next loads.
      await SeenSignalsStore.markSeen([
        (message.data['symbol'] ?? '').toString().trim().toUpperCase(),
      ]);
    }
    _showBanner(notice);
  }

  /// A notification was tapped while the app was closed or in the background.
  void _onMessageOpened(RemoteMessage message) {
    switch (message.data['type']?.toString()) {
      case _typeSignal:
        // Signals records this one itself when it loads (see class doc).
        _requestOpenSignals();
      case _typeRevised:
        // Signals can't tell a revision from a pick it already knows, so the
        // entry is recorded here, from the tap.
        _recordFromTap(message);
        _requestOpenSignals();
      case _typeEntryReached:
        // Retired type: nothing to record or open.
        return;
      case _typeDailyConcept:
        _requestOpenDailyConcept();
      case _typeExit:
        if (_recommendationsLocked) {
          // Nothing about the exit is shown or recorded while locked; land on
          // Home, where the locked panel is, rather than an empty Alerts list.
          _requestOpenSignals();
          return;
        }
        _recordFromTap(message);
        _requestOpenAlerts();
      default:
        // A custom message (`general`, or any type this build doesn't know)
        // tapped from the background or a closed app: record it and show it
        // in Alerts, the same as an exit call.
        final notice = _noticeFrom(message);
        if (notice == null) return;
        _recordFromTap(message);
        _requestOpenAlerts();
    }
  }

  void _recordFromTap(RemoteMessage message) {
    final notice = _noticeFrom(message);
    if (notice == null || !SettingsStore.instance.pushEnabled) return;
    unawaited(NotificationLog.instance.add(notice));
  }

  void _requestOpenSignals() {
    _pendingOpenSignals = true;
    openSignalsRequests.value++;
    // Clears whatever sits on the *root* navigator (sheets, dialogs). Details
    // pushed inside a tab live on that tab's own navigator; `HomeShell`
    // selects Home and pops its stack when it handles the request (A3).
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
  }

  void _requestOpenAlerts() {
    _pendingOpenAlerts = true;
    openAlertsRequests.value++;
    // Root-level overlays only; `HomeShell` opens Alerts on Home's navigator.
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
  }

  void _showBanner(Notice notice, {VoidCallback? onOpen}) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    final context = navigatorKey.currentContext;
    final tokens = context?.tokens;
    final isPick =
        notice.kind == NoticeKind.signal || notice.kind == NoticeKind.revised;

    final VoidCallback? onView = onOpen ?? switch (notice.kind) {
      NoticeKind.signal || NoticeKind.revised => _requestOpenSignals,
      NoticeKind.exit => _requestOpenAlerts,
      NoticeKind.general => null,
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notice.title,
                maxLines: isPick ? null : 1,
                overflow: isPick ? null : TextOverflow.ellipsis,
              ),
              if (notice.body.isNotEmpty)
                Text(
                  notice.body,
                  maxLines: isPick ? null : 2,
                  overflow: isPick ? null : TextOverflow.ellipsis,
                  style: tokens == null ? null : AppTypo.body(tokens),
                ),
            ],
          ),
          action: onView == null
              ? null
              : SnackBarAction(
                  label: 'View',
                  textColor: tokens?.accentInk,
                  onPressed: onView,
                ),
        ),
        snackBarAnimationStyle: AppMotion.snackBarStyleOf(
          context ?? messenger.context,
        ),
      );
  }
}
