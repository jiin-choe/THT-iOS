//
//  UserContactSettingViewModel.swift
//  MyPageInterface
//
//  Created by Kanghos on 6/10/24.
//

import Foundation

import Core

import RxSwift
import RxCocoa

import Domain

public final class UserContactSettingViewModel: ViewModelType {
  private var disposeBag = DisposeBag()
  private let useCase: MyPageUseCaseInterface
  private let analytics: ProductAnalytics

  init(useCase: MyPageUseCaseInterface, analytics: ProductAnalytics) {
    self.useCase = useCase
    self.analytics = analytics
  }

  public struct Input {
    let viewDidAppear: Driver<Void>
    let tap: Driver<Void>
  }

  public struct Output {
    let toast: Driver<String>
    let fetchedContactCount: Driver<Int>
  }

  public func transform(input: Input) -> Output {
    let toast = PublishSubject<String>()
    let fetchedContactCount = PublishSubject<Int>()

    input.viewDidAppear
      .flatMapLatest(with: self) { owner, _ in
        owner.useCase.fetchUserContacts()
          .do(onSuccess: { count in
            owner.analytics.track(.contactBlockSettingViewed(blockedCount: count))
          })
          .asDriver(onErrorRecover: { error in
            owner.analytics.track(
              .contactBlockUpdateFailed(
                reason: String(describing: type(of: error)),
                source: "settings_fetch"
              )
            )
            toast.onNext("연락처 차단 정보를 불러오지 못했어요. 권한을 확인한 뒤 다시 시도해주세요.")
            return .empty()
          })
      }
      .drive(fetchedContactCount)
      .disposed(by: disposeBag)

    input.tap
      .asObservable()
      .observe(on: ConcurrentDispatchQueueScheduler(qos: .background))
      .withUnretained(self)
      .flatMap { owner, _ in
        owner.useCase.updateUserContact()
          .do(onSuccess: { count in
            owner.analytics.track(.contactBlockUpdated(blockedCount: count, source: "settings"))
          })
          .asObservable()
          .catch { error in
            owner.analytics.track(
              .contactBlockUpdateFailed(
                reason: String(describing: type(of: error)),
                source: "settings_update"
              )
            )
            toast.onNext("연락처 차단을 업데이트하지 못했어요. 권한을 확인한 뒤 다시 시도해주세요.")
            return .empty()
          }
      }
      .flatMap({ count -> Observable<Int> in
        fetchedContactCount.onNext(count)
        return .just(count)
      })
      .map { "\($0)개의 연락처를 차단 목록에 반영했어요." }
      .bind(to: toast)
      .disposed(by: disposeBag)



    return Output(
      toast: toast.asDriverOnErrorJustEmpty(),
      fetchedContactCount: fetchedContactCount.asDriverOnErrorJustEmpty()
    )
  }
}
