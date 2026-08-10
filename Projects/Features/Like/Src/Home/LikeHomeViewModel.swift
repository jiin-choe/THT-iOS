//
//  LikeViewModel.swift
//  LikeInterface
//
//  Created by Kanghos on 2023/12/07.
//

import Foundation

import Core
import LikeInterface
import Domain

import RxSwift
import RxCocoa

public typealias LikeTopicSection = (key: String, [Like])

public final class LikeHomeViewModel: ViewModelType {
  private let likeUseCase: LikeUseCaseInterface
  @Injected private var analytics: ProductAnalytics

  private var disposeBag: DisposeBag = DisposeBag()

  var onProfile: ((Like, LikeProfileHandler?) -> Void)?
  var onChatRoom: ((String) -> Void)?

  public init(likeUseCase: LikeUseCaseInterface) {
    self.likeUseCase = likeUseCase
    TFLogger.cycle(name: self)
  }

  deinit {
    TFLogger.cycle(name: self)
  }
}

public enum LikeCellButtonAction {
  case reject(Like)
  case chat(Like)
  case profile(Like)
}

public enum LikeListLoadState: Equatable {
  case idle
  case loading
  case loaded
  case error(String)
}

extension LikeHomeViewModel {
  public struct Input {
    let initialTrigger: Driver<Void>
    let refreshTrigger: Driver<Void>
    let retryTrigger: Driver<Void>
    let cellButtonAction: Driver<LikeCellButtonAction>
    let pagingTrigger: Driver<Void>
    let cellUpdateTrigger: Signal<Like>
  }

  public struct Output {
    let likeList: Driver<[LikeTopicSection]>
    let headerLabel: Driver<(String, String)>
    let isBlurHidden: Signal<Bool>
    let toast: Signal<String>
    let loadState: Driver<LikeListLoadState>
    let isRefreshing: Driver<Bool>
    let pendingLikeIndices: Driver<Set<Int>>
  }

