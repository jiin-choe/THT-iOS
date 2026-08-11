import Core
import UIKit
import UserNotifications

enum SystemNotificationPermissionClient {
  typealias Fetch = (@escaping (SystemNotificationPermissionState) -> Void) -> Void
  typealias Perform = (SystemNotificationPermissionState) -> Void

  static func fetch(_ completion: @escaping (SystemNotificationPermissionState) -> Void) {
    UNUserNotificationCenter.current().getNotificationSettings { settings in
      let state: SystemNotificationPermissionState
      switch settings.authorizationStatus {
      case .notDetermined:
        state = .notDetermined
      case .authorized, .provisional, .ephemeral:
        state = .allowed
      case .denied:
        state = .denied
      @unknown default:
        state = .denied
      }
      DispatchQueue.main.async {
        completion(state)
      }
    }
  }

  static func perform(_ state: SystemNotificationPermissionState) {
    switch state {
    case .notDetermined:
      NotificationCenter.default.post(name: .requestPushNotification, object: nil)
    case .denied:
      guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
      UIApplication.shared.open(url)
    case .checking, .allowed:
      break
    }
  }
}
