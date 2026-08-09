//
//  FallingViewModel.swift
//  FallingInterface
//
//  Created by SeungMin on 1/11/24.
//

import Foundation

import Core
import FallingInterface
import Domain
import ReactorKit
import Networks

final class FallingViewModel: Reactor {
  
  // MARK: Coordinator
  var onReport: ((UserReportHandler?) -> Void)?
  var onMatch: ((String, String, String) -> Void)?
  var onTopicBottomSheet: ((Date) -> Void)?
  var onExtraBatchPaywall: ((
    PurchaseProduct,
    @escaping () -> Void,
    @escaping () -> Void,
    @escaping () -> Void
  ) -> Void)?
  
  // MARK: UseCase
  private let topicUseCase: TopicUseCaseInterface
  private let fallingUseCase: FallingUseCaseInterface
  private let userDomainUseCase: UserDomainUseCaseInterface
  private let likeUseCase: LikeUseCaseInterface
  @Injected private var analytics: ProductAnalytics
  @Injected private var purchaseService: PurchaseService
  @Injected private var entitlementService: EntitlementService
  
  // MARK: Properties
  let timer = TFTimer(duration: 15.0)
  private let cancelFetchUserSubject = PublishSubject<Void>()
  private var isExtraBatchActionInFlight = false
  
  let initialState = State()
  
  init(
    topicUseCase: TopicUseCaseInterface,
    fallingUseCase: FallingUseCaseInterface,
    userDomainUseCase: UserDomainUseCaseInterface,
    likeUseCase: LikeUseCaseInterface
  ) {
    self.topicUseCase = topicUseCase
    self.fallingUseCase = fallingUseCase
    self.userDomainUseCase = userDomainUseCase
    self.likeUseCase = likeUseCase
  }
  
