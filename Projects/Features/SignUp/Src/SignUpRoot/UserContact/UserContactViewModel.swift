//
//  UserContactViewModel.swift
//  SignUpInterface
//
//  Created by kangho lee on 5/2/24.
//

import Foundation

import Core

import RxSwift
import RxCocoa

import SignUpInterface
import AuthInterface
import Domain

final class UserContactViewModel: BasePenddingViewModel, ViewModelType {
  @Injected private var analytics: ProductAnalytics

  enum Action {
    case block
    case skip
  }

  struct Input {
    let actionTrigger: Driver<Action>
  }
  
  struct Output {
    let toast: Signal<String>
    let buttonEnabled: Driver<Bool>
  }
  
  func transform(input: Input) -> Output {
    let toast = PublishSubject<String>()
    let buttonEnabled = BehaviorRelay<Bool>(value: true)

    input.actionTrigger
      .throttle(.milliseconds(1000), latest: false)
      .do(onNext: { _ in
        buttonEnabled.accept(false)
      })
      .asObservable()
      .observe(on: ConcurrentDispatchQueueScheduler(qos: .background))
      .withUnretained(self)
      .flatMap { owner, action -> Observable<[ContactType]> in
        switch action {
        case .block:
          owner.analytics.track(.permissionPromptViewed(permission: "contacts", source: "signup_hide_friends"))
          return owner.useCase.block()
            .asObservable()
            .map { contacts in
              owner.analytics.track(.permissionResult(permission: "contacts", result: "success", source: "signup_hide_friends"))
              toast.onNext("연락처 \(contacts.count)개를 차단 목록에 반영했어요.")
              return contacts
            }
            .catch { error in
              owner.analytics.track(.permissionResult(permission: "contacts", result: "failed", source: "signup_hide_friends"))
              owner.analytics.track(.signupStepError(step: "hide_friends", reason: "contacts_block_failed"))
              buttonEnabled.accept(true)
              toast.onNext("연락처 접근을 허용하지 않아 차단을 적용하지 못했어요.")
              return .empty()
            }
        case .skip:
          owner.analytics.track(.permissionResult(permission: "contacts", result: "skipped", source: "signup_hide_friends"))
          return .just([])
        }
      }
      .observe(on: ConcurrentDispatchQueueScheduler(qos: .userInitiated))
      .withUnretained(self)
      .flatMap { owner, contacts in
        owner.useCase.signUp(owner.pendingUser, contacts: contacts)
          .asObservable()
          .catch { error in
            owner.analytics.track(.signupStepError(step: "hide_friends", reason: "signup_submit_failed"))
            buttonEnabled.accept(true)
            toast.onNext("가입 완료에 실패했어요. 잠시 후 다시 시도해주세요.")
            return .empty()
          }
      }
      .asDriverOnErrorJustEmpty()
      .drive(with: self) { owner, _ in
        owner.useCase.removePendingUser()
        owner.delegate?.invoke(.nextAtHideFriends, owner.pendingUser)
      }
      .disposed(by: disposeBag)
    
    return Output(
      toast: toast.asSignal(onErrorSignalWith: .empty()),
      buttonEnabled: buttonEnabled.asDriver()
    )
  }
}
