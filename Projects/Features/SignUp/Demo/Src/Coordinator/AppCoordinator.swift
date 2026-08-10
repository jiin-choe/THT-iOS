//
//  AppCoordinator.swift
//  LikeDemo
//
//  Created by Kanghos on 2023/12/07.
//

import UIKit
import SignUp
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

    let user = PendingUser(phoneNumber: "01000000000")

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
    case "coarseRegion":  signUpCoordinator.syntheticCoarseRegionFlow(user: user) { _ in }
    case "shortRecovery":
      signUpCoordinator.syntheticCoarseRegionFlow(user: user) { _ in }
      DispatchQueue.main.async {
        self.viewControllable.uiController.present(
          ShortSignupSubmissionRecoveryPreviewFactory.shortSignupSubmissionRecovery(),
          animated: false
        )
      }
    case "shortPhotoRecovery":
      signUpCoordinator.start(
        syntheticShortPreviewUser,
        phoneVerificationToken: "synthetic-phone-proof"
      )
      DispatchQueue.main.async {
        self.viewControllable.uiController.present(
          ShortSignupSubmissionRecoveryPreviewFactory.shortSignupPhotoRecovery(),
          animated: false
        )
      }
    case "shortReauthentication":
      signUpCoordinator.start(
        syntheticShortPreviewUser,
        phoneVerificationToken: "synthetic-phone-proof"
      )
      DispatchQueue.main.async {
        self.viewControllable.uiController.present(
          ShortSignupSubmissionRecoveryPreviewFactory.shortSignupReauthentication(),
          animated: false
        )
      }
    case "shortFlow":     signUpCoordinator.start(user, phoneVerificationToken: "synthetic-phone-proof")
    case "shortPhoto":    signUpCoordinator.start(
      syntheticShortPreviewUser,
      phoneVerificationToken: "synthetic-phone-proof"
    )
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

  private var syntheticShortPreviewUser: PendingUser {
    let agreements = [
      "serviceUseAgree": true,
      "personalPrivacyInfoAgree": true,
      "locationServiceAgree": true,
      "marketingAgree": false
    ]
    let evidence = SignUpAgreementEvidence.supportedNames.compactMap { name in
      SignUpAgreementEvidence(
        name: name,
        documentVersion: "preview-2026-08-05.1",
        locale: "ko-KR",
        decision: agreements[name] == true ? .accepted : .declined
      )
    }
    return PendingUser(
      phoneNumber: "01000000001",
      name: "FallingPreview",
      birthday: "2002.01.01",
      gender: .male,
      preferGender: .female,
      userAgreements: agreements,
      agreementEvidence: evidence
    )
  }
}

extension AppCoordinator: SignUpCoordinatorDelegate {
  func detachSignUp(_ coordinator: Coordinator, _ option: FinishSignUpOption) {
    detachChild(coordinator)
  }

  func attachSignUp(_ option: SignUpOption) { }
}
