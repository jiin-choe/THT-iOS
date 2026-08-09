//
//  ChatRoom + Reactor.swift
//  ChatRoom
//
//  Created by Kanghos on 2/10/25.
//

import Foundation
import ReactorKit
import Domain
import ChatRoomInterface

extension ChatRoomReactor {
  public enum Action {
    // MARK: Socket
    case send(String, ChatRoomInfo)
    case topicOpenerUsed(ChatRoomInfo, Int)
    case subscribe

    case viewDidLoad
    case paging

    case onBackBtnTap

    case onExitBtnTap
    case onExit

    case onReportBtnTap
    case safetyGuideTap
    case blockTap
    case reportTap(String)
    case onProfile(String)
    case onCancel // Sheet에서 Cancel 누른 액션
    case dismissWithMessage(String)

    // LifeCycle
    case didEnterBackground
    case willEnterForeground
  }

  public enum Mutation {
    case addMessage(ChatMessageItem)
    case insertMessage([Date: [ChatMessageItem]])
    case setInfo(ChatRoomInfo)
    case changeBlurHidden(Bool)
    case showProfile(id: String, ProfileOutputHandler?)
    case showUserReportAlert(UserReportHandler?, (() -> Void)?)
    case showSafetyGuide(ConfirmHandler?)
    case showExitAlert(ConfirmHandler?)
    case dismiss(String?)
    case subscribe
    case showToast(String)
    case setConnected(Bool)
    case clearInput
  }

  public struct State {
    var sections: [ChatViewSection]
    var info: ChatRoomInfo = .empty
    var roomTitle: String? = nil
    var isConnected: Bool = false
    var isBlurHidden: Bool = true
    @Pulse var clearInputTick: Int = 0
    @Pulse var toast: String?
  }
}
