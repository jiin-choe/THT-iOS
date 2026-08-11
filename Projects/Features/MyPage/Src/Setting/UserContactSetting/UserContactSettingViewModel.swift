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
  }

  public struct Output {
    let toast: Driver<String>
    let status: Driver<ContactExclusionStatus>
  }

  public func transform(input: Input) -> Output {
    let toast = PublishSubject<String>()
    let status = PublishSubject<ContactExclusionStatus>()

    input.viewDidAppear
      .do(onNext: { status.onNext(.loading) })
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
            status.onNext(.unavailable)
            toast.onNext("기존 연락처 제외 수를 불러오지 못했어요. 잠시 후 다시 시도해주세요.")
            return .empty()
          })
      }
      .map { ContactExclusionStatus.loaded($0) }
      .drive(status)
      .disposed(by: disposeBag)

    return Output(
      toast: toast.asDriverOnErrorJustEmpty(),
      status: status.asDriverOnErrorJustEmpty()
    )
  }
}
