//
//  MyPageAlertCoordinating.swift
//  MyPageInterface
//
//  Created by Kanghos on 6/15/24.
//

import Foundation

import Core

public protocol MyPageAlertCoordinating: Coordinator {
  var finishFlow: (() -> Void)? { get set }
  func showAlert(_ handler: AlertHandler, alertType: MyPageAlertType)
}

public enum MyPageAlertType {
  case logout
  case deactivate
  case withdrawalRequest

  public var title: String {
    switch self {
    case .logout:
      "로그아웃하시겠어요?"
    case .deactivate:
      AccountWithdrawalCopy.entryConfirmationTitle
    case .withdrawalRequest:
      AccountWithdrawalCopy.finalConfirmationTitle
    }
  }

  public var message: String? {
    switch self {
    case .logout:
      return nil
    case .deactivate:
      return AccountWithdrawalCopy.entryConfirmationMessage
    case .withdrawalRequest:
      return AccountWithdrawalCopy.finalConfirmationMessage
    }
  }

  public var topActionTitle: String {
    switch self {
    case .logout:
      "확인"
    case .deactivate:
      AccountWithdrawalCopy.entryConfirmationAction
    case .withdrawalRequest:
      AccountWithdrawalCopy.finalConfirmationAction
    }
  }

  public var bottomActonTitle: String {
    return "취소"
  }
}
