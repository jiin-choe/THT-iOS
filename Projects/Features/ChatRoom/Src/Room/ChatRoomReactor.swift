//
//  ChatRoomViewModel.swift
//  ChatInterface
//
//  Created by Kanghos on 2024/01/14.
//

import Foundation

import Core
import Domain

import RxSwift
import RxCocoa
import ReactorKit
import ChatRoomInterface

public final class ChatRoomReactor: ChatRoomOutputType, Reactor {
  public var initialState: State
  
  // MARK: Cooridnator
  
  public var onExit: ((ConfirmHandler?) -> Void)?
  public var onReport: ((UserReportHandler?, (() -> Void)?) -> Void)?
  public var onSafetyGuide: ((ConfirmHandler?) -> Void)?
  public var onBack: ((String?) -> Void)?
  public var onProfile: ((ProfileItem, ProfileOutputHandler?) -> Void)?
  
  // MARK: Domain
  private let chatUsecase: ChatUseCaseInterface
  private let userUseCase: UserDomainUseCaseInterface
  private let talkUseCase: TalkUseCaseInterface
  private let analytics: ProductAnalytics
  private let id: String
  
  private var disposeBag = DisposeBag()
  private var hasTrackedFirstMessageSent = false
  private var isExitInFlight = false
  private var isSafetyActionInFlight = false
  
  public init(
    chatUseCase: ChatUseCaseInterface,
    userUseCase: UserDomainUseCaseInterface,
    talkUseCase: TalkUseCaseInterface,
    analytics: ProductAnalytics,
    id: String
  ) {
    self.talkUseCase = talkUseCase
    self.userUseCase = userUseCase
    self.chatUsecase = chatUseCase
    self.analytics = analytics
    self.id = id
    self.initialState = State(sections: [])
    TFLogger.cycle(name: self)
  }
  deinit { TFLogger.cycle(name: self) }
}