  func mutate(action: Action) -> Observable<Mutation> {
    switch action {
    case .viewDidLoad:
      analytics.track(.fallingSessionStarted())
      self.action.onNext(.prepareMonetizationOffers)
      return self.topicUseCase.getCheckIsChooseDailyTopic()
        .asObservable()
        .do(onNext: { isChoose in
          isChoose ? self.action.onNext(.fetchUserFirst(.allMet))
          : self.action.onNext(.fetchDailyTopics)
        })
        .flatMap({ _ in return Observable<Mutation>.empty() })
        .catch { _ in
          .from([
            .setLoading(false),
            .setRetryAction(.initial),
            .replaceSnapshot([.notice(.networkRetry, UUID())]),
            .toast("지금 폴링 정보를 불러오지 못했어요.")
          ])
        }

    case .prepareMonetizationOffers:
      return Observable<Mutation>.create { [weak self] observer in
        let task = Task {
          guard let self = self else {
            observer.onCompleted()
            return
          }
          let offer = MonetizationCatalog.extraDailyBatch
          self.analytics.track(.productLoadStarted(offer))
          self.trackPurchaseServiceConfigurationIfNeeded(for: offer)
          let products = await self.purchaseService.loadProducts(
            for: [offer]
          )
          self.analytics.track(.productLoadCompleted(offer, productCount: products.count))
          guard let product = products.first else {
            self.analytics.track(.productLoadFailed(offer, reason: "empty_product_list"))
            observer.onNext(.setExtraBatchProduct(nil))
            observer.onCompleted()
            return
          }
          observer.onNext(.setExtraBatchProduct(product))
          observer.onCompleted()
        }
        return Disposables.create {
          task.cancel()
        }
      }
      
    case .viewWillDisappear: return .from([.stopTimer, .showPause])
      
    case .navigationLeftBarButtonItemTap:
      guard let topicExpirationUnixTime = currentState.topicExpirationUnixTime else { return Observable<Mutation>.empty() }
      return .just(.toTopicBottomSheet(topicExpirationUnixTime))
      
    case .fetchDailyTopics:
      return self.topicUseCase.getDailyKeyword()
        .asObservable()
        .flatMap { topicDailyKeyword -> Observable<Mutation> in
          return .from([
            .setRetryAction(nil),
            .setTopicExpirationUnixTime(topicDailyKeyword.expirationUnixTime),
            .replaceSnapshot([FallingDataModel.dailyKeyword(topicDailyKeyword)])
          ])
        }
        .catch { _ in
          .from([
            .setLoading(false),
            .setRetryAction(.dailyTopics),
            .replaceSnapshot([.notice(.networkRetry, UUID())]),
            .toast("오늘의 주제를 불러오지 못했어요.")
          ])
        }
      
    case .tapTopicStart(let topicKeyword):
      analytics.track(.topicSelected(topicID: String(topicKeyword.index)))
      return self.topicUseCase.postChoiceTopic(String(topicKeyword.index))
        .asCompletable()
        .andThen(.just(.setHasChosenDailyTopic(true)))
        .do(onNext: { [weak self] _ in
          guard let self = self else { return }
          self.action.onNext(.fetchUserFirst(.selectedFirst))
        })
        .catch { _ in
          .from([
            .setRetryAction(.dailyTopics),
            .replaceSnapshot([.notice(.networkRetry, UUID())]),
            .toast("주제를 선택하지 못했어요. 다시 시도해 주세요.")
          ])
        }
      
    case .fetchUserFirst(let action):
      let currentDailyIndex = currentState.dailyUserCursorIndex
      
      return .concat(
        .just(.setLoading(true)),
        self.fallingUseCase.user(
          alreadySeenUserUUIDList: [],
          userDailyFallingCourserIdx: currentDailyIndex,
          size: 10)
        .asObservable()
        .take(until: cancelFetchUserSubject)
        .flatMap({ [weak self] page -> Observable<Mutation> in
          guard let self = self else { return .empty() }
          
          if page.cards.isEmpty {
            return .from([
              .setRetryAction(nil),
              .setTopicExpirationUnixTime(page.topicExpirationUnixTime),
              .setCurrentAction(action),
              .setLoading(false),
              .trackExtraBatchSurfaceViewed,
              .addTopicOrNotice(.notice(action, UUID())),
              action == .selectedFirst ? .incrementIndex : .empty,
              .toast(
                "기다리는 무디가 아직 들어오고 있어요.\n조금 더 기다려볼까요?")])
          }
          return .from([
            .setRetryAction(nil),
            .setTopicExpirationUnixTime(page.topicExpirationUnixTime),
            .setCurrentAction(action),
            .setDailyUserCursorIndex(page),
            .setRecentUserInfo(page),
            .setLoading(false),
            action != .selectedFirst ? .addTopicOrNotice(.dummyUser(self.currentState.dummyUserImage, UUID())) : .empty,
            .applySnapshot,
            action == .selectedFirst ? .incrementIndex : .empty
          ].compactMap({ $0 }))
        })
      )
      .catch { _ in
        .from([
          .setLoading(false),
          .setRetryAction(.firstUsers(action)),
          .replaceSnapshot([.notice(.networkRetry, UUID())]),
          .toast("무디를 불러오지 못했어요.")
        ])
      }
      
    case .fetchNextUsers:
      let action = currentState.currentAction
      let currentDailyIndex = currentState.dailyUserCursorIndex
      
      return .concat(
        self.fallingUseCase.user(
          alreadySeenUserUUIDList: [],
          userDailyFallingCourserIdx: currentDailyIndex,
          size: 10)
        .asObservable()
        .take(until: cancelFetchUserSubject)
        .flatMap({ [weak self] page -> Observable<Mutation> in
          guard let self = self else { return .empty() }
          if page.cards.isEmpty {
            self.trackExtraBatchSurfaceViewedIfNeeded(for: action)
            return self.currentState.retryAction == .nextUsers
            ? .just(.replaceSnapshot([.notice(.networkRetry, UUID())]))
            : .just(.addTopicOrNotice(.notice(action, UUID())))
          }
          if self.currentState.retryAction == .nextUsers {
            return .from([
              .setRetryAction(nil),
              .setDailyUserCursorIndex(page),
              .setRecentUserInfo(page),
              .replaceSnapshot(page.cards)
            ])
          }
          return .from([
            .setRetryAction(nil),
            .setDailyUserCursorIndex(page),
            .setRecentUserInfo(page),
            .applySnapshot
          ])})
      )
      .catch { _ in
        .from([
          .setRetryAction(.nextUsers),
          .replaceSnapshot([.notice(.networkRetry, UUID())]),
          .toast("다음 무디를 불러오지 못했어요.")
        ])
      }
      
    case .selectedFirstTap:
      return prepareExtraBatchOfferFlow(for: .selectedFirst)

    case .allMetTap:
      return prepareExtraBatchOfferFlow(for: .allMet)

    case .confirmExtraBatchOffer(let action):
      guard !isExtraBatchActionInFlight else {
        return .just(.toast("이미 처리 중이에요. 잠시만 기다려주세요."))
      }
      isExtraBatchActionInFlight = true
      let request = makeExtraBatchConsumptionRequest()
      return .concat(
        .just(.setExtraBatchConsumptionRequest(request)),
        consumeExtraBatchEntitlement(request),
        fetchExtraBatchUsers(for: action, consumptionRequest: request)
      )
      .do(onDispose: { [weak self] in
        self?.isExtraBatchActionInFlight = false
      })

    case .extraBatchPurchaseTap:
      guard !isExtraBatchActionInFlight else {
        return .just(.toast("이미 처리 중이에요. 잠시만 기다려주세요."))
      }
      isExtraBatchActionInFlight = true
      return handleExtraBatchPurchaseReadiness()
        .do(onDispose: { [weak self] in
          self?.isExtraBatchActionInFlight = false
        })

    case .extraBatchRestoreTap:
      guard !isExtraBatchActionInFlight else {
        return .just(.toast("이미 처리 중이에요. 잠시만 기다려주세요."))
      }
      isExtraBatchActionInFlight = true
      return Observable<Mutation>.create { [weak self] observer in
        let task = Task {
          guard let self = self else {
            observer.onCompleted()
            return
          }

          do {
            let restored = try await self.purchaseService.restorePurchases()
            let message = restored.isEmpty
              ? "복원할 구매 내역이 아직 없어요."
              : "구매 내역을 복원했어요."
            observer.onNext(.toast(message))
          } catch {
            observer.onNext(.toast("구매 복원을 완료하지 못했어요. 잠시 후 다시 시도해 주세요."))
          }
          observer.onCompleted()
        }
        return Disposables.create {
          task.cancel()
        }
      }
      .do(onDispose: { [weak self] in
        self?.isExtraBatchActionInFlight = false
      })
      
    case .findTap, .dummyUserStartTap, .matchCloseButtonTap: return .just(.incrementIndex)

    case .retryTap:
      guard let retryAction = currentState.retryAction else { return .empty() }
      switch retryAction {
      case .initial:
        self.action.onNext(.viewDidLoad)
      case .dailyTopics:
        self.action.onNext(.fetchDailyTopics)
      case .firstUsers(let action):
        self.action.onNext(.fetchUserFirst(action))
      case .nextUsers:
        self.action.onNext(.fetchNextUsers)
      }
      return .empty()
      
    case let .likeTap(user):
      analytics.track(.profileLiked(userID: user.userUUID, topicID: String(currentState.topicIndex)))
      return self.likeUseCase.like(
        id: user.userUUID,
        topicID: String(currentState.topicIndex)
      )
      .asObservable()
      .flatMap { [weak self] match -> Observable<Mutation> in
        guard let self = self else { return .just(.empty) }
        guard
          match.isMatching,
          let chatRoomIdx = match.chatRoomIdx,
          let userName = self.currentState.user?.username else {
          return .just(.incrementIndex)
        }
        return .just(.toMatch(user.userProfilePhotos.first?.url ?? "", userName, String(chatRoomIdx)))
      }
      .catch { _ in .just(Mutation.toast("좋아요를 보내지 못했어요. 잠시 후 다시 시도해주세요.")) }
      
    case let .rejectTap(user):
      analytics.track(.profileRejected(userID: user.userUUID, topicID: String(currentState.topicIndex)))
      return self.likeUseCase.dontLike(
        id: user.userUUID,
        topicIndex: String(currentState.topicIndex)
      )
      .asObservable()
      .map { Mutation.incrementIndex }
      .catch { _ in .just(.toast("패스 처리를 완료하지 못했어요. 잠시 후 다시 시도해주세요.")) }
      
    case let .reportTap(user):
      analytics.track(.profileReported(userID: user.userUUID, source: "falling"))
      return .from([.selectAlert, .stopTimer])
      
    case .pauseTap(let isPause):
      trackTimerControl(isPause: isPause)
      return isPause ? .just(.stopTimer) : .just(.startTimer)
      
    case let .deleteAnimationComplete(user):
      return .from([.incrementIndex, .removeSnapshot(by: user)])
      
    case let .userReportAlert(select, user):
      switch select {
      case .block:
        return self.userDomainUseCase.userReport(.block(user.userUUID))
          .asObservable()
          .flatMap { [weak self] message -> Observable<Mutation> in
            guard let self else { return .empty() }
            guard !self.isReportFailureMessage(message) else {
              return .from([
                .toast(message),
                .hidePause,
                .startTimer
              ])
            }
            return .from([
              .showDeleteAnimation(user),
              .toast(message),
              .hidePause,
              .setHideUserInfo(true),
              .restartTimer
            ])
          }
        
      case let .report(reason):
        return self.userDomainUseCase.userReport(.report(user.userUUID, reason))
          .asObservable()
          .flatMap { [weak self] message -> Observable<Mutation> in
            guard let self else { return .empty() }
            guard !self.isReportFailureMessage(message) else {
              return .from([
                .toast(message),
                .hidePause,
                .startTimer
              ])
            }
            return .from([
              .showDeleteAnimation(user),
              .toast(message),
              .hidePause,
              .setHideUserInfo(true),
              .restartTimer
            ])
          }
        
      case .cancel:
        return .concat(
          .just(.hidePause),
          .just(.startTimer)
        )
      }
      
    case .loadingCloseButtonTap:
      cancelFetchUserSubject.onNext(())
      return .empty()
    }
  }
  
