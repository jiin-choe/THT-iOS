//
//  MySettingCoordinator.swift
//  MyPageInterface
//
//  Created by Kanghos on 6/15/24.
//

import UIKit

import MyPageInterface
import DSKit
import Domain

public final class MySettingCoordinator: BaseCoordinator {

  public var finishFlow: ((MySettingCoordinatorOption) -> Void)?

  private let factory: MySettingFactoryType

  public init(
    viewControllable: ViewControllable, factory: MySettingFactoryType
  ) {
    self.factory = factory
    super.init(viewControllable: viewControllable)
  }
}

extension MySettingCoordinator: MySettingCoordinating {
  
  public func settingHomeFlow(_ user: User) {
    let (vm, vc) = factory.makeHomeFlow()
    vm.onMenuItem = { [weak self] section, item in
      self?.navigate(section: section, item: item)
    }
    vm.onBackBtn = { [weak self] in
      self?.viewControllable.popViewController(animated: true)
      self?.finishFlow?(.finish)
    }

    self.viewControllable.pushViewController(vc, animated: true)
  }

  private func navigate(section: MySetting.Section, item: MySetting.MenuItem) {
    switch section {
    case .banner: break
    case .account:
      guard let kind = AccountIdentityKind(menuTitle: item.title) else { return }
      let vc = factory.makeAccountIdentity(
        kind: kind,
        value: item.content,
        onSupport: { [weak self] in self?.inquiryFlow() }
      )
      self.viewControllable.pushViewController(vc, animated: true)
    case .activity:
      self.editUserContactsFlow()
    case .location:
      let vc = factory.makeLocationSettings(address: item.content)
      self.viewControllable.pushViewController(vc, animated: true)
    case .privacy:
      self.privateViewSettingsFlow()
    case .notification:
      item.title == "마케팅 정보 수신"
      ? self.marketingConsentFlow()
      : self.alarmSettingFlow()
    case .support:
      guard let url = item.url else {
        item.title == "안전센터"
        ? self.safetyCenterFlow()
        : self.inquiryFlow()
        return
      }
      self.webViewFlow(item.title, url)
    case .law:
      if let kind = LegalDocumentKind(displayTitle: item.title) {
        self.legalDocumentFlow(kind)
        return
      }
      guard let url = item.url, LegalDocumentURLPolicy.validatedURL(from: url.absoluteString) != nil else {
        Task { @MainActor in
          TFToast.shared.show(message: "문서 주소를 확인할 수 없어요.")
        }
        return
      }
      self.webViewFlow(item.title, url)
    case .accoutSetting:
      self.accountSettingFlow()
    }
  }

  public func editPhoneNumberRootFlow(phoneNumber: String) {
    let (vm, vc) = factory.makePhoneNumberRootFlow(phoneNumber: phoneNumber)
    vm.onUpdate = { [weak self] phoneNumber in
      self?.editPhoneInputFlow(phoneNumber: phoneNumber)
    }
    self.viewControllable.pushViewController(vc, animated: true)
  }
  
  public func editPhoneInputFlow(phoneNumber: String) {
    Task { @MainActor in
      TFToast.shared.show(message: "핸드폰 번호 변경은 곧 지원될 예정이에요.")
    }
  }
  
  public func editPhoneAuthFlow(phoneNumber: String) {
    Task { @MainActor in
      TFToast.shared.show(message: "핸드폰 번호 인증은 곧 지원될 예정이에요.")
    }
  }
  
  public func editEmailRootFlow(email: String) {
    let (vm, vc) = factory.makeEmailRootView(email: email)
    vm.onUpdate = { [weak self] email in
      self?.editEmailFlow(email: email)
    }
    self.viewControllable.pushViewController(vc, animated: true)
  }
  
  public func editEmailFlow(email: String) {
    Task { @MainActor in
      TFToast.shared.show(message: "이메일 변경은 안전한 재인증 절차가 준비된 뒤 지원할 예정이에요.")
    }
  }
  
  public func editUserContactsFlow() {
    let (_, vc) = factory.makeEditUserContacts()
    self.viewControllable.pushViewController(vc, animated: true)
  }
  
  public func alarmSettingFlow() {
    let (_, vc) = factory.makeAlarmSetting()

    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func marketingConsentFlow() {
    let (vm, vc) = factory.makeMarketingConsent()
    vm.onDocument = { [weak self] url in
      self?.webViewFlow("마케팅 정보 수신 동의", url)
    }
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func legalDocumentFlow(_ kind: LegalDocumentKind) {
    let vc = factory.makeLegalDocument(kind)
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func privateViewSettingsFlow() {
    let vc = factory.makePrivateViewSettings()
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func safetyCenterFlow() {
    let vc = factory.makeSafetyCenter(
      onContactBlockTap: { [weak self] in
        self?.editUserContactsFlow()
      },
      onSupportTap: { [weak self] in
        self?.inquiryFlow()
      }
    )
    self.viewControllable.pushViewController(vc, animated: true)
  }
  
  public func accountSettingFlow() {
    let (vm, vc) = factory.makeAccountSetting()
    vm.onRoot = { [weak self] in
      DispatchQueue.main.async {
        self?.finishFlow?(.toRoot)
      }
    }

    vm.onWithDrawal = { [weak self] in
      self?.viewControllable.popViewController(animated: true)
      self?.withdrawalFlow()
    }

    vm.showDeactivateAlert = { [weak self] handler in
      self?.runAlert(handler, type: .deactivate)
    }

    vm.showLogOutAlert = { [weak self] handler in
      self?.runAlert(handler, type: .logout)
    }
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func runAlert(_ handler: AlertHandler, type: MyPageAlertType) {
    let coordinator = factory.buildMyPageCoordinator(rootViewControllable: self.viewControllable)

    coordinator.finishFlow = { [weak self, weak coordinator] in
      self?.detachChild(coordinator)
    }
    attachChild(coordinator)
    coordinator.showAlert(handler, alertType: type)
  }
  
  public func inquiryFlow() {
    let (vm, vc) = factory.makeUserInquiry()
    
    vm.onBackButtonTap = { [weak self] in
      self?.viewControllable.popViewController(animated: true)
    }
    
    self.viewControllable.pushViewController(vc, animated: true)
  }
  
  public func webViewFlow(_ title: String?, _ url: URL) {
    let vc = TFWebViewController(title: title, url: url)
    self.viewControllable.present(vc, animated: true)
  }

  public func withdrawalFlow() {
    let (vm, vc) = factory.makeWithdrawal()
    vm.onSelect = { [weak self] reason in
      self?.withdrawalDetailFlow(reason)
    }
    self.viewControllable.pushViewController(vc, animated: true)
  }

  public func withdrawalDetailFlow(_ reason: WithdrawalReason) {
    let (vm, vc) = factory.makeWithdrawalDetail(reason)
    vm.showWithdrawalConfirmation = { [weak self] handler in
      self?.runAlert(handler, type: .withdrawalRequest)
    }
    vm.onWithdrawComplete = { [weak self] in
      self?.compleflow()
    }
    self.viewControllable.pushViewController(vc, animated: true)
  }

  func compleflow() {
    let vc = factory.makeWithdrawComplete()
    
    self.viewControllable.present(vc, animated: true)
  }
}