extension ChatRoomReactor {
  public func mutate(action: Action) -> Observable<Mutation> {
    switch action {
    case .viewDidLoad:
      talkUseCase.bind()
      talkUseCase.connect()
      return .concat([
        self.chatUsecase.room(id)
          .asObservable()
          .map(Mutation.setInfo)
          .catch { [weak self] error in
            self?.trackChatRoomLoadFailed(source: "room", error: error)
            return .just(.showToast("채팅방 정보를 불러오지 못했어요. 잠시 후 다시 들어와 주세요."))
          },
        self.chatUsecase.history(roomIdx: id, chatIdx: nil, size: 10)
          .asObservable()
          .map(Mutation.insertMessage)
          .catch { [weak self] error in
            self?.trackChatRoomLoadFailed(source: "history", error: error)
            return .just(.showToast("이전 메시지를 불러오지 못했어요. 새 메시지는 보낼 수 있어요."))
          }
      ])
    case .willEnterForeground:
      talkUseCase.bind()
      talkUseCase.connect()
      return .empty()
    case .didEnterBackground:
      talkUseCase.disconnect()
      return .empty()
    case .paging: return .empty()
    case .onExitBtnTap:
      return .from([
        .changeBlurHidden(false),
        .showExitAlert { [weak self] select in
          switch select {
          case .confirm: self?.action.onNext(.onExit)
          case .cancel: self?.action.onNext(.onCancel)
          }
        }
      ])
    case .onExit:
      guard !isExitInFlight else {
        return .just(.showToast("이미 처리 중이에요. 잠시만 기다려주세요."))
      }
      isExitInFlight = true
      return .concat([
        .just(.changeBlurHidden(true)),
        chatUsecase.out(id)
          .asObservable()
          .map { [weak self] _ in
            self?.talkUseCase.disconnect()
            return Mutation.dismiss(nil)
          }
          .catch { _ in
            .just(.showToast("채팅방 나가기를 완료하지 못했어요. 잠시 후 다시 시도해주세요."))
          }
      ])
      .do(onDispose: { [weak self] in
        self?.isExitInFlight = false
      })
    case .onReportBtnTap:
      return .from([
        .changeBlurHidden(false),
        .showUserReportAlert({ [weak self] select in
          switch select {
          case .block: self?.action.onNext(.blockTap)
          case let .report(reason): self?.action.onNext(.reportTap(reason))
          case .cancel: self?.action.onNext(.onCancel)
          }
        }, { [weak self] in
          self?.action.onNext(.safetyGuideTap)
        })
      ])
    case .safetyGuideTap:
      analytics.track(.safetyCenterViewed(source: "chat_room_report_menu"))
      return .just(.showSafetyGuide { [weak self] _ in
        self?.action.onNext(.onCancel)
      })
    case let .reportTap(reason):
      guard !isSafetyActionInFlight else {
        return .just(.showToast("이미 처리 중이에요. 잠시만 기다려주세요."))
      }
      isSafetyActionInFlight = true
      return .concat([
        .just(.changeBlurHidden(true)),
        userUseCase.userReport(.reportUsers(self.currentState.info.participants.map(\.id), reason))
          .asObservable()
          .flatMap { [weak self] message -> Observable<Mutation> in
            guard let self else { return .empty() }
            guard !self.isReportFailureMessage(message) else {
              return .just(.showToast(message))
            }
            self.trackReportAction(source: "chat_room_report")
            self.talkUseCase.disconnect()
            return .just(.dismiss(message))
          }
      ])
      .do(onDispose: { [weak self] in
        self?.isSafetyActionInFlight = false
      })
    case .blockTap:
      guard !isSafetyActionInFlight else {
        return .just(.showToast("이미 처리 중이에요. 잠시만 기다려주세요."))
      }
      isSafetyActionInFlight = true
      return .concat([
        .just(.changeBlurHidden(true)),
        userUseCase.userReport(.blockUsers(self.currentState.info.participants.map(\.id)))
          .asObservable()
          .flatMap { [weak self] message -> Observable<Mutation> in
            guard let self else { return .empty() }
            guard !self.isReportFailureMessage(message) else {
              return .just(.showToast(message))
            }
            self.trackReportAction(source: "chat_room_block")
            self.talkUseCase.disconnect()
            return .just(.dismiss(message))
          }
      ])
      .do(onDispose: { [weak self] in
        self?.isSafetyActionInFlight = false
      })
    case .onCancel:
      return .just(.changeBlurHidden(true))
    case .onBackBtnTap:
      talkUseCase.disconnect()
      return .just(.dismiss(nil))
    case let .onProfile(id):
      return .from([
        .changeBlurHidden(false),
        .showProfile(id: id) { [weak self] select in
          guard let self else { return }
          switch select {
          case .cancel:
            self.action.onNext(.onCancel)
          case .toast(let msg):
            self.action.onNext(.onCancel)
            self.action.onNext(.dismissWithMessage(msg))
          }
        }
      ])
    case let .dismissWithMessage(msg):
      talkUseCase.disconnect()
      return .just(.dismiss(msg))
    case .subscribe:
      talkUseCase.subscribe(topic: "/sub/chat/\(id)")
      return .empty()
    case let .send(message, info):
      let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
      guard !trimmedMessage.isEmpty else { return .empty() }
      let messageLength = trimmedMessage.count
      let participantCount = info.participants.count
      guard info.isChatAble else {
        analytics.track(
          .messageSendFailed(
            chatRoomID: id,
            reason: "chat_disabled",
            messageLength: messageLength,
            participantCount: participantCount
          )
        )
        return .just(.showToast("더 이상 채팅을 이어갈 수 없어요."))
      }
      guard currentState.isConnected else {
        analytics.track(
          .messageSendFailed(
            chatRoomID: id,
            reason: "socket_disconnected",
            messageLength: messageLength,
            participantCount: participantCount
          )
        )
        return .just(.showToast("연결을 확인하고 다시 보내주세요."))
      }
      if shouldTrackFirstMessageSent() {
        analytics.track(.firstMessageSent(chatRoomID: id, messageLength: messageLength, participantCount: participantCount))
      }
      analytics.track(.messageSent(chatRoomID: id, messageLength: messageLength, participantCount: participantCount))
      talkUseCase.send(
        destination: "/pub/chat/\(id)",
        message: trimmedMessage, participant: info.participants)
      return .just(.clearInput)
    case let .topicOpenerUsed(info, draftLength):
      let hasTopic = !info.talkSubject.isEmpty || !info.talkIssue.isEmpty
      analytics.track(.topicOpenerUsed(chatRoomID: id, hasTopic: hasTopic, draftLength: draftLength))
      return .just(.showToast("초안을 넣었어요. 편하게 고쳐 보내세요."))
    }
  }
  
