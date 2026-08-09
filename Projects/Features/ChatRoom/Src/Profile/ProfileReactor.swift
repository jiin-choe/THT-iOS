//
//  ProfileReactor.swift
//  ChatRoom
//
//  Created by Kanghos on 1/28/25.
//

import Foundation
import ReactorKit
import Core
import DSKit
import Domain
import ChatRoomInterface

public final class ProfileReactor: Reactor, ProfileOutput {

  // MARK: FlowOutput
  public var onDismiss: ((Bool) -> Void)?
  public var onReport: ((((Domain.UserReportAction) -> Void)?) -> Void)?
  public var handler: ProfileOutputHandler?

  // MARK: Properties
  private let userUseCase: UserDomainUseCaseInterface
  private let analytics: ProductAnalytics
  private let item: ProfileItem
  private var isReportInFlight = false


  // MARK: Reactor
  public var initialState: State = State()

  public enum Action {
    case viewDidLoad
    case closeTap
    case reportTap
    case reportUser(UserReportAction)
  }

  public enum Mutation {
    case setTopic(TopicViewModel)
    case setUser(User)
    case isBlurHidden(Bool)
    case dismiss(Bool)
    case showReportAlert
    case showToast(String)
  }

  public struct State {
    var section = [ProfileDetailSection]()
    var isBlurHidden: Bool = true
    var topic: TopicViewModel? = nil
    @Pulse var toast: String?
  }

  public init(item: ProfileItem, userUseCase: UserDomainUseCaseInterface, analytics: ProductAnalytics) {
    self.userUseCase = userUseCase
    self.analytics = analytics
    self.item = item
  }

  deinit {
    TFLogger.cycle(name: self)
  }

  public func mutate(action: Action) -> Observable<Mutation> {
    switch action {
    case .viewDidLoad:
      return .concat([
        .just(.setTopic(TopicViewModel(topic: item.topic, issue: item.issue))),
        self.userUseCase.user(self.item.id)
        .asObservable()
        .map(Mutation.setUser)])
    case .closeTap:
      self.handler?(.cancel)
      return .from(
        [.dismiss(false),]
      )
    case .reportTap:
      return .concat([
        .just(.isBlurHidden(false)),
        .just(.showReportAlert)
      ])
    case let .reportUser(select):
      guard !isReportInFlight else {
        return .from([
          .isBlurHidden(true),
          .showToast("이미 처리 중이에요. 잠시만 기다려주세요.")
        ])
      }
      switch select {
      case .block:
        isReportInFlight = true
        return self.userUseCase.userReport(.block(self.item.id))
          .asObservable()
          .flatMap { [weak self] message -> Observable<Mutation> in
            guard let self else { return .empty() }
            guard !self.isReportFailureMessage(message) else {
              return .from([
                .isBlurHidden(true),
                .showToast(message)
              ])
            }
            self.analytics.track(.profileReported(userID: self.item.id, source: "chat_room_profile_block"))
            self.handler?(.toast(message))
            return .concat([
              .just(.isBlurHidden(true)),
              .just(.dismiss(true))
            ])
          }
          .catch { _ in
            .from([
              .isBlurHidden(true),
              .showToast("신고/차단 처리에 실패했어요. 잠시 후 다시 시도해주세요.")
            ])
          }
          .do(onDispose: { [weak self] in
            self?.isReportInFlight = false
          })
      case let .report(reason):
        isReportInFlight = true
        return self.userUseCase.userReport(.report(self.item.id, reason))
          .asObservable()
          .flatMap { [weak self] message -> Observable<Mutation> in
            guard let self else { return .empty() }
            guard !self.isReportFailureMessage(message) else {
              return .from([
                .isBlurHidden(true),
                .showToast(message)
              ])
            }
            self.analytics.track(.profileReported(userID: self.item.id, source: "chat_room_profile_report"))
            self.handler?(.toast(message))
            return .concat([
              .just(.isBlurHidden(true)),
              .just(.dismiss(true))
            ])
          }
          .catch { _ in
            .from([
              .isBlurHidden(true),
              .showToast("신고/차단 처리에 실패했어요. 잠시 후 다시 시도해주세요.")
            ])
          }
          .do(onDispose: { [weak self] in
            self?.isReportInFlight = false
          })
      case .cancel: return .just(.isBlurHidden(true))
      }
    }
  }

  public func reduce(state: State, mutation: Mutation) -> State {
    var state = state
    switch mutation {
    case let .setTopic(topicViewModel):
      state.topic = topicViewModel
    case .setUser(let user):
      state.section = user.toProfileSection()
    case .isBlurHidden(let isHidden):
      state.isBlurHidden = isHidden
    case let .dismiss(needTransition):
      onDismiss?(needTransition)
    case .showReportAlert:
      onReport? { [weak self] select in
        self?.action.onNext(.reportUser(select))
      }
    case let .showToast(message):
      state.toast = message
    }
    return state
  }

  private func isReportFailureMessage(_ message: String) -> Bool {
    message.contains("실패")
  }
}
