import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ayre_scanner/core/device/device_info.dart';
import 'package:ayre_scanner/core/firebase/firebase_bootstrap.dart';
import 'package:ayre_scanner/core/lifecycle/app_lifecycle.dart';
import 'package:ayre_scanner/core/network/api_service.dart';
import 'package:ayre_scanner/features/authentication/services/auth_service.dart';
import 'package:ayre_scanner/features/learning/daily_concepts.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_store.dart';
import 'package:ayre_scanner/features/recommendations/access/recommendation_access.dart';
import 'package:ayre_scanner/features/recommendations/data/seen_signals_store.dart';
import 'package:ayre_scanner/features/settings/settings_store.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'notification_copy.dart';
import 'notification_log.dart';

/// Push notifications (Firebase Cloud Messaging).
///
/// This plugs into the app's existing alert system rather than running a
/// second one:
///
///  * **Background / terminated** — the OS shows the notification itself (the
///    backend sends an FCM `notification` payload). Four kinds arrive, told
///    apart by the `type` in the message data:
///      - `signal`        a new pick → tap records it and opens Home at Signals.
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
///    the backend. "Push notifications" off unregisters the device;
///    "Recommendation alerts" off keeps the device registered but opts it out of
///    signal pushes (see `signals` in the register call).
///
///  * **Locked recommendations** — while the paywall applies and there is no
///    subscription, the device registers with `signals: false`, pick and exit
///    pushes leave no banner or log entry, and an exit tap opens Home.
///
/// Settings distinguishes permission, transport and server registration.
/// An unavailable push service must never block sign-in.
class PushService extends ChangeNotifier {
  PushService._();

  static final PushService instance = PushService._();

  /// Owned here (and handed to `MaterialApp` in app/app.dart) so a notification
  /// tap can dismiss whatever is on top of the tab shell before switching tab.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Owned here so a foreground message can show a banner without a
  /// BuildContext.
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Bumps when the user taps a notification that should land on Signals.
  /// `HomeShell` listens and switches tab.
  final ValueNotifier<int> openSignalsRequests = ValueNotifier<int>(0);

  /// Refresh a visible board without navigating away from the user's task.
  final ValueNotifier<int> recommendationChanges = ValueNotifier<int>(0);

  /// Bumps when the user taps a notification that should land on the Alerts
  /// screen (exit calls). `HomeShell` listens and opens it.
  final ValueNotifier<int> openAlertsRequests = ValueNotifier<int>(0);
  final ValueNotifier<int> openDailyConceptRequests = ValueNotifier<int>(0);

  static const _learningChannel = MethodChannel('investee/daily_learning');

  bool _started = false;
  bool _listening = false;
  bool _acceptLaunchTap = true;
  bool _quiet = false;
  String? _uid;
  int _session = 0;
  Timer? _retryTimer;
  int _attempts = 0;
  bool _dirty = false;
  bool _requestPermission = false;
  Future<void>? _syncing;
  Future<int>? _registration;
  String _status = 'Checking notification access…';
  bool _canRetry = false;
  bool _denied = false;
  ({String? key})? _pendingOpenSignals;
  bool _pendingOpenAlerts = false;
  bool _pendingOpenDailyConcept = false;
  String? _token;
  String? _lastSynced;

  bool get available => FirebaseBootstrap.platformSupported;
  String get status => _status;
  bool get canRetry => _canRetry;
  bool get registered => _lastSynced != null && !_denied && !_canRetry;
  bool get recommendationAlertsRegistered =>
      registered && _token != null && _lastSynced == '$_token|true';
  bool get quiet => _quiet;

  /// For an explicit single-device Firebase console send during development.
  /// Never log the token or expose it in profile or release builds.
  String? get debugToken => kDebugMode && _signedIn &&
          SettingsStore.instance.pushEnabled && !_denied
      ? _token
      : null;

  /// True when push is wanted but the OS permission was refused, so Settings
  /// can point the user at the system settings instead of a dead switch.
  bool get permissionDenied => _denied;

  bool get dailyReminderAvailable => !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

