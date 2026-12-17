import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Messaging forwards foreground and tap callbacks to this delegate.
    // Keep it out of the Flutter application delegate chain so that each
    // notification has exactly one owner of its completion handler.
    UNUserNotificationCenter.current().delegate = DailyLearningNotifications.shared
    // With UIScene the engine registers plugins only after launch returns.
    FLTFirebaseMessagingPlugin.configureNotificationCenterDelegate()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "InvesteeDailyLearning") {
      DailyLearningNotifications.register(with: registrar)
    }
    let settings = FlutterMethodChannel(
      name: "investee/device_settings",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    settings.setMethodCallHandler { call, result in
      if call.method == "retryApplePushRegistration" {
        // Permission is checked in Dart. The original APNs request may
        // have failed while offline. Firebase receives the async callback.
        UIApplication.shared.registerForRemoteNotifications()
        result(nil)
        return
      }
      if call.method == "clearDeliveredNotifications" {
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        result(nil)
        return
      }
      if call.method == "getAppVersion" {
        let info = Bundle.main.infoDictionary
        if let version = info?["CFBundleShortVersionString"] as? String,
           let build = info?["CFBundleVersion"] as? String {
          result("\(version)+\(build)")
        } else {
          result(nil)
        }
        return
      }
      guard call.method == "openNotificationSettings" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let settingsURL: String
      if #available(iOS 16.0, *) {
        settingsURL = UIApplication.openNotificationSettingsURLString
      } else {
        settingsURL = UIApplication.openSettingsURLString
      }
      guard let url = URL(string: settingsURL) else {
        result(false)
        return
      }
      UIApplication.shared.open(url, options: [:]) { opened in
        result(opened)
      }
    }
  }
}

final class DailyLearningNotifications: NSObject, UNUserNotificationCenterDelegate {
  static let shared = DailyLearningNotifications()
  private static let requestID = "investee.daily-learning"
  private var channel: FlutterMethodChannel?
  private var pendingOpen = false
  private var lastOpenedDate: Date?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "investee/daily_learning",
      binaryMessenger: registrar.messenger()
    )
    shared.channel = channel
    channel.setMethodCallHandler { call, result in
      shared.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let center = UNUserNotificationCenter.current()
    switch call.method {
    case "getReminderTime":
      center.getPendingNotificationRequests { requests in
        let request = requests.first { $0.identifier == Self.requestID }
        let trigger = request?.trigger as? UNCalendarNotificationTrigger
        DispatchQueue.main.async {
          if let hour = trigger?.dateComponents.hour, let minute = trigger?.dateComponents.minute {
            result(["hour": hour, "minute": minute])
          } else {
            result(nil)
          }
        }
      }
    case "setReminderTime":
      guard let args = call.arguments as? [String: Any],
            let hour = args["hour"] as? Int, (0...23).contains(hour),
            let minute = args["minute"] as? Int, (0...59).contains(minute) else {
        result(false)
        return
      }
      center.requestAuthorization(options: [.alert, .sound]) { granted, error in
        guard granted, error == nil else {
          DispatchQueue.main.async { result(false) }
          return
        }
        let content = UNMutableNotificationContent()
        content.title = "Your one-minute lesson"
        content.body = "Open Investee for today’s concept."
        content.sound = .default
        let trigger = UNCalendarNotificationTrigger(
          dateMatching: DateComponents(hour: hour, minute: minute),
          repeats: true
        )
        let request = UNNotificationRequest(
          identifier: Self.requestID,
          content: content,
          trigger: trigger
        )
        center.add(request) { error in
          DispatchQueue.main.async { result(error == nil) }
        }
      }
    case "cancelReminder":
      center.removePendingNotificationRequests(withIdentifiers: [Self.requestID])
      center.removeDeliveredNotifications(withIdentifiers: [Self.requestID])
      result(true)
    case "consumeOpen":
      let opened = pendingOpen
      pendingOpen = false
      result(opened)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  static func capture(_ response: UNNotificationResponse) -> Bool {
    guard response.notification.request.identifier == requestID else { return false }
    if response.actionIdentifier == UNNotificationDefaultActionIdentifier {
      let date = response.notification.date
      DispatchQueue.main.async {
        guard shared.lastOpenedDate != date else { return }
        shared.lastOpenedDate = date
        shared.pendingOpen = true
        shared.channel?.invokeMethod("dailyConceptOpened", arguments: nil)
      }
    }
    return true
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    _ = Self.capture(response)
    completionHandler()
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if notification.request.identifier == Self.requestID {
      completionHandler([.banner, .list, .sound])
    } else {
      // PushService displays the foreground alert using the user's preferences.
      completionHandler([])
    }
  }
}
