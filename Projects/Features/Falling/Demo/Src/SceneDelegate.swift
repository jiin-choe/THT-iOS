//
//  SceneDelegate.swift
//  App
//
//  Created by Hoo's MacBookPro on 12/3/23.
//

import UIKit
import SwiftUI

import Falling
import FallingInterface
import Core
import DSKit
import MyPage

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

  var window: UIWindow?
  var launcher: LaunchCoordinating?
  private var privateViewProtector: PrivateViewWindowProtector?
  private var privateViewReentryController: PrivateViewReentryController?

  func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    guard let windowScene = (scene as? UIWindowScene) else { return }

    let window = UIWindow(windowScene: windowScene)
    let privateViewProtector = PrivateViewWindowProtector()
    privateViewProtector.connect(to: window)
    self.privateViewProtector = privateViewProtector
    self.privateViewReentryController = PrivateViewReentryController(
      protector: privateViewProtector
    )

    if UserDefaults.standard.bool(forKey: "legacySafetyAlertPreview") {
      let rootViewController = UIViewController()
      rootViewController.view.backgroundColor = .black
      window.rootViewController = rootViewController
      window.makeKeyAndVisible()

      let step = UserDefaults.standard.string(forKey: "legacySafetyAlertStep") ?? "reasons"
      DispatchQueue.main.async {
        let alert: UIViewController
        switch step {
        case "confirmation":
          alert = TFAlertBuilder.makeReportConfirmationAlert(
            reason: "불쾌하거나 위협적인 표현",
            confirmAction: {},
            cancelAction: nil
          )
        case "block":
          alert = TFAlertBuilder.makeBlockAlert(
            topAction: nil,
            cancelAction: nil
          ).uiController
        default:
          alert = TFAlertBuilder.makeReportAlert(
            selectAction: { _ in },
            cancelAction: nil
          )
        }
        rootViewController.present(alert, animated: false)
      }

      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "privatePhotoGuardPreview") {
      window.rootViewController = PrivateViewPhotoGuardPreviewViewController()
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "privateNotificationPreview") {
      let step = UserDefaults.standard.string(forKey: "privateNotificationStep") ?? "private"
      window.rootViewController = UIHostingController(
        rootView: PrivateViewNotificationPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "privateViewShieldPreview") {
      window.rootViewController = UIHostingController(
        rootView: ReceivedLikesPreviewView(step: "list")
      )
      window.makeKeyAndVisible()
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        privateViewProtector.sceneWillResignActive()
      }
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "privateViewPreview") {
      let step = UserDefaults.standard.string(forKey: "privateViewStep") ?? "disabled"
      let startsEnabled = step == "enabled"
        || step == "reentry"
        || step == "unavailable"
      window.rootViewController = UIHostingController(
        rootView: PrivateViewSettingsContent(
          initialEnabled: startsEnabled,
          initialReentryLockEnabled: step == "reentry",
          authenticationAvailable: step != "unavailable",
          persistsChanges: false
        )
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "likesPreview") {
      let step = UserDefaults.standard.string(forKey: "likesStep") ?? "list"
      window.rootViewController = UIHostingController(
        rootView: ReceivedLikesPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "blockPreview") {
      let step = UserDefaults.standard.string(forKey: "blockStep") ?? "confirm"
      window.rootViewController = UIHostingController(
        rootView: UserBlockPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "reportPreview") {
      let step = UserDefaults.standard.string(forKey: "reportStep") ?? "selection"
      window.rootViewController = UIHostingController(
        rootView: UserReportPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "firstConversationPreview") {
      let step = UserDefaults.standard.string(forKey: "firstConversationStep") ?? "new"
      window.rootViewController = UIHostingController(
        rootView: FirstConversationPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "chatListPreview") {
      let step = UserDefaults.standard.string(forKey: "chatListStep") ?? "list"
      window.rootViewController = UIHostingController(
        rootView: ChatRoomListPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "matchDetailPreview") {
      let step = UserDefaults.standard.string(forKey: "matchDetailStep") ?? "full"
      window.rootViewController = UIHostingController(
        rootView: MatchDetailPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "conversationAvailabilityPreview") {
      let step = UserDefaults.standard.string(forKey: "conversationAvailabilityStep") ?? "inactive"
      window.rootViewController = UIHostingController(
        rootView: ConversationAvailabilityPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "matchingSignalsPreview") {
      let step = UserDefaults.standard.string(forKey: "matchingSignalsStep") ?? "empty"
      window.rootViewController = UIHostingController(
        rootView: MatchingSignalsPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "dateSafetyPreview") {
      let step = UserDefaults.standard.string(forKey: "dateSafetyStep") ?? "empty"
      window.rootViewController = UIHostingController(
        rootView: DateSafetyPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "liveConversationPreview") {
      let step = UserDefaults.standard.string(forKey: "liveConversationStep") ?? "live"
      window.rootViewController = UIHostingController(
        rootView: LiveConversationPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "eventPreview") {
      let step = UserDefaults.standard.string(forKey: "eventStep") ?? "open"
      window.rootViewController = UIHostingController(
        rootView: EventDiscoveryPreviewView(step: step)
      )
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    if UserDefaults.standard.bool(forKey: "discoveryPreview") {
      let step = UserDefaults.standard.string(forKey: "discoveryStep") ?? "topic"
      let preview = DiscoveryFlowPreviewView(
        startReady: step == "ready",
        startMatches: step == "matches" || step == "safety",
        startEmpty: step == "empty",
        startError: step == "error",
        startExploreEnd: step == "explore-end",
        startExploreComplete: step == "explore-complete",
        startSafetyNotice: step == "safety",
        preselected: step != "topic"
      )
      window.rootViewController = UIHostingController(rootView: preview)
      window.makeKeyAndVisible()
      self.window = window
      return
    }

    let appCoordinator = AppRootBuilder().build()

    self.launcher = appCoordinator
    self.launcher?.launch(window: window)

    self.window = window
  }

  func sceneDidDisconnect(_ scene: UIScene) { }

  func sceneDidBecomeActive(_ scene: UIScene) {
    privateViewProtector?.sceneDidBecomeActive()
    privateViewReentryController?.sceneDidBecomeActive()
  }

  func sceneWillResignActive(_ scene: UIScene) {
    privateViewProtector?.sceneWillResignActive()
  }

  func sceneWillEnterForeground(_ scene: UIScene) { }

  func sceneDidEnterBackground(_ scene: UIScene) {
    privateViewReentryController?.sceneDidEnterBackground()
  }
}