  bool get hasPendingDailyConcept => _pendingOpenDailyConcept;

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
    if (!_signedIn) return false;
    await _syncDailyTopics();
    if (!_signedIn) return false;
    final saved = await _learningCall<bool>('setReminderTime', {
      'hour': time.hour,
      'minute': time.minute,
    }) == true;
    // A local reminder can also be the first OS permission request.
    _queue();
    return saved;
  }

  Future<bool> cancelDailyReminder() async =>
      await _learningCall<bool>('cancelReminder') == true;

  Future<void> _consumeNativeDailyConcept() async {
    if (await _learningCall<bool>('consumeOpen') == true) {
      _requestOpenDailyConcept();
    }
  }

  void _requestOpenDailyConcept() {
    _pendingOpenDailyConcept = true;
    openDailyConceptRequests.value++;
  }

  /// A tap that arrived before `HomeShell` existed (cold start). The shell
  /// consumes it on first build.
  ({String? key})? consumePendingOpenSignals() {
    final pending = _pendingOpenSignals;
    _pendingOpenSignals = null;
    return pending;
  }

  /// Same as [consumePendingOpenSignals], for the Alerts screen.
  bool consumePendingOpenAlerts() {
    final pending = _pendingOpenAlerts;
    _pendingOpenAlerts = false;
    return pending;
  }

  /// Install process-wide listeners once. Registration starts only after
  /// AccountSession has finished clearing any previous user's local data.
  void init() {
    if (_started || !available) return;
    _started = true;
    _learningChannel.setMethodCallHandler((call) async {
      if (call.method == 'dailyConceptOpened') {
        await _consumeNativeDailyConcept();
      }
    });
    unawaited(_consumeNativeDailyConcept());
    unawaited(_syncDailyTopics());
    // Only these two preferences affect device registration.
    SettingsStore.instance.pushEnabledListenable.addListener(_queue);
    SettingsStore.instance.newSignalAlertsListenable.addListener(_queue);
    RecommendationAccess.instance.addListener(_queue);
    AuthService.instance.user.addListener(_queue);
    ApiService.verificationRequired.addListener(_onVerification);
    AppLifecycleService.instance.addListener(_onResumed);
  }

  bool get _signedIn =>
      _uid != null &&
      AuthService.instance.phase.value == AuthPhase.signedIn &&
      AuthService.instance.currentUser?.uid == _uid;

  bool _active(int session) => session == _session && _signedIn;
  bool get _recommendationsLocked => RecommendationAccess.instance.isLocked;

  void startSession(String uid) {
    if (!available || AuthService.instance.currentUser?.uid != uid) return;
    _session++;
    _uid = uid;
    _lastSynced = null;
    _requestPermission = false;
    _report('Checking notification access…');
    _queue();
  }

  void _endSession() {
    _session++;
    _acceptLaunchTap = false;
    _uid = null;
    _dirty = false;
    _requestPermission = false;
    _retryTimer?.cancel();
    _lastSynced = null;
    _pendingOpenSignals = null;
    _pendingOpenAlerts = false;
    _pendingOpenDailyConcept = false;
    messengerKey.currentState?.clearSnackBars();
  }

  /// Called when authentication confirms sign-out, including an expired
  /// session that could not unregister with the server first.
  Future<void> signedOut() async {
    final expired = _uid != null;
    _endSession();
    if (!available) return;
    final session = _session;
    _token = null;
    try {
      await DeviceInfo.channel.invokeMethod<void>('clearDeliveredNotifications');
    } catch (_) {
      // A platform restriction must not interfere with signing out.
    }
    if (!expired || !_listening || session != _session) return;
    try {
      await FirebaseMessaging.instance.deleteToken();
      if (session == _session) await _setRegistrationPending(false);
    } catch (_) {
      // There may be no network at the time of session expiry.
    }
  }

  void _listen(FirebaseMessaging messaging, int session) {
    if (_listening) return;
    _listening = true;
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpened);
    messaging.onTokenRefresh.listen((token) {
      if (token.isEmpty || _token == token) return;
      _token = token;
      _queue();
    }, onError: (Object _) {
      if (_signedIn) _retryLater('Couldn’t refresh notifications.');
    });
    unawaited(_readInitialMessage(messaging, session));
  }

  Future<void> _readInitialMessage(FirebaseMessaging messaging, int session) async {
    try {
      final message = await messaging.getInitialMessage();
      if (_acceptLaunchTap && message != null && _active(session)) {
        _onMessageOpened(message);
      }
    } catch (_) {
      // A failed lookup must not prevent token acquisition.
      debugPrint('Could not read the launch notification.');
    }
  }

  void _onVerification() {
    if (!ApiService.verificationRequired.value &&
        AuthService.instance.currentUser?.emailVerified == true) {
      _queue();
    }
  }

  void _onResumed() {
    unawaited(_consumeNativeDailyConcept());
    _lastSynced = null;
    _queue();
  }

  /// Only an explicit action in Settings or the signed-in Home explanation
  /// can enable a permission request. Sessions and retries are silent.
  Future<void> setEnabledFromSettings(bool enabled) async {
    if (!_signedIn) return;
    unawaited(OnboardingStore.instance.clearNotificationsIntent());
    _requestPermission = enabled;
    try {
      final settings = SettingsStore.instance;
      // A first-use prompt can confirm the default, already-enabled value.
      // In that case no change listener will fire to request permission.
      if (settings.pushEnabled == enabled) _queue();
      await settings.setPushEnabled(enabled);
    } catch (_) {
      // The preference and listener notification are applied synchronously.
      debugPrint('Could not save the notification preference.');
    }
  }

  void retry() {
    if (!_signedIn || !SettingsStore.instance.pushEnabled) return;
    _requestPermission = true;
    _lastSynced = null;
    _queue();
  }

  void _report(
    String message, {
    bool blocked = false,
    bool quiet = false,
    bool retry = false,
  }) {
    if (_status == message &&
        _denied == blocked &&
        _quiet == quiet &&
        _canRetry == retry) {
      return;
    }
    _status = message;
    _quiet = quiet;
    _denied = blocked;
    _canRetry = retry;
    notifyListeners();
  }

  // Only one request at a time. If permission, token or preferences change
  // during a write, reconcile again with the latest values afterwards.
  void _queue() {
    if (!_signedIn) return;
    _attempts = 0;
    _enqueue();
  }

  void _enqueue() {
    if (!_signedIn) return;
    _retryTimer?.cancel();
    _dirty = true;
    _syncing ??= _drain().whenComplete(() {
      _syncing = null;
      if (_dirty && _signedIn) _enqueue();
    });
  }

  void _retryLater(String reason, {bool blocked = false}) {
    if (!_signedIn || _dirty) return;
    final willRetry = _attempts < 5;
    _report(
      willRetry ? '$reason Retrying…' : reason,
      blocked: blocked,
      retry: !willRetry,
    );
    if (willRetry) {
      _retryTimer?.cancel();
      _retryTimer = Timer(Duration(seconds: 1 << _attempts), _enqueue);
      _attempts++;
    }
  }

  Future<void> _drain() async {
    while (_dirty && _signedIn) {
      _dirty = false;
      final session = _session;
      try {
        await _sync(session);
      } catch (_) {
        if (_active(session)) {
          _retryLater('Couldn’t check notification access.');
        }
      }
    }
  }

  static const _nativeTimeout = Duration(seconds: 10);

  Future<void> _sync(int session) async {
    // Consume this action before any asynchronous work. A scheduled retry
    // after a connectivity failure must never bring up the OS dialog.
    final explicit = _requestPermission;
    _requestPermission = false;
    if (!await FirebaseBootstrap.ensureInitialised().timeout(_nativeTimeout)) {
      if (_active(session)) _retryLater('Notifications are unavailable.');
      return;
    }
    if (!_active(session)) return;
    final messaging = FirebaseMessaging.instance;
    _listen(messaging, session);
    final settings = SettingsStore.instance;
    final ios = defaultTargetPlatform == TargetPlatform.iOS;

    if (!settings.pushEnabled) {
      await _removeDevice(session, 'Off. Turn on to get recommendation alerts.');
      return;
    }

    var permission = await messaging.getNotificationSettings()
        .timeout(_nativeTimeout);
    if (!_active(session) || !settings.pushEnabled) return;
    final status = permission.authorizationStatus;
    if (explicit &&
        (status == AuthorizationStatus.notDetermined ||
            (!ios && status == AuthorizationStatus.denied))) {
      _report('Allow notifications in the system prompt.');
      permission = await messaging.requestPermission()
          .timeout(const Duration(minutes: 2));
      if (!_active(session) || !settings.pushEnabled) return;
    }

    final provisional = permission.authorizationStatus == AuthorizationStatus.provisional;
    final granted = permission.authorizationStatus == AuthorizationStatus.authorized ||
        provisional;
    final channelEnabled = ios || !granted ||
        await DeviceInfo.channel.invokeMethod<bool>('arePushNotificationsEnabled')
            .timeout(_nativeTimeout) == true;
    if (!_active(session) || !settings.pushEnabled) return;
    if (!granted || !channelEnabled) {
      final canAsk = permission.authorizationStatus == AuthorizationStatus.notDetermined ||
          (!ios && permission.authorizationStatus == AuthorizationStatus.denied);
      await _removeDevice(
        session,
        'Turn on notifications in your phone’s Settings.',
        blocked: true,
        canAsk: canAsk,
      );
      return;
    }

    if (ios) {
      // FlutterFire rejects getToken until Apple's asynchronous registration
      // has supplied an APNs token. onTokenRefresh alone may never fire.
      String? appleToken;
      try {
        appleToken = await messaging.getAPNSToken().timeout(_nativeTimeout);
      } catch (_) {
        // Same recovery path as a delayed APNs response.
      }
      if (!_active(session) || !settings.pushEnabled) return;
      if (appleToken == null || appleToken.isEmpty) {
        if (_attempts == 0) {
          try {
            await DeviceInfo.channel.invokeMethod<void>('retryApplePushRegistration')
                .timeout(_nativeTimeout);
          } catch (_) {
            // Continue polling for the original registration callback.
          }
          if (!_active(session)) return;
        }
        _retryLater('Waiting for Apple to allow alerts.');
        return;
      }
    }

    String? token;
    try {
      token = await messaging.getToken().timeout(_nativeTimeout);
    } catch (_) {
      // Do not print tokens or provider exceptions to logs.
    }
    if (!_active(session) || !settings.pushEnabled) return;
    if (token == null || token.isEmpty) {
      _retryLater('Couldn’t set up notifications.');
      return;
    }
    _token = token;
    final access = RecommendationAccess.instance;
    if (access.isResolving) {
      _report('Checking which alerts are available…');
      return;
    }
    if (!ApiService.configured) {
      _report('Setup failed. Please contact support.', retry: true);
      return;
    }
    final signals = settings.newSignalAlerts && access.isUnlocked;
    final signature = '$token|$signals';
    if (signature != _lastSynced) {
      _report('Setting up notifications…');
      // Remember a potential server write across process death, including a
      // lost response. Firebase itself retains the token.
      await _setRegistrationPending(true);
      await DeviceInfo.load();
      if (!_active(session) || !settings.pushEnabled || _dirty) return;
      final registration = ApiService.registerDevice(
        token: token,
        platform: ios ? 'ios' : 'android',
        signals: signals,
        appVersion: DeviceInfo.version,
      );
      _registration = registration;
      final code = await registration;
      _registration = null;
      if (!_active(session)) return;
      if (code != 200) {
        if (code == -1) {
          _report('Couldn’t confirm notification setup.', retry: true);
        } else if (code == 403 && ApiService.verificationRequired.value) {
          _report('Verify your email to register this device.', retry: true);
        } else if (code == 400) {
          _report('Couldn’t add this device. Contact support.', retry: true);
        } else if (code >= 400 && code < 500 && code != 429) {
          _report('Couldn’t enable alerts on this device.', retry: true);
        } else {
          _retryLater(code == 0
              ? 'Couldn’t connect. Check your internet.'
              : 'Couldn’t set up notifications.');
        }
        return;
      }
      _lastSynced = signature;
    }
    final quiet = ios &&
        (provisional || permission.alert == AppleNotificationSetting.disabled);
    _report(
      quiet
          ? 'On. Allow banners in your phone’s Settings.'
          : signals
              ? 'On. You’ll get alerts for new recommendations.'
              : 'On. Recommendation alerts are off.',
      quiet: quiet,
    );
  }

  static const _registrationKey = 'push_registration_possible';

  Future<void> _setRegistrationPending(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_registrationKey) != value) {
        await prefs.setBool(_registrationKey, value);
      }
    } catch (_) {
      // The current session still knows its token.
    }
  }

  Future<void> _removeDevice(
    int session,
    String reason, {
    bool blocked = false,
    bool canAsk = false,
  }) async {
    _report(reason, blocked: blocked, retry: canAsk);
    if (_token == null) {
      // Resume a removal interrupted by closing the app or going offline.
      final prefs = await SharedPreferences.getInstance();
      if (!_active(session) || prefs.getBool(_registrationKey) != true) return;
      try {
        final current = await FirebaseMessaging.instance.getToken()
            .timeout(_nativeTimeout);
        if (!_active(session)) return;
        _token = current;
      } catch (_) {
        // APNs or Firebase may not yet be available.
      }
      if (!_active(session)) return;
      if (_token == null) {
        _retryLater('Still turning notifications off.', blocked: blocked);
        return;
      }
    }
    final token = _token;
    if (token == null || _lastSynced == 'off|$token') return;
    final ok = await ApiService.unregisterDevice(token);
    if (!_active(session)) return;
    if (ok) {
      _lastSynced = 'off|$token';
      await _setRegistrationPending(false);
    } else {
      _retryLater('Still turning notifications off.', blocked: blocked);
    }
  }

  /// The account deletion endpoint removes every device. Let a registration
  /// already in flight finish before requesting that removal.
  Future<void> prepareForDeletion() async {
    _endSession();
    await _registration;
  }

  /// Stop new registrations before removing the old account's device.
  /// The caller bounds the wait so signing out also works offline.
  Future<void> unregisterForSignOut() async {
    final uid = _uid;
    _endSession();
    final session = _session;
    if (uid == null || !_listening) return;
    final pending = _registration;
    if (pending != null) {
      await pending.timeout(const Duration(seconds: 2), onTimeout: () => 0);
    }
    if (_session != session || AuthService.instance.currentUser?.uid != uid) return;
    final token = _token;
    if (token != null && await ApiService.unregisterDevice(token)
        .timeout(const Duration(seconds: 2), onTimeout: () => false)) {
      if (_session == session) await _setRegistrationPending(false);
      return;
    }
    if (_session != session || AuthService.instance.currentUser?.uid != uid) return;
    try {
      await FirebaseMessaging.instance.deleteToken();
      if (_session == session) {
        _token = null;
        await _setRegistrationPending(false);
      }
    } catch (_) {
      // Token invalidation is also best effort if the phone is offline.
    }
  }

  // ── Incoming messages ────────────────────────────────────────────────────

  static const _typeSignal = 'signal';
  static const _typeRevised = 'signal_update';
  static const _typeExit = 'exit';
  static const _typeDailyConcept = 'daily_concept';
  /// Retired push type; messages of this type are ignored.
  static const _typeEntryReached = 'entry_reached';

  bool _accept(RemoteMessage message) {
    if (!_signedIn || !SettingsStore.instance.pushEnabled) return false;
    final type = message.data['type'];
    if (type == _typeEntryReached) return false;
    if ((type == _typeSignal || type == _typeRevised) &&
        !SettingsStore.instance.newSignalAlerts) {
      return false;
    }
    final expiry = DateTime.tryParse(message.data['expires_at']?.toString() ?? '');
    return expiry == null || expiry.isAfter(DateTime.now());
  }

  DateTime _sentAt(RemoteMessage message) =>
      (message.sentTime ??
              DateTime.tryParse(message.data['sent_at']?.toString() ?? '') ??
              DateTime.now())
          .toLocal();

  /// Use the same exit wording for incoming pushes and saved alerts.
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
        final id = data['signal_id']?.toString().trim() ?? '';
        final revisedAt = DateTime.tryParse(
          (data['revised_at'] ?? data['revised_on'] ?? '').toString(),
        );
        final revised = type == _typeRevised || revisedAt != null;
        final fallback = NotificationCopy.signal(
          stock: NotificationCopy.stockLabel(symbol, data['stock_name']?.toString()),
          revised: revised,
          potentialReturnPct: NotificationCopy.parseAmount(
            data['potential_return_pct'],
          ),
        );
        return Notice(
          kind: revised ? NoticeKind.revised : NoticeKind.signal,
          signalKey: id.isEmpty ? symbol : 'id:$id',
          revisedAt: revisedAt,
          title: fallback.title,
          body: body.isNotEmpty ? body : fallback.body,
          at: _sentAt(message),
        );

      case _typeEntryReached:
        // Retired: an in-flight push from an older backend must not turn
        // into a general alert.
        return null;

      case _typeExit:
        final stockName = data['stock_name']?.toString().trim() ?? '';
        final stock = NotificationCopy.exitStock(
          title,
          name: stockName,
          symbol: symbol,
        );
        final profit = NotificationCopy.parseAmount(data['profit']);
        if (stock.isEmpty && title.isEmpty) return null;
        final reported = NotificationCopy.exitBody(body);
        final outcome = data['outcome']?.toString().trim().toLowerCase();
        // An older push can state the result only in its message.
        final hasResult = reported.startsWith('Target hit') ||
            reported.startsWith('Stop loss hit');
        final copy = profit != null && profit.isFinite && !hasResult
            ? NotificationCopy.exitSignal(
                stock: stock,
                profit: profit,
                outcome: outcome,
              )
            : null;
        if (copy == null && reported.isEmpty) return null;
        return Notice(
          kind: NoticeKind.exit,
          title: copy?.title ?? NotificationCopy.exitTitle(stock),
          body: copy?.body ?? reported,
          at: _sentAt(message),
        );
    }

    if (title.isEmpty) return null;
    return Notice(
      kind: NoticeKind.general,
      title: title,
      body: body,
      at: _sentAt(message),
    );
  }

  void _record(Notice notice) {
    final key = notice.signalKey;
    if (key != null) {
      // Older update pushes only have a send time. Suppress any earlier
      // revision on refresh, but keep later revisions eligible for alerts.
      final revision = notice.kind == NoticeKind.revised
          ? notice.revisedAt ?? notice.at
          : null;
      unawaited(SeenSignalsStore.diffAndRecord({key: revision}, fromPush: true));
    }
    unawaited(NotificationLog.instance.add(notice));
  }

  void _onForegroundMessage(RemoteMessage message) {
    if (!_accept(message) || _denied) return;
    if (message.data['type'] == _typeDailyConcept) {
      _showBanner(
        Notice(
          kind: NoticeKind.general,
          title: 'Your one-minute lesson',
          body: 'Open Investee for today’s concept.',
          at: _sentAt(message),
        ),
        onOpen: _requestOpenDailyConcept,
      );
      return;
    }
    final notice = _noticeFrom(message);
    if (notice == null) return;
    _record(notice);
    if (notice.kind == NoticeKind.signal || notice.kind == NoticeKind.revised ||
        notice.kind == NoticeKind.exit) {
      recommendationChanges.value++;
    }
    _showBanner(notice);
  }

  /// A notification was tapped while the app was closed or in the background.
  void _onMessageOpened(RemoteMessage message) {
    if (!_accept(message)) return;
    final type = message.data['type'];
    if (type == _typeDailyConcept) {
      _requestOpenDailyConcept();
      return;
    }
    final notice = _noticeFrom(message);
    if (notice != null) _record(notice);
    if (type == _typeSignal || type == _typeRevised ||
        (type == _typeExit && _recommendationsLocked)) {
      _openRecommendation(notice?.signalKey);
    } else if (notice != null) {
      _requestOpenAlerts();
    }
  }

  /// Carry the published identifier across cold and warm app starts.
  void _openRecommendation(String? key) {
    _pendingOpenSignals = (key: key);
    openSignalsRequests.value++;
  }

  void _requestOpenAlerts() {
    _pendingOpenAlerts = true;
    openAlertsRequests.value++;
  }

  void _showBanner(Notice notice, {VoidCallback? onOpen}) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    final context = navigatorKey.currentContext;

    final VoidCallback? onView = onOpen ?? switch (notice.kind) {
      NoticeKind.signal || NoticeKind.revised => () => _openRecommendation(notice.signalKey),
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
              AyreText(notice.title),
              if (notice.body.isNotEmpty)
                AyreText(
                  notice.body,
                  // Inherit the live snackbar foreground while themes change.
                  style: AppTypo.ui(fontSize: AppTextScale.body, height: 1.4),
                ),
            ],
          ),
          action: onView == null
              ? null
              : SnackBarAction(
                  label: 'View',
                  onPressed: onView,
                ),
        ),
        snackBarAnimationStyle: AppMotion.snackBarStyleOf(
          context ?? messenger.context,
        ),
      );
  }
}