  func reduce(state: State, mutation: Mutation) -> State {
    var newState = state
    switch mutation {
    case .applySnapshot:
      guard let cards = newState.userInfo?.cards else { return newState }
      newState.snapshot.append(contentsOf: cards)
      return newState
      
    case .addTopicOrNotice(let data):
      newState.snapshot.append(data)
      return newState

    case .replaceSnapshot(let data):
      newState.index = 0
      newState.snapshot = data
      newState.scrollAction = newState.indexPath
      return newState
      
    case .setHasChosenDailyTopic(let flag):
      UserDefaultRepository.shared.save(flag, key: .hasChosenDailyTopic)
      return newState
      
    case .setTopicExpirationUnixTime(let date):
      newState.topicExpirationUnixTime = date
      return newState

    case .setRetryAction(let action):
      newState.retryAction = action
      return newState
      
    case .setCurrentAction(let action):
      newState.currentAction = action
      return newState
      
    case .setDailyUserCursorIndex(let userInfo):
      guard let index = userInfo.userInfos.last?.userDailyFallingCourserIdx else { return newState }
      newState.dailyUserCursorIndex = index
      return newState
      
    case .setRecentUserInfo(let userInfo):
      newState.userInfo = userInfo
      return newState
      
    case .incrementIndex:
      let nextIndex = newState.index + 1
      guard let _ = newState.snapshot[safe: nextIndex] else {
        timer.pause()
        return newState
      }
      newState.index = nextIndex
      newState.scrollAction = newState.indexPath
      timer.reset()
      timer.start()
      trackVisibleProfile(in: newState)
      
      if newState.user != nil,
         newState.user == newState.userInfo?.userInfos.last,
         newState.userInfo?.isLast ?? false {
        newState.snapshot.append(FallingDataModel.notice(newState.currentAction, UUID()))
        trackExtraBatchSurfaceViewedIfNeeded(for: newState.currentAction)
      }
      
      return newState
      
    case let .removeSnapshot(user):
      let subtractIndex = newState.snapshot.filter { $0.user == user }.count
      newState.snapshot.removeAll { $0.user == user }
      
      let newIndex = newState.index - subtractIndex
      guard newIndex >= 0 else { return newState }
      newState.index = newIndex
      newState.scrollAction = newState.indexPath
      return newState
      
    case .selectAlert:
      self.onReport? { [weak self] select in
        guard let user = newState.user else { return }
        self?.action.onNext(.userReportAlert(select, user))
      }
      return newState
      
    case let .toMatch(url, nickname, index):
      analytics.track(.matchCreated(chatRoomID: index, source: "falling"))
      self.onMatch?(url, nickname, index)
      return newState
      
    case .toTopicBottomSheet(let topicExpirationUnixTime):
      self.onTopicBottomSheet?(topicExpirationUnixTime)
      return newState
      
    case let .toast(message):
      newState.toast = message
      return newState
      
    case let .showDeleteAnimation(user):
      newState.deleteAnimationUser = user
      return newState
      
    case .stopTimer:
      self.timer.pause()
      return newState
      
    case .startTimer:
      self.timer.start()
      return newState
      
    case .restartTimer:
      self.timer.reset()
      self.timer.start()
      return newState
      
    case .setTimeState(let timeState):
      newState.timeState = timeState
      return newState
      
    case .setLoading(let isLoading):
      newState.isLoading = isLoading
      return newState
      
    case .hidePause:
      newState.shouldShowPause = false
      return newState
      
    case .showPause:
      newState.shouldShowPause = true
      return newState
      
    case let .setHideUserInfo(show):
      newState.hideUserInfo = show
      return newState
      
    case .trackExtraBatchSurfaceViewed:
      trackExtraBatchSurfaceViewedIfNeeded(for: newState.currentAction)
      return newState

    case .setExtraBatchProduct(let product):
      newState.extraBatchProduct = product
      return newState

    case .setExtraBatchConsumptionRequest(let request):
      newState.extraBatchConsumptionRequest = request
      return newState

    case let .presentExtraBatchPaywall(product, action):
      analytics.track(.paywallViewed(MonetizationCatalog.extraDailyBatch))
      self.onExtraBatchPaywall?(
        product,
        { [weak self] in self?.action.onNext(.extraBatchPurchaseTap) },
        { [weak self] in self?.action.onNext(.extraBatchRestoreTap) },
        { [weak self] in self?.action.onNext(.confirmExtraBatchOffer(action)) }
      )
      return newState

    case .empty:
      return newState
    }
  }
  
