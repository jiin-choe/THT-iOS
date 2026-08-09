//
//  AppCoordinator.swift
//  LikeDemo
//
//  Created by Kanghos on 2023/12/07.
//

import UIKit
import SignUpInterface
import Core
import DSKit
import Domain

final class AppCoordinator: LaunchCoordinator {

  private let signUpBuildable: SignUpBuildable

  init(
    viewControllable: ViewControllable,
    signUpBuildable: SignUpBuildable
  ) {
    self.signUpBuildable = signUpBuildable
    super.init(viewControllable: viewControllable)
  }

  public override func start() {
    signUpFlow()
  }

  func signUpFlow() {
    let signUpCoordinator = self.signUpBuildable.build(rootViewControllable: self.viewControllable)

    attachChild(signUpCoordinator)
    signUpCoordinator.delegate = self
    signUpCoordinator.finishFlow = { _ in }

    let user = PendingUser(phoneNumber: "01089192466")

    // 개발용: 실행 인자 -signupScreen <이름> 으로 특정 단계를 바로 띄운다 (화면별 투어용)
    let screen = UserDefaults.standard.string(forKey: "signupScreen")
    switch screen {
    case "flow":
      self.viewControllable.pushViewController(SignUpFlowPreviewViewController(), animated: true)
    case "policy":        signUpCoordinator.policyFlow(user: user)
    case "nickname":      signUpCoordinator.nicknameFlow(user: user)
    case "gender":        signUpCoordinator.genderPickerFlow(user: user)
    case "preferGender":  signUpCoordinator.preferGenderPickerFlow(user: user)
    case "height":        signUpCoordinator.heightFlow(user: user)
    case "location":      signUpCoordinator.locationFlow(user: user)
    case "interest":      signUpCoordinator.interestFlow(user: user)
    case "idealType":     signUpCoordinator.idealTypeFlow(user: user)
    case "religion":      signUpCoordinator.religionFlow(user: user)
    case "drinkSmoke":    signUpCoordinator.drinkAndSmokeFlow(user: user)
    case "email":         signUpCoordinator.emailFlow(user: user)
    case "introduce":     signUpCoordinator.introduceFlow(user: user)
    case "photo":         signUpCoordinator.photoFlow(user: user)
    case "block":         signUpCoordinator.blockUserFlow(user: user)
    case "complete":      signUpCoordinator.signUpCompleteFlow(user: user)
    default:              signUpCoordinator.start(user)
    }
  }
}

extension AppCoordinator: SignUpCoordinatorDelegate {
  func detachSignUp(_ coordinator: Coordinator, _ option: FinishSignUpOption) {
    detachChild(coordinator)
  }

  func attachSignUp(_ option: SignUpOption) { }
}
