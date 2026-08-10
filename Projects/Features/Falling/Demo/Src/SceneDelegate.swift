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

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

  var window: UIWindow?
  var launcher: LaunchCoordinating?

  func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    guard let windowScene = (scene as? UIWindowScene) else { return }

    let window = UIWindow(windowScene: windowScene)

    if UserDefaults.standard.bool(forKey: "discoveryPreview") {
      let step = UserDefaults.standard.string(forKey: "discoveryStep") ?? "topic"
      let preview = DiscoveryFlowPreviewView(
        startReady: step == "ready",
        startMatches: step == "matches",
        preselected: step == "selected" || step == "ready" || step == "matches"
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

  func sceneDidBecomeActive(_ scene: UIScene) { }

  func sceneWillResignActive(_ scene: UIScene) { }

  func sceneWillEnterForeground(_ scene: UIScene) { }

  func sceneDidEnterBackground(_ scene: UIScene) { }
}