  func transform(mutation: Observable<Mutation>) -> Observable<Mutation> {
    Observable.merge(
      mutation,
      timer.timeOut
        .map { _ in
          Mutation.incrementIndex },
      timer.seconds
        .map { Mutation.setTimeState(TimeState(rawValue: $0)) }
    )
  }
}

private extension FallingViewModel {
  func isReportFailureMessage(_ message: String) -> Bool {
    message.contains("실패")
  }

  func trackExtraBatchSurfaceViewedIfNeeded(for action: NoticeViewCell.Action) {
    guard action.isExtraBatchCandidate else { return }
    analytics.track(
      .monetizationSurfaceViewed(MonetizationCatalog.extraDailyBatch)
    )
  }

  func trackExtraBatchSurfaceTapped() {
    analytics.track(
      .monetizationSurfaceTapped(MonetizationCatalog.extraDailyBatch)
    )
  }

  func prepareExtraBatchOfferFlow(for action: NoticeViewCell.Action) -> Observable<Mutation> {
    trackExtraBatchSurfaceTapped()

    guard let product = currentState.extraBatchProduct else {
      let request = makeExtraBatchConsumptionRequest()
      return .concat(
        .just(.setExtraBatchConsumptionRequest(request)),
        consumeExtraBatchEntitlement(request),
        fetchExtraBatchUsers(for: action, consumptionRequest: request)
      )
    }

    return .just(.presentExtraBatchPaywall(product, action))
  }

