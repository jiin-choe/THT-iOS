//
//  NotificationHandler.swift
//  Application
//
//  Created by Kanghos on 3/16/25.
//  Copyright © 2025 tht. All rights reserved.
//

import UIKit
import Core
import UserNotifications

import FirebaseMessaging

final class NotificationHandler: NSObject {
  private enum Key {
    static let title = "title"
    static let body = "body"
    static let messageID = "gcm.message_id"
    static let localPolicyMarker = "falling.local-policy-applied"
  }

  private let preferences: PrivateViewPreferences
  private let policy: PrivateViewNotificationPolicy
  private let center: UNUserNotificationCenter

  init(
    preferences: PrivateViewPreferences = .shared,
    policy: PrivateViewNotificationPolicy = .init(),
    center: UNUserNotificationCenter = .current()
  ) {
    self.preferences = preferences
    self.policy = policy
    self.center = center
  }

  func registerForRemoteNotifications() {
    center.delegate = self
    let options: UNAuthorizationOptions = [.alert, .badge, .sound]
    center.requestAuthorization(options: options) { granted, _ in
      DispatchQueue.main.async {
        if granted {
          UIApplication.shared.registerForRemoteNotifications()
        }
        NotificationCenter.default.post(name: .pushNotificationPermissionChanged, object: nil)
      }
    }
  }

  func registerIfAuthorized() {
    center.delegate = self
    center.getNotificationSettings { settings in
      let allowed: Set<UNAuthorizationStatus> = [
        .authorized,
        .provisional,
        .ephemeral
      ]
      guard allowed.contains(settings.authorizationStatus) else { return }
      DispatchQueue.main.async {
        UIApplication.shared.registerForRemoteNotifications()
      }
    }
  }

  func registerFirebaseMessaging() {
    Messaging.messaging().delegate = self
  }

  func unregisterRemoteNotifications() {
    UIApplication.shared.unregisterForRemoteNotifications()
  }

  func handleDataMessage(
    _ userInfo: [AnyHashable: Any],
    completion: @escaping (Bool) -> Void
  ) {
    center.getNotificationSettings { [weak self] settings in
      guard let self else {
        completion(false)
        return
      }

      let allowed: Set<UNAuthorizationStatus> = [
        .authorized,
        .provisional,
        .ephemeral
      ]
      guard allowed.contains(settings.authorizationStatus) else {
        completion(false)
        return
      }

      self.postLocalNotification(userInfo, completion: completion)
    }
  }

  private func postLocalNotification(
    _ userInfo: [AnyHashable: Any],
    completion: @escaping (Bool) -> Void = { _ in }
  ) {
    let display = policy.content(
      requestedTitle: userInfo[Key.title] as? String,
      requestedBody: userInfo[Key.body] as? String,
      isPrivateViewEnabled: preferences.isEnabled
    )

    let content = UNMutableNotificationContent()
    content.title = display.title
    content.body = display.body
    content.sound = .default
    content.userInfo = [Key.localPolicyMarker: true]

    let identifier = policy.requestIdentifier(
      messageID: userInfo[Key.messageID] as? String
    )
    center.add(UNNotificationRequest(
      identifier: identifier,
      content: content,
      trigger: nil
    )) { error in
      completion(error == nil)
    }
  }
}

extension NotificationHandler: UNUserNotificationCenterDelegate {
  func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
    if notification.request.content.userInfo[Key.localPolicyMarker] as? Bool == true {
      completionHandler([.banner, .list, .badge, .sound])
      return
    }

    if preferences.isEnabled {
      completionHandler([])
      postLocalNotification(notification.request.content.userInfo)
      return
    }

    completionHandler([.banner, .list, .badge, .sound])
  }

  func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
    completionHandler()
  }
}

extension NotificationHandler: MessagingDelegate {
  func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {}
}