  public func transform(mutation: Observable<Mutation>) -> Observable<Mutation> {
    let chatEvent = talkUseCase.listen()
      .compactMap { type -> Mutation? in
        switch type {
        case .message(let message):
          return Mutation.addMessage(message)
        case .connected:
          return Mutation.setConnected(true)
        case .disconnected:
          return Mutation.setConnected(false)
        }
      }
    return Observable.merge(mutation, chatEvent)
  }
  
  public func reduce(state: State, mutation: Mutation) -> State {
    var state = state
    switch mutation {
    case .subscribe:
      action.onNext(.subscribe)
    case let .showExitAlert(handler):
      self.onExit?(handler)
    case let .showUserReportAlert(handler, safetyHandler):
      self.onReport?(handler, safetyHandler)
    case let .showSafetyGuide(handler):
      self.onSafetyGuide?(handler)
    case let .dismiss(toast):
      self.onBack?(toast)
    case let .showProfile(id, handler):
      self.onProfile?(ProfileItem(id: id, topic: state.info.talkSubject, issue: state.info.talkIssue), handler)
    case let .addMessage(message):
      self.appendNewMessage(to: &state.sections, newMessage: message)
    case let .setInfo(info):
      state.info = info
    case let .changeBlurHidden(isHidden):
      state.isBlurHidden = isHidden
    case let .showToast(message):
      state.toast = message
    case let .setConnected(isConnected):
      state.isConnected = isConnected
      if isConnected {
        action.onNext(.subscribe)
      }
      
      // history
    case let .insertMessage(messageGroup):
      addHistory(to: &state.sections, items: messageGroup, action: self.action)
      hasTrackedFirstMessageSent = hasTrackedFirstMessageSent || hasOutgoingMessage(in: state.sections)
    case .clearInput:
      state.clearInputTick += 1
    }
    return state
  }
}

private extension ChatRoomReactor {
  func isReportFailureMessage(_ message: String) -> Bool {
    message.contains("실패")
  }

  func trackReportAction(source: String) {
    let participants = currentState.info.participants
    let targetID = currentState.info.title
      .flatMap { title in participants.first(where: { $0.name == title })?.id }
      ?? participants.first?.id

    guard let targetID else { return }
    analytics.track(.profileReported(userID: targetID, source: source))
  }

  func trackChatRoomLoadFailed(source: String, error: Error) {
    analytics.track(
      .chatRoomLoadFailed(
        chatRoomID: id,
        source: source,
        reason: String(describing: type(of: error))
      )
    )
  }

  func shouldTrackFirstMessageSent() -> Bool {
    guard hasTrackedFirstMessageSent == false else { return false }
    guard hasOutgoingMessage(in: currentState.sections) == false else {
      hasTrackedFirstMessageSent = true
      return false
    }
    hasTrackedFirstMessageSent = true
    return true
  }
}

extension ChatViewSectionItem {
  static func create(from type: ChatMessageItem, bubble: BubbleState, actionSubject: ActionSubject<ChatRoomReactor.Action>) -> Self {
    let reactor = BubbleReactor(type, bubble: bubble)
    
    reactor.pulse(\.$showProfile)
      .compactMap { $0 }
      .map(ChatRoomReactor.Action.onProfile)
      .bind(to: actionSubject)
      .disposed(by: reactor.disposeBag)
    
    return ChatViewSectionItem(message: type, reactor: reactor)
  }
}