  func handleExtraBatchPurchaseReadiness() -> Observable<Mutation> {
    let offer = MonetizationCatalog.extraDailyBatch

    return Observable<Mutation>.create { [weak self] observer in
      let task = Task {
        guard let self else {
          observer.onCompleted()
          return
        }

        let availability = await self.purchaseService.purchaseAvailability(for: offer)

        if let reason = availability.failureReason {
          self.analytics.track(.purchaseStarted(offer))
          self.analytics.track(.purchaseFailed(offer, reason: reason))
          observer.onNext(.toast("결제 기능은 아직 준비 중이에요. 지금은 무료로 계속 확인할 수 있어요."))
          observer.onCompleted()
          return
        }

        do {
          let result = try await self.purchaseService.purchase(offer)
          switch result {
          case .completed:
            observer.onNext(.toast("구매가 완료됐어요."))
          case .pending:
            observer.onNext(.toast("구매 확인이 진행 중이에요. 잠시 후 다시 확인해주세요."))
          case .cancelled:
            self.analytics.track(.purchaseFailed(offer, reason: "user_cancelled"))
            observer.onNext(.toast("구매가 취소됐어요."))
          }
        } catch {
          self.analytics.track(.purchaseFailed(offer, reason: self.purchaseFailureReason(error)))
          observer.onNext(.toast("결제 기능은 아직 준비 중이에요. 지금은 무료로 계속 확인할 수 있어요."))
        }
        observer.onCompleted()
      }

      return Disposables.create {
        task.cancel()
      }
    }
  }

