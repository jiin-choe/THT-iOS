//
//  ChatRoomViewController.swift
//  ChatInterface
//
//  Created by Kanghos on 2024/01/14.
//

import UIKit

import Core
import DSKit
import Domain
import ReactorKit

final class ChatRoomViewController: TFBaseViewController, View {
  typealias Reactor = ChatRoomReactor
  private lazy var mainView = ChatRoomView()
  

  init(reactor: Reactor) {
    super.init(nibName: nil, bundle: nil)
    self.reactor = reactor
  }

  override func loadView() {
    self.view = mainView
  }

  override func navigationSetting() {
    super.navigationSetting()

    navigationItem.leftBarButtonItem = self.mainView.backButton
    navigationItem.rightBarButtonItems = [self.mainView.exitButton, self.mainView.reportButton, ]
  }

  func bind(reactor: Reactor) {
    self.mainView.setupDataSource()
    // Action
    Observable<Reactor.Action>.merge(
      NotificationCenter.default.rx.notification(UIScene.didEnterBackgroundNotification)
        .map { _ in Reactor.Action.didEnterBackground },
      NotificationCenter.default.rx.notification(UIScene.willEnterForegroundNotification)
        .map { _ in Reactor.Action.willEnterForeground },
      rx.viewDidLoad.map { _ in Reactor.Action.viewDidLoad },
//      mainView.chatInputView.rx.sendButtonTap.map(Reactor.Action.send),
      mainView.backButton.rx.tap.map { Reactor.Action.onBackBtnTap },
      mainView.reportButton.rx.tap.map { Reactor.Action.onReportBtnTap },
      mainView.exitButton.rx.tap.map { Reactor.Action.onExitBtnTap }
    )
    .bind(to: reactor.action)
    .disposed(by: disposeBag)

    mainView.openerButton.rx.tap
      .withLatestFrom(reactor.state.map(\.info))
      .bind(with: self) { owner, info in
        let draft = owner.mainView.applyTopicOpener(info)
        owner.mainView.markOpenerDrafted()
        reactor.action.onNext(.topicOpenerUsed(info, draft.count))
      }
      .disposed(by: disposeBag)

    mainView.chatInputView.rx.sendButtonTap
      .withLatestFrom(reactor.state.map(\.info)) { Reactor.Action.send($0, $1) }
      .bind(to: reactor.action)
      .disposed(by: disposeBag)

    // State
    reactor.state.compactMap(\.info)
      .subscribe(with: self) { owner, info in
        owner.title = info.title
        owner.mainView.topicBind(info.talkSubject, info.talkIssue)
        owner.updateConversationChrome(info: info, sections: reactor.currentState.sections, isConnected: reactor.currentState.isConnected)
      }
      .disposed(by: disposeBag)

    reactor.state.map(\.sections)
      .subscribe(with: self) { owner, sections in
        owner.updateConversationChrome(info: reactor.currentState.info, sections: sections, isConnected: reactor.currentState.isConnected)
      }
      .disposed(by: disposeBag)

    reactor.state.map(\.isConnected)
      .distinctUntilChanged()
      .subscribe(with: self) { owner, isConnected in
        owner.updateConversationChrome(info: reactor.currentState.info, sections: reactor.currentState.sections, isConnected: isConnected)
      }
      .disposed(by: disposeBag)

    reactor.state.map(\.sections)
      .subscribe(on: MainScheduler.instance)
      .filter { !$0.isEmpty }
      .do(onNext: { [weak self] sections in
          self?.mainView.applySnapshot(items: sections)
      })
      .subscribe(with: self) { owner, sections in
        owner.mainView.scrollToBottom()
      }
      .disposed(by: disposeBag)
    reactor.state.compactMap(\.isBlurHidden)
      .bind(to: mainView.visualEffectView.rx.isHidden)
      .disposed(by: disposeBag)

    reactor.pulse(\.$toast)
      .compactMap { $0 }
      .bind(to: TFToast.shared.rx.makeToast)
      .disposed(by: disposeBag)

    reactor.pulse(\.$clearInputTick)
      .skip(1)
      .subscribe(with: self) { owner, _ in
        owner.mainView.chatInputView.clearDraft()
      }
      .disposed(by: disposeBag)
  }

  private func updateConversationChrome(info: ChatRoomInfo, sections: [ChatViewSection], isConnected: Bool) {
    guard info.chatRoomIdx >= 0 else {
      mainView.setEmptyStateHidden(true, info: info, isConnected: isConnected)
      mainView.setOpenerHidden(true)
      mainView.setSafetyGuideHidden(true)
      mainView.setChatInputEnabled(false)
      return
    }

    let hasMessages = sections.contains { !$0.items.isEmpty }
    let hasTopic = !info.talkSubject.isEmpty || !info.talkIssue.isEmpty
    let canChat = info.isChatAble && isConnected

    mainView.setEmptyStateHidden(hasMessages, info: info, isConnected: isConnected)
    mainView.setOpenerHidden(!hasTopic || hasMessages || !canChat)
    mainView.setSafetyGuideHidden(hasMessages || !info.isChatAble)
    mainView.setChatInputEnabled(canChat)
  }
}