extension ChatRoomReactor {
  struct CellViewModel {
    var isLinked: Bool
    let message: ChatMessageItem
  }
  
  private func addHistory(to section: inout [ChatViewSection], items: [Date: [ChatMessageItem]], action: ActionSubject<ChatRoomReactor.Action>) {
    
    var calender = Calendar.current
    calender.locale = Locale(identifier: "ko-kr")
    let result = items
      .sorted { $0.key < $1.key }
      .map { date, messagesList in
        var mutable = [(item: ChatMessageItem, state: BubbleState)]()
        for (index, current) in messagesList.enumerated() {
          mutable.append((current, BubbleState.single))
          
          if index > 0 {
            let prev = mutable[index - 1].item
            
            let sameSender = prev.senderType == current.senderType
            let sameTime = calender.isDate(prev.message.dateTime, equalTo: current.message.dateTime, toGranularity: .minute)
            
            let needUpdateBubble = sameSender && sameTime
            
            if needUpdateBubble {
              if mutable[index - 1].state == .tail {
                mutable[index - 1].state = .middle
              } else {
                mutable[index - 1].state = .head
              }
              
              mutable[index].state = .tail
            }
          }
        }
        return (date, mutable.map { (item, state) in
          ChatViewSectionItem.create(from: item, bubble: state, actionSubject: action)
        })
      }
      .map { date, dtos in
        let items = dtos
        return ChatViewSection(date: date, items: items)
      }
    
    section.append(contentsOf: result)
  }
  
  func appendNewMessage(
    to sections: inout [ChatViewSection],
    newMessage: ChatMessageItem
  ) {
    
    // 섹션이 존재하는 경우
    if let lastIndex = sections.lastIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: newMessage.message.dateTime) }) {
      var mutable = sections[lastIndex]
      
      var calender = Calendar.current
      calender.locale = Locale(identifier: "ko-kr")
      
      if let prev = mutable.items.last {
        
        let sameSender = prev.message.senderType == newMessage.senderType
        let sameMinute = calender.isDate(prev.message.message.dateTime, equalTo: newMessage.message.dateTime, toGranularity: .minute)
        
        let needUpdateBubble = sameSender && sameMinute
        if needUpdateBubble {
          guard let lastItemIndex = mutable.items.indices.last else {
            mutable.items.appendItem(ChatViewSectionItem.create(from: newMessage, bubble: .single, actionSubject: self.action))
            sections[lastIndex] = mutable
            return
          }
          if mutable.items[lastItemIndex].reactor.currentState.bubble == .tail {
            mutable.items[lastItemIndex].reactor.action.onNext(.change(.middle))
          } else {
            mutable.items[lastItemIndex].reactor.action.onNext(.change(.head))
          }
          mutable.items.appendItem(ChatViewSectionItem.create(from: newMessage, bubble: .tail, actionSubject: self.action))
        } else {
          mutable.items.appendItem(ChatViewSectionItem.create(from: newMessage, bubble: .single, actionSubject: self.action))
        }
      } else {
        mutable.items.appendItem(ChatViewSectionItem.create(from: newMessage, bubble: .single, actionSubject: self.action))
      }
      
      sections[lastIndex] = mutable
    } else {
      // 새로운 날짜 섹션 생성
      let newSection = ChatViewSection(
        date: newMessage.message.dateTime,
        items: [
          ChatViewSectionItem.create(from: newMessage, bubble: .single, actionSubject: self.action)
        ])
      
      sections.append(newSection)
    }
  }

  private func hasOutgoingMessage(in sections: [ChatViewSection]) -> Bool {
    sections.contains { section in
      section.items.contains { item in
        item.message.senderType == .outgoing
      }
    }
  }
}