  func fetchExtraBatchUsers(
    for action: NoticeViewCell.Action,
    consumptionRequest: EntitlementConsumptionRequest
  ) -> Observable<Mutation> {
    let currentDailyIndex = currentState.dailyUserCursorIndex

    return .concat(
      .just(.setLoading(true)),
      self.fallingUseCase.user(
        alreadySeenUserUUIDList: [],
        userDailyFallingCourserIdx: currentDailyIndex,
        size: 10)
      .asObservable()
      .take(until: cancelFetchUserSubject)
      .flatMap({ page -> Observable<Mutation> in
        if page.cards.count < 10 {
          return .from([
            .setLoading(false),
            .trackExtraBatchSurfaceViewed,
            .toast(
              "기다리는 무디가 아직 들어오고 있어요.\n조금 더 기다려볼까요?")])
        }
        return .from([
          .setRetryAction(nil),
          .setDailyUserCursorIndex(page),
          .setRecentUserInfo(page),
          .setLoading(false),
          .addTopicOrNotice(.notice(.find, UUID())),
          .applySnapshot,
          .incrementIndex
        ])}))
    .catch { _ in
      .from([
        .setLoading(false),
        .setRetryAction(.firstUsers(action)),
        .replaceSnapshot([.notice(.networkRetry, UUID())]),
        .toast("무디를 불러오지 못했어요.")
      ])
    }
  }

