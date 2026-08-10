//
//  SceneDelegate.swift
//  App
//
//  Created by Hoo's MacBookPro on 12/3/23.
//

import UIKit

import SignUp
import SignUpInterface
import Core
import DSKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

  private struct SecureDraftQAFixture: Codable, Equatable {
    let value: String
  }

  var window: UIWindow?
  var launcher: LaunchCoordinating?

  func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    guard let windowScene = (scene as? UIWindowScene) else { return }

    runSecureDraftQAIfRequested()

    let window = UIWindow(windowScene: windowScene)

    if let step = UserDefaults.standard.string(forKey: "agreementDocumentPreviewStep") {
      let root = SignupAgreementDocumentPreviewFactory.make(step: step)
      window.rootViewController = UINavigationController(rootViewController: root)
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

  private func runSecureDraftQAIfRequested() {
#if DEBUG
    guard ProcessInfo.processInfo.arguments.contains("--qa-secure-draft-keychain") else { return }

    let key = "synthetic-signup-draft"
    let dataStore = KeychainDataStore(service: "com.tht.signupdemo.qa.secure-draft")
    let store = SecureExpiringModelStore<SecureDraftQAFixture>(
      dataStore: dataStore,
      key: key,
      schemaVersion: 1,
      retentionInterval: 60
    )
    let fixture = SecureDraftQAFixture(value: "FallingQA")

    store.remove()
    let didSave = store.save(fixture)
    let didFetch = store.fetch() == fixture
    store.remove()
    let didRemove = store.fetch() == nil
    UserDefaults.standard.set(
      didSave && didFetch && didRemove ? "pass" : "fail",
      forKey: "secureDraftKeychainQAResult"
    )
#endif
  }
}
