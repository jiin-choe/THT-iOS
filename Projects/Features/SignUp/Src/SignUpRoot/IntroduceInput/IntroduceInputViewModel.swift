//
//  IntroduceInputViewModel.swift
//  SignUpInterface
//
//  Created by Kanghos on 2024/04/24.
//

import Foundation

import Core

import RxCocoa
import RxSwift
import SignUpInterface

final class IntroduceInputViewModel: BasePenddingViewModel, ViewModelType {

  struct Input {
    let nextBtn: Driver<Void>
    let introduceText: Driver<String>
  }

  struct Output {
    let initialValue: Driver<String?>
    let isEnableNextBtn: Driver<Bool>
  }

  func transform(input: Input) -> Output {

    let initialValue = Driver.just(self.pendingUser.introduction).filter { $0 != nil }
    let introduceText = input.introduceText
      .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
      .distinctUntilChanged()

    let isEnableNextBtn = introduceText
      .map { !$0.isEmpty }

    input.nextBtn
      .throttle(.milliseconds(500), latest: false)
      .withLatestFrom(isEnableNextBtn)
      .filter{ $0 }
      .withLatestFrom(introduceText)
      .drive(with: self, onNext: { owner, introduce in
        owner.pendingUser.introduction = introduce
        _ = owner.useCase.savePendingUser(owner.pendingUser)
        owner.delegate?.invoke(.nextAtIntroduce, owner.pendingUser)
      })
      .disposed(by: disposeBag)

    return Output(
      initialValue: initialValue,
      isEnableNextBtn: isEnableNextBtn
    )
  }
}
