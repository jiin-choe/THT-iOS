//
//  SceneDelegate.swift
//  App
//
//  Created by Hoo's MacBookPro on 12/3/23.
//

import UIKit

import MyPage
import MyPageInterface
import Core
import DSKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

  var window: UIWindow?
  var launcher: LaunchCoordinating?

  func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    guard let windowScene = scene as? UIWindowScene else { return }

    let legalDocumentStep = UserDefaults.standard.string(forKey: "legalDocumentPreviewStep")
    let marketingStep = UserDefaults.standard.string(forKey: "marketingPreviewStep")
    let profileCompletionStep = UserDefaults.standard.string(forKey: "profileCompletionPreviewStep")
    let accountIdentityStep = UserDefaults.standard.string(forKey: "accountIdentityPreviewStep")
    let accountWithdrawalStep = UserDefaults.standard.string(forKey: "accountWithdrawalPreviewStep")
    let contactExclusionStep = UserDefaults.standard.string(forKey: "contactExclusionPreviewStep")
    let locationSettingsStep = UserDefaults.standard.string(forKey: "locationSettingsPreviewStep")
    let root = locationSettingsStep.map(LocationSettingsPreviewFactory.make)
      ?? contactExclusionStep.map(ContactExclusionPreviewFactory.make)
      ?? accountWithdrawalStep.map(AccountWithdrawalPreviewFactory.make)
      ?? accountIdentityStep.map(AccountIdentityPreviewFactory.make)
      ?? profileCompletionStep.map(ProfileCompletionPreviewFactory.make)
      ?? legalDocumentStep.map(LegalDocumentPreviewFactory.make)
      ?? marketingStep.map(MarketingConsentPreviewFactory.make)
      ?? AlarmSettingPreviewFactory.make(step: UserDefaults.standard.string(forKey: "alarmPreviewStep") ?? "default")
    let navigationController = UINavigationController(rootViewController: root)
    navigationController.navigationBar.prefersLargeTitles = false

    let window = UIWindow(windowScene: windowScene)
    window.rootViewController = navigationController
    window.makeKeyAndVisible()
    self.window = window
  }

  func sceneDidDisconnect(_ scene: UIScene) { }

  func sceneDidBecomeActive(_ scene: UIScene) { }

  func sceneWillResignActive(_ scene: UIScene) { }

  func sceneWillEnterForeground(_ scene: UIScene) { }

  func sceneDidEnterBackground(_ scene: UIScene) { }
}
