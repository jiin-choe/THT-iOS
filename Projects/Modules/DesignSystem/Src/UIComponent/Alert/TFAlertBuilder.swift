//
//  TFAlertBuilder.swift
//  DSKit
//
//  Created by Kanghos on 6/18/24.
//

import Foundation

import Core

enum TFSafetyAlertCopy {
  static let blockMessage = "서로의 추천과 프로필에서 보이지 않고, 진행 중인 채팅이 종료됩니다. 차단은 신고를 접수하지 않습니다."

  static func reportConfirmationMessage(reason: String) -> String {
    "선택한 사유: \(reason)\n신고는 차단과 별도이며, 접수 후 운영팀이 내용을 검토합니다."
  }
}

public final class TFAlertBuilder {
  // MARK: Domain에 종속된 Component 대신 추상화하기

  public static func makeUserReportAlert(
    listener: ReportAlertListener
  ) -> TFAlertViewController {
    let contentView = TFUserAlertContentView()

    let alert = TFAlertViewController(contentView: contentView, dimColor: DSKitAsset.Color.clear.color)

    contentView.didSelectMenu = { [weak alert] menu in
      presentReportConfirmation(
        after: alert,
        reason: menu.label,
        confirmAction: { listener.didTapAction(.didTap(menu)) },
        cancelAction: { listener.didTapAction(.cancel) }
      )
    }

    alert.addActionToButton(title: "취소", withSeparator: true) { [weak alert] in
      alert?.dismiss(animated: false) {
        listener.didTapAction(.cancel)
      }
    }

    alert.addActionToDim { [weak alert] in
      alert?.dismiss(animated: false) {
        listener.didTapAction(.cancel)
      }
    }
    return alert
  }

  public static func makeBlockOrReportAlert(
    listener: BlockOrReportAlertListener
  ) -> TFAlertViewController {
    let alert = TFAlertViewController()
    alert.addActionToButton(title: "신고하기") { [weak alert] in
      alert?.dismiss(animated: false) {
        listener.didTapAction(.report)
      }
    }
    alert.addActionToButton(title: "차단하기", withSeparator: true) { [weak alert] in
      alert?.dismiss(animated: false) {
        listener.didTapAction(.block)
      }
    }

    alert.addActionToDim { [weak alert] in
      alert?.dismiss(animated: false) {
        listener.didTapAction(.cancel)
      }
    }
    return alert
  }

  public static func makeBlockAlert(listener: BlockAlertListener) -> TFAlertViewController {
    let alert = TFAlertViewController(
      titleText: "차단할까요?",
      messageText: TFSafetyAlertCopy.blockMessage,
      dimColor: DSKitAsset.Color.clear.color
    )

    alert.addActionToButton(title: "차단하기") { [weak alert] in
      alert?.dismiss(animated: false) {
        listener.didTapAction(.block)
      }
    }

    alert.addActionToButton(title: "취소", withSeparator: true) { [weak alert] in
      alert?.dismiss(animated: false) {
        listener.didTapAction(.cancel)
      }
    }

    alert.addActionToDim { [weak alert] in
      alert?.dismiss(animated: false) {
        listener.didTapAction(.cancel)
      }
    }

    return alert
  }
}

extension TFAlertBuilder {
  public static func makeUserReportAlert(
    topAction: (() -> Void)?,
    bottomAction: (() -> Void)?,
    cancelAction: (() -> Void)?
  ) -> ViewControllable {
    makeTwoBtnAlert(
      topTitle: "신고하기", bottomTitle: "차단하기",
      topAction: topAction,
      bottomAction: bottomAction,
      cancelAction: cancelAction)
  }
  public static func makeTwoBtnAlert(
    topTitle: String,
    bottomTitle: String,
    topAction: (() -> Void)?,
    bottomAction: (() -> Void)?,
    cancelAction: (() -> Void)?
  ) -> ViewControllable {
    let alert = TFAlertViewController()
    alert.addActionToButton(title: topTitle) { [weak alert] in
      alert?.dismiss(animated: false) {
        topAction?()
      }
    }
    alert.addActionToButton(title: bottomTitle, withSeparator: true) { [weak alert] in
      alert?.dismiss(animated: false) {
        bottomAction?()
      }
    }

    alert.addActionToDim { [weak alert] in
      alert?.dismiss(animated: false) {
        cancelAction?()
      }
    }
    alert.modalTransitionStyle = .crossDissolve
    return alert
  }

  public static func makeBlockAlert(
    topAction: (() -> Void)?,
    cancelAction: (() -> Void)?
  ) -> ViewControllable {
    let alert = TFAlertViewController(
      titleText: "차단할까요?",
      messageText: TFSafetyAlertCopy.blockMessage
    )

    alert.addActionToButton(title: "차단하기") { [weak alert] in
      alert?.dismiss(animated: false) {
        topAction?()
      }
    }

    alert.addActionToButton(title: "취소", withSeparator: true) { [weak alert] in
      alert?.dismiss(animated: false) {
        cancelAction?()
      }
    }

    alert.addActionToDim { [weak alert] in
      alert?.dismiss(animated: false) {
        cancelAction?()
      }
    }
    alert.modalTransitionStyle = .crossDissolve
    return alert
  }

  public static func makeReportAlert(
    selectAction: ((String) -> Void)?,
    cancelAction: (() -> Void)?
  ) -> TFAlertViewController {
    let contentView = TFUserAlertContentView()

    let alert = TFAlertViewController(contentView: contentView)

    contentView.didSelectMenu = { [weak alert] menu in
      presentReportConfirmation(
        after: alert,
        reason: menu.label,
        confirmAction: { selectAction?(menu.key) },
        cancelAction: cancelAction
      )
    }

    alert.addActionToButton(title: "취소", withSeparator: true) { [weak alert] in
      alert?.dismiss(animated: false) {
        cancelAction?()
      }
    }

    alert.addActionToDim { [weak alert] in
      alert?.dismiss(animated: false) {
        cancelAction?()
      }
    }
    alert.modalTransitionStyle = .crossDissolve
    return alert
  }

  public static func makeReportConfirmationAlert(
    reason: String,
    confirmAction: @escaping () -> Void,
    cancelAction: (() -> Void)?
  ) -> TFAlertViewController {
    let confirmation = TFAlertViewController(
      titleText: "신고를 접수할까요?",
      messageText: TFSafetyAlertCopy.reportConfirmationMessage(reason: reason)
    )

    confirmation.addActionToButton(title: "신고 접수") { [weak confirmation] in
      confirmation?.dismiss(animated: false) {
        confirmAction()
      }
    }
    confirmation.addActionToButton(title: "취소", withSeparator: true) { [weak confirmation] in
      confirmation?.dismiss(animated: false) {
        cancelAction?()
      }
    }
    confirmation.addActionToDim { [weak confirmation] in
      confirmation?.dismiss(animated: false) {
        cancelAction?()
      }
    }
    confirmation.modalTransitionStyle = .crossDissolve
    return confirmation
  }

}

private extension TFAlertBuilder {
  static func presentReportConfirmation(
    after reasonAlert: TFAlertViewController?,
    reason: String,
    confirmAction: @escaping () -> Void,
    cancelAction: (() -> Void)?
  ) {
    guard let reasonAlert, let presenter = reasonAlert.presentingViewController else {
      cancelAction?()
      return
    }

    let confirmation = makeReportConfirmationAlert(
      reason: reason,
      confirmAction: confirmAction,
      cancelAction: cancelAction
    )

    reasonAlert.dismiss(animated: false) {
      presenter.present(confirmation, animated: false)
    }
  }
}