  public func transform(input: Input) -> Output {
    let currentCursor = BehaviorRelay<LikeListCursor?>(value: nil)
    let hasNextPage = BehaviorRelay<Bool>(value: true)
    let snapshot = BehaviorRelay<[LikeTopicSection]>(value: [])
    let userAction = PublishSubject<LikeHomeAction>()
    let isBlurHidden = PublishRelay<Bool>()
    let toastTrigger = PublishRelay<String>()
    let loadState = BehaviorRelay<LikeListLoadState>(value: .idle)
    let isRefreshing = BehaviorRelay<Bool>(value: false)
    let pendingLikeIndices = BehaviorRelay<Set<Int>>(value: [])
    let changeItem = PublishSubject<Like>()
    let pageSize = 30
    var isListRequestInFlight = false

    func finishPending(_ like: Like) {
      var pending = pendingLikeIndices.value
      pending.remove(like.likeIdx)
      pendingLikeIndices.accept(pending)
    }

    func beginPending(_ like: Like) -> Bool {
      var pending = pendingLikeIndices.value
      guard pending.isEmpty else { return false }
      pending.insert(like.likeIdx)
      pendingLikeIndices.accept(pending)
      return true
    }

    func removeFromSnapshot(_ like: Like) {
      let updated = snapshot.value.compactMap { section -> LikeTopicSection? in
        let items = section.1.filter { $0.likeIdx != like.likeIdx }
        return items.isEmpty ? nil : (section.key, items)
      }
      snapshot.accept(updated)
      loadState.accept(.loaded)
    }

    func loadFirstPage(isUserRefresh: Bool) {
      guard isListRequestInFlight == false else {
        if isUserRefresh { isRefreshing.accept(false) }
        return
      }

      isListRequestInFlight = true
      if isUserRefresh {
        isRefreshing.accept(true)
      } else if snapshot.value.isEmpty {
        loadState.accept(.loading)
      }

      likeUseCase.fetchList(
        size: pageSize,
        lastTopicIndex: nil,
        lastLikeIndex: nil
      )
      .observe(on: MainScheduler.instance)
      .subscribe { [weak self] info in
        isListRequestInFlight = false
        isRefreshing.accept(false)
        let topics = LikeHelper.preprocess(info.likeList)
        snapshot.accept(topics)
        currentCursor.accept(info.nextCursor)
        hasNextPage.accept(info.nextCursor != nil && info.likeList.isEmpty == false)
        loadState.accept(.loaded)
        self?.trackIncomingLikeListLoaded(topics)
      } onFailure: { _ in
        isListRequestInFlight = false
        isRefreshing.accept(false)
        let message = "좋아요 목록을 불러오지 못했어요."
        if snapshot.value.isEmpty {
          loadState.accept(.error(message))
        } else {
          toastTrigger.accept("새로고침하지 못했어요. 기존 목록을 유지합니다.")
        }
      }
      .disposed(by: disposeBag)
    }

    input.initialTrigger
      .drive(onNext: { loadFirstPage(isUserRefresh: false) })
      .disposed(by: disposeBag)

    input.refreshTrigger
      .drive(onNext: { loadFirstPage(isUserRefresh: true) })
      .disposed(by: disposeBag)

    input.retryTrigger
      .drive(onNext: { loadFirstPage(isUserRefresh: false) })
      .disposed(by: disposeBag)

    input.pagingTrigger
      .drive(onNext: { [weak self] in
        guard
          let self,
          isListRequestInFlight == false,
          hasNextPage.value,
          let cursor = currentCursor.value
        else { return }

        isListRequestInFlight = true
        self.likeUseCase.fetchList(
          size: pageSize,
          lastTopicIndex: cursor.fallingTopicIndex,
          lastLikeIndex: cursor.likeIndex
        )
        .observe(on: MainScheduler.instance)
        .subscribe { [weak self] info in
          isListRequestInFlight = false
          let previousCount = snapshot.value.reduce(0) { $0 + $1.1.count }
          let topics = LikeHelper.preprocess(initial: snapshot.value, info.likeList)
          let nextCount = topics.reduce(0) { $0 + $1.1.count }
          let nextCursor = info.nextCursor
          let madeProgress = nextCount > previousCount && nextCursor != cursor
          snapshot.accept(topics)
          currentCursor.accept(nextCursor)
          hasNextPage.accept(nextCursor != nil && madeProgress)
          self?.trackIncomingLikeListLoaded(topics)
        } onFailure: { _ in
          isListRequestInFlight = false
          toastTrigger.accept("더 불러오지 못했어요. 아래로 내려 다시 시도해주세요.")
        }
        .disposed(by: self.disposeBag)
      })
      .disposed(by: disposeBag)

    input.cellUpdateTrigger
      .emit(to: changeItem)
      .disposed(by: disposeBag)

    input.cellButtonAction
      .map {
        switch $0 {
        case let .chat(like):
          return LikeHomeAction.chat(like)
        case let .profile(like):
          return LikeHomeAction.profile(like)
        case let .reject(like):
          return LikeHomeAction.remove(like)
        }
      }
      .drive(userAction)
      .disposed(by: disposeBag)

    userAction.asDriverOnErrorJustEmpty()
      .drive(with: self, onNext: { owner, action in
        switch action {
        case let .profile(like):
          isBlurHidden.accept(false)
          owner.onProfile?(like) { profileAction in
            isBlurHidden.accept(true)
            switch profileAction {
            case .cancel: break
            case let .chat(like):
              userAction.onNext(.chat(like))
            case let .remove(like):
              userAction.onNext(.remove(like))
            case let .toast(message):
              userAction.onNext(.toast(message))
            }
          }
        case let .chat(like):
          guard beginPending(like) else { return }
          owner.likeUseCase.like(id: like.userUUID, topicID: "\(like.dailyFallingIdx)")
            .observe(on: MainScheduler.instance)
            .subscribe { [weak owner] matching in
              guard
                matching.isMatching,
                let chatRoomIndex = matching.chatRoomIdx,
                chatRoomIndex > 0
              else {
                finishPending(like)
                toastTrigger.accept("매칭 정보를 확인하지 못했어요. 목록을 유지합니다.")
                return
              }
              removeFromSnapshot(like)
              finishPending(like)
              owner?.analytics.track(
                .incomingLikeAccepted(
                  userID: like.userUUID,
                  topicID: String(like.dailyFallingIdx),
                  source: "like_tab"
                )
              )
              owner?.onChatRoom?(String(chatRoomIndex))
            } onFailure: { _ in
              finishPending(like)
              toastTrigger.accept("좋아요를 수락하지 못했어요. 목록을 유지합니다.")
            }
            .disposed(by: owner.disposeBag)
        case let .remove(like):
          guard beginPending(like) else { return }
          owner.likeUseCase.reject(index: like.likeIdx)
            .observe(on: MainScheduler.instance)
            .subscribe { [weak owner] in
              removeFromSnapshot(like)
              finishPending(like)
              owner?.analytics.track(
                .incomingLikeRejected(
                  userID: like.userUUID,
                  topicID: String(like.dailyFallingIdx),
                  source: "like_tab"
                )
              )
            } onFailure: { _ in
              finishPending(like)
              toastTrigger.accept("관심 없음을 저장하지 못했어요. 목록을 유지합니다.")
            }
            .disposed(by: owner.disposeBag)
        case let .toast(message):
          toastTrigger.accept(message)
        }
      })
      .disposed(by: disposeBag)

    changeItem.map(\.likeIdx)
      .bind(with: self) { owner, id in
        owner.likeUseCase.save(id: id)
      }
      .disposed(by: disposeBag)

    let headerLabel = snapshot
      .asDriver()
      .map { list in
        let total = list.reduce(0) { $0 + $1.1.count }
        return ("\(total)명", "무디 \(total)명이 대화를 기다려요")
      }

    return Output(
      likeList: snapshot.asDriver(),
      headerLabel: headerLabel,
      isBlurHidden: isBlurHidden.asSignal(),
      toast: toastTrigger.asSignal(),
      loadState: loadState.asDriver(),
      isRefreshing: isRefreshing.asDriver(),
      pendingLikeIndices: pendingLikeIndices.asDriver()
    )
  }
}

private extension LikeHomeViewModel {
  func trackIncomingLikeListLoaded(_ topics: [LikeTopicSection]) {
    let total = topics.reduce(0) { $0 + $1.1.count }
    analytics.track(.incomingLikeListLoaded(totalCount: total, isEmpty: total == 0))

    guard total > 0 else { return }
    analytics.track(.monetizationSurfaceViewed(MonetizationCatalog.seeIncomingLikes))
  }
}

public enum LikeHomeAction {
  case toast(String)
  case remove(Like)
  case chat(Like)
  case profile(Like)
}

public enum LikeProfileAction {
  case toast(String)
  case remove(Like)
  case chat(Like)
  case cancel
}
