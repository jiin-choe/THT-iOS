//
//  ChatRoomCoordinator.swift
//  ChatRoom
//
//  Created by Kanghos on 1/6/25.
//

import UIKit
import Core
import Domain
import DSKit
import ChatRoomInterface

public final class ChatRoomCoordinator: BaseCoordinator, ChatRoomCoordinating {
  
  private let factory: ChatRoomFactory

  public var finishFlow: ((String?) -> Void)?

  public init(factory: ChatRoomFactory, _ rootViewController: ViewControllable) {
    self.factory = factory
    super.init(viewControllable: rootViewController)
  }

  public override func start() {
    (self.viewControllable.uiController as? UINavigationController)?.delegate = TransitionManager.shared
  }

  public func chatRoomFlow(_ id: String) {
    let (vc, vm) = factory.makeChatRoom(id)

    vm.onBack = { [weak self] message in
      self?.viewControllable.popViewController(animated: true)
      self?.finishFlow?(message)
    }

    vm.onExit = { [weak self] handler in
      guard let self else { return }
      AlertHelper.makeExitAlert(viewControllable, handler: handler)
    }

    vm.onReport = { [weak viewControllable] handler, safetyHandler in
      guard let viewControllable else { return }
      AlertHelper.chatRoomUserReportAlert(viewControllable, handler, safetyAction: safetyHandler)
    }

    vm.onSafetyGuide = { [weak viewControllable] handler in
      guard let viewControllable else { return }
      AlertHelper.chatSafetyGuideAlert(viewControllable, handler)
    }

    vm.onProfile = { [weak self] item, handler in
      guard let self else { return }
      self.profileFlow(item, handler)
    }

    viewControllable.pushViewController(vc, animated: true)
  }

  public func profileFlow(_ item: ProfileItem, _ handler: ProfileOutputHandler?) {
    TransitionManager.shared.modalTransition = nil

    let (vc, vm) = factory.makeProfile(item)

    vm.onReport = { [weak viewControllable] handelr in
      guard let viewControllable else { return }
      AlertHelper.userReportAlert(viewControllable, handelr)
    }

    vm.onDismiss = { [weak self] need in
      TransitionManager.shared.modalTransition = need
      ? RotatateTransition() : nil
      self?.viewControllable.dismiss()
    }

    vm.handler = handler
    vc.uiController.transitioningDelegate = TransitionManager.shared
    viewControllable.present(vc, animated: true)
  }
}

extension AlertHelper {
  static func chatRoomUserReportAlert(
    _ viewControllable: ViewControllable,
    _ handler: UserReportHandler?,
    safetyAction: (() -> Void)?
  ) {
    let alert = TFAlertViewController(
      titleText: "도움이 필요하신가요?",
      messageText: "불편한 대화는 신고하거나 차단할 수 있고, 먼저 안전 가이드를 확인할 수도 있어요."
    )

    alert.addActionToButton(title: "신고하기") { [weak alert, weak viewControllable] in
      alert?.dismiss(animated: false) {
        let reportAlert = TFAlertBuilder.makeReportAlert(
          selectAction: { menu in
            handler?(.report(menu))
          },
          cancelAction: {
            handler?(.cancel)
          }
        )
        viewControllable?.present(reportAlert, animated: true)
      }
    }

    alert.addActionToButton(title: "차단하기", withSeparator: true) { [weak alert, weak viewControllable] in
      alert?.dismiss(animated: false) {
        let blockAlert = TFAlertBuilder.makeBlockAlert(
          topAction: {
            handler?(.block)
          },
          cancelAction: {
            handler?(.cancel)
          }
        )
        viewControllable?.present(blockAlert, animated: true)
      }
    }

    alert.addActionToButton(title: "안전 가이드 보기", withSeparator: true) { [weak alert] in
      alert?.dismiss(animated: false) {
        safetyAction?()
      }
    }

    alert.addActionToButton(title: "취소", withSeparator: true) { [weak alert] in
      alert?.dismiss(animated: false) {
        handler?(.cancel)
      }
    }

    alert.addActionToDim { [weak alert] in
      alert?.dismiss(animated: false) {
        handler?(.cancel)
      }
    }

    alert.modalTransitionStyle = .crossDissolve
    viewControllable.present(alert, animated: true)
  }

  static func chatSafetyGuideAlert(
    _ viewControllable: ViewControllable,
    _ handler: ConfirmHandler?
  ) {
    let alert = TFAlertViewController(
      titleText: "안전하게 대화하기",
      messageText: "금전 요구, 외부 링크, 개인정보 요청은 응하지 말고 신고해주세요. 첫 만남은 공개된 장소에서 진행하고, 미성년자나 착취가 의심되는 상황은 즉시 신고해주세요."
    )

    alert.addActionToButton(title: "확인") { [weak alert] in
      alert?.dismiss(animated: false) {
        handler?(.confirm)
      }
    }

    alert.addActionToDim { [weak alert] in
      alert?.dismiss(animated: false) {
        handler?(.cancel)
      }
    }

    alert.modalTransitionStyle = .crossDissolve
    viewControllable.present(alert, animated: true)
  }

  static func makeExitAlert(
    _ viewController: ViewControllable,
    handler: ConfirmHandler?
  ) {
    let alert = makeExitAlert {
      handler?(.confirm)
    } cancelAction: {
      handler?(.cancel)
    }
    viewController.present(alert, animated: true)
  }
  static func makeExitAlert(
    topAction: (() -> Void)?,
    cancelAction: (() -> Void)?
  ) -> ViewControllable {
    let alert = TFAlertViewController(
      titleText: "채팅을 종료할까요?",
      messageText: "더 이상 채팅을 이어갈 수 없어요."
    )

    alert.addActionToButton(title: "나가기") { [weak alert] in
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
}
