//
//  SelectWithdrawalViewModel.swift
//  MyPage
//
//  Created by Kanghos on 7/3/24.
//

import Foundation

import RxSwift
import RxCocoa

import Core

import Domain

public final class SelectWithdrawalViewModel: ViewModelType {
  @Injected private var analytics: ProductAnalytics

  var onSelect: ((WithdrawalReason) -> Void)?

  public struct Input {
    let load: Driver<Void>
    let selectModel: Driver<WithdrawalReason>
  }

  public struct Output {
    let models: Driver<[WithdrawalReason]>
  }

  private var disposeBag = DisposeBag()

  public func transform(input: Input) -> Output {
    let models = input.load
      .do(onNext: { [weak self] _ in
        self?.analytics.track(.accountDeletionViewed(step: "reason_select"))
      })
      .map { _ -> [WithdrawalReason] in
        [.stop, .matched, .disLikeApp, .newStart, .problem, .other]
      }

    input.selectModel
      .drive(with: self) { owner, reason in
        owner.analytics.track(.accountDeletionReasonSelected(reason: reason.analyticsValue))
        owner.onSelect?(reason)
      }.disposed(by: disposeBag)

    return Output(models: models)
  }
}

private extension WithdrawalReason {
  var analyticsValue: String {
    switch self {
    case .stop:
      return "stop_using"
    case .matched:
      return "matched_partner"
    case .disLikeApp:
      return "dislike_app"
    case .newStart:
      return "restart_account"
    case .problem:
      return "product_problem"
    case .other:
      return "other"
    }
  }
}
