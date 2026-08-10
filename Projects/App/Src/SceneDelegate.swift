//
//  SceneDelegate.swift
//  App
//
//  Created by Hoo's MacBookPro on 12/3/23.
//

import UIKit

import Core
import Feature

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

  var window: UIWindow?
  var launcher: LaunchCoordinating?
  var linkHandler: URLHandling?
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
    let appCoordinator = AppRootBuilder().build()
    self.launcher = appCoordinator
    self.linkHandler = appCoordinator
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

extension SceneDelegate {
  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    guard let url = URLContexts.first?.url else { return }
    self.linkHandler?.handle(url)
  }
}
