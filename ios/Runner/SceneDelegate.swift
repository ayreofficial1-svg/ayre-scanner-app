import Flutter
import UIKit
import UserNotifications

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    if let response = connectionOptions.notificationResponse {
      _ = DailyLearningNotifications.capture(response)
    }
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }
}
