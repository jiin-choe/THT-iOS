//
//  MySettingFactory.swift
//  MyPage
//
//  Created by Kanghos on 12/23/24.
//

import UIKit

import DSKit
import Domain
import MyPageInterface

public protocol MySettingFactoryType {
  var userStore: UserStore { get }
  func makeHomeFlow() -> (MySettingViewModel, ViewControllable)
  func makeAccountIdentity(
    kind: AccountIdentityKind,
    value: String?,
    onSupport: @escaping () -> Void
  ) -> ViewControllable
  func makePhoneNumberRootFlow(phoneNumber: String) -> (PhoneNumberEditRootVM, ViewControllable)
  func makeEmailRootView(email: String) -> (EmailEditRootVM, ViewControllable)
  func makeEditUserContacts() -> (UserContactSettingViewModel, ViewControllable)
  func makeLocationSettings(address: String?) -> ViewControllable
  func makeAccountSetting() -> (AccountSettingViewModel, ViewControllable)
  func makeAlarmSetting() -> (AlarmSettingViewModel, ViewControllable)
  func makeMarketingConsent() -> (MarketingConsentViewModel, ViewControllable)
  func makeLegalDocument(_ kind: LegalDocumentKind) -> ViewControllable
  func makePrivateViewSettings() -> ViewControllable
  func makeSafetyCenter(onContactBlockTap: (() -> Void)?, onSupportTap: (() -> Void)?) -> ViewControllable
  func makeWithdrawal() -> (SelectWithdrawalViewModel, ViewControllable)
  func makeWithdrawalDetail(_ reason: WithdrawalReason) -> (WithdrawalDetailViewModel, ViewControllable)
  func makeWithdrawComplete() -> ViewControllable
  
  func makeUserInquiry() -> (UserInquiryViewModel, ViewControllable)

  func buildInquiryCoordinator(rootViewControllable: (any ViewControllable)) -> InquiryCoordinating
  func buildMyPageCoordinator(rootViewControllable: ViewControllable) -> MyPageAlertCoordinating
}

extension MyPageFactory: MySettingFactoryType {

  public func makeHomeFlow() -> (MySettingViewModel, ViewControllable) {
    let vm = MySettingViewModel(useCase: self.myPageUseCase, userStore: self.userStore)
    let vc = MySettingsViewController(viewModel: vm)
    return (vm, vc)
  }

  public func makeAccountIdentity(
    kind: AccountIdentityKind,
    value: String?,
    onSupport: @escaping () -> Void
  ) -> ViewControllable {
    AccountIdentityReadOnlyViewController(
      presentation: AccountIdentityPresentationPolicy.make(kind: kind, value: value),
      onSupport: onSupport
    )
  }

  // TODO: 기존 꺼 재활용하기 이거 말고 Auth 꺼
  // TODO: 번호를 변경하고 다시 또 변경한다면, factory가 가지고 있는 유저의 번호가 다르다.
  public func makePhoneNumberRootFlow(phoneNumber: String) -> (PhoneNumberEditRootVM, ViewControllable) {
    let vm = PhoneNumberEditRootVM(phoneNumber: phoneNumber)
    let vc = PhoneNumberEditRootVC(viewModel: vm)
    return (vm, vc)
  }

  public func makeEmailRootView(email: String) -> (EmailEditRootVM, ViewControllable) {
    let vm = EmailEditRootVM(email: email)
    let vc = EmailEditRootVC(viewModel: vm)

    return (vm, vc)
  }

  public func makeEditUserContacts() -> (UserContactSettingViewModel, ViewControllable) {
    let vm = UserContactSettingViewModel(useCase: self.myPageUseCase, analytics: analytics)
    let vc = UserContactSettingViewController(viewModel: vm)

    return (vm, vc)
  }

  public func makeLocationSettings(address: String?) -> ViewControllable {
    LocationSettingsReadOnlyViewController(
      presentation: LocationSettingsSafetyPolicy.make(address: address)
    )
  }

  public func makeAccountSetting() -> (AccountSettingViewModel, ViewControllable) {
    let vm = AccountSettingViewModel(useCase: self.myPageUseCase)
    let vc = AccountSettingViewController(viewModel: vm)

    return (vm, vc)
  }

  public func makeAlarmSetting() -> (AlarmSettingViewModel, ViewControllable) {
    let vm = AlarmSettingViewModel(myPageUseCase: myPageUseCase)
    let vc = AlarmSettingViewController(viewModel: vm)

    return (vm, vc)
  }

  public func makeMarketingConsent() -> (MarketingConsentViewModel, ViewControllable) {
    let vm = MarketingConsentViewModel(myPageUseCase: myPageUseCase)
    let vc = MarketingConsentViewController(viewModel: vm)
    return (vm, vc)
  }

  public func makeLegalDocument(_ kind: LegalDocumentKind) -> ViewControllable {
    let useCase = myPageUseCase
    return LegalDocumentViewController(
      viewModel: LegalDocumentViewModel(
        kind: kind,
        fetch: { useCase.fetchLegalDocument(kind) }
      )
    )
  }

  public func makePrivateViewSettings() -> ViewControllable {
    PrivateViewSettingsViewController()
  }

  public func makeSafetyCenter(
    onContactBlockTap: (() -> Void)?,
    onSupportTap: (() -> Void)?
  ) -> ViewControllable {
    let vc = SafetyCenterViewController(analytics: analytics)
    vc.onContactBlockTap = onContactBlockTap
    vc.onSupportTap = onSupportTap
    return vc
  }

  public func makeWithdrawal() -> (SelectWithdrawalViewModel, ViewControllable) {
    let vm = SelectWithdrawalViewModel()
    let vc = SelectWithdrawViewController(viewModel: vm)
    return (vm, vc)
  }

  public func makeWithdrawalDetail(_ reason: WithdrawalReason) -> (WithdrawalDetailViewModel, ViewControllable) {
    let vm = WithdrawalDetailViewModel(
      withdrawalReason: reason,
      withdrawalDetail: WithdrawalReasonDetailProvider.createReasonDetail(reason),
      useCase: myPageUseCase
    )
    let vc = WithdrawalDetailViewController(viewModel: vm)
    return (vm, vc)
  }
  public func makeWithdrawComplete() -> (any Core.ViewControllable) {
    let vc = WithdrawalCompleteViewController()
    vc.modalPresentationStyle = .overFullScreen
    return vc
  }
  
  public func makeUserInquiry() -> (UserInquiryViewModel, any ViewControllable) {
    let vm = UserInquiryViewModel(useCase: self.myPageUseCase)
    let vc = UserInquiryViewController(viewModel: vm)
    return (vm, vc)
  }
}

extension MyPageFactory {
  public func buildMyPageCoordinator(rootViewControllable: ViewControllable) -> MyPageAlertCoordinating {

    let coordinator = MyPageAlertCoordinator(viewControllable: rootViewControllable)

    return coordinator
  }

  public func buildInquiryCoordinator(rootViewControllable: (any ViewControllable)) -> InquiryCoordinating {
    inquiryBuilder.build(rootViewControllable: rootViewControllable)
  }
}
