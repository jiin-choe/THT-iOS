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
    let optionalProfileEditStep = UserDefaults.standard.string(forKey: "optionalProfileEditPreviewStep")
    let accountIdentityStep = UserDefaults.standard.string(forKey: "accountIdentityPreviewStep")
    let accountWithdrawalStep = UserDefaults.standard.string(forKey: "accountWithdrawalPreviewStep")
    let contactExclusionStep = UserDefaults.standard.string(forKey: "contactExclusionPreviewStep")
    let locationSettingsStep = UserDefaults.standard.string(forKey: "locationSettingsPreviewStep")
    let userInquiryStep = UserDefaults.standard.string(forKey: "userInquiryPreviewStep")
    let root: UIViewController
    if let optionalProfileEditStep {
      root = OptionalProfileEditPreviewFactory.make(step: optionalProfileEditStep)
    } else if let userInquiryStep {
      root = UserInquiryPreviewFactory.make(step: userInquiryStep)
    } else if let locationSettingsStep {
      root = LocationSettingsPreviewFactory.make(step: locationSettingsStep)
    } else if let contactExclusionStep {
      root = ContactExclusionPreviewFactory.make(step: contactExclusionStep)
    } else if let accountWithdrawalStep {
      root = AccountWithdrawalPreviewFactory.make(step: accountWithdrawalStep)
    } else if let accountIdentityStep {
      root = AccountIdentityPreviewFactory.make(step: accountIdentityStep)
    } else if let profileCompletionStep {
      root = ProfileCompletionPreviewFactory.make(step: profileCompletionStep)
    } else if let legalDocumentStep {
      root = LegalDocumentPreviewFactory.make(step: legalDocumentStep)
    } else if let marketingStep {
      root = MarketingConsentPreviewFactory.make(step: marketingStep)
    } else {
      let alarmStep = UserDefaults.standard.string(forKey: "alarmPreviewStep") ?? "default"
      root = AlarmSettingPreviewFactory.make(step: alarmStep)
    }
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