  func consumeExtraBatchEntitlement(_ request: EntitlementConsumptionRequest) -> Observable<Mutation> {
    logPreparedExtraBatchConsumption(request)

    return Observable<Mutation>.create { [weak self] observer in
      let task = Task {
        guard let self else {
          observer.onCompleted()
          return
        }

        do {
          let result = try await self.entitlementService.consume(request)
          self.analytics.track(.entitlementConsumeSucceeded(result))
          TFLogger.dataLogger.info(
            "[Monetization] consumed entitlement key=\(request.entitlementKey.rawValue) product_id=\(request.productID) remaining_count=\(result.remainingCount) duplicate=\(result.isDuplicateRequest)"
          )
        } catch {
          self.analytics.track(
            .entitlementConsumeFailed(
              request,
              reason: self.entitlementFailureReason(error)
            )
          )
          TFLogger.dataLogger.info(
            "[Monetization] entitlement consume skipped key=\(request.entitlementKey.rawValue) product_id=\(request.productID) reason=\(self.entitlementFailureReason(error))"
          )
        }

        observer.onCompleted()
      }

      return Disposables.create {
        task.cancel()
      }
    }
  }

  func entitlementFailureReason(_ error: Error) -> String {
    if let error = error as? EntitlementServiceError {
      switch error {
      case .unknownEntitlement:
        return "unknown_entitlement"
      case .inactiveEntitlement:
        return "inactive_entitlement"
      case .consumptionFailed(let reason):
        return reason
      }
    }

    return "unknown"
  }

  func purchaseFailureReason(_ error: Error) -> String {
    if let error = error as? PurchaseServiceError {
      switch error {
      case .productUnavailable:
        return "product_unavailable"
      case .purchaseUnavailable:
        return "purchase_unavailable"
      case .restoreUnavailable:
        return "restore_unavailable"
      case .verificationFailed:
        return "verification_failed"
      }
    }

    return "unknown"
  }

  func trackPurchaseServiceConfigurationIfNeeded(for offer: MonetizationOffer) {
    let configuration = purchaseService.configuration
    guard configuration.isLaunchSafePreview == false else { return }

    analytics.track(
      .productLoadFailed(
        offer,
        reason: purchaseServiceConfigurationReason(configuration)
      )
    )
    TFLogger.dataLogger.info(
      "[Monetization] purchase service configuration mode=\(configuration.mode) purchase_completion=\(configuration.isPurchaseCompletionEnabled) restore=\(configuration.isRestoreEnabled) seeded_entitlements=\(configuration.hasSeededEntitlements)"
    )
  }

  func purchaseServiceConfigurationReason(_ configuration: PurchaseServiceConfiguration) -> String {
    if configuration.isPurchaseCompletionEnabled {
      return "preview_purchase_completion_enabled"
    }
    if configuration.isRestoreEnabled {
      return "preview_restore_enabled"
    }
    if configuration.hasSeededEntitlements {
      return "preview_seeded_entitlements"
    }
    return "purchase_service_\(configuration.mode)_not_launch_safe"
  }

  func makeExtraBatchConsumptionRequest() -> EntitlementConsumptionRequest {
    MonetizationCatalog.extraDailyBatch.consumptionRequest(
      idempotencyKey: "falling-extra-batch-\(UUID().uuidString)",
      topicID: String(currentState.topicIndex),
      cursorIndex: currentState.dailyUserCursorIndex
    )
  }

  func logPreparedExtraBatchConsumption(_ request: EntitlementConsumptionRequest) {
    analytics.track(.entitlementConsumePrepared(request))
    TFLogger.dataLogger.info(
      "[Monetization] prepared entitlement consume key=\(request.entitlementKey.rawValue) product_id=\(request.productID) topic_id=\(request.topicID ?? "") cursor_index=\(request.cursorIndex.map(String.init) ?? "")"
    )
  }

  func trackVisibleProfile(in state: State) {
    guard let user = state.user else { return }
    analytics.track(
      .profileCardViewed(
        userID: user.userUUID,
        topicID: String(state.topicIndex)
      )
    )
  }

  func trackTimerControl(isPause: Bool) {
    guard let user = currentState.user else { return }
    let event: ProductAnalyticsEvent = isPause
    ? .profileCardTimerPaused(userID: user.userUUID, topicID: String(currentState.topicIndex))
    : .profileCardTimerResumed(userID: user.userUUID, topicID: String(currentState.topicIndex))
    analytics.track(event)
  }
}
