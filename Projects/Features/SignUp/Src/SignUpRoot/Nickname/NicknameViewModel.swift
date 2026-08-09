//
//  NicknameViewModel.swift
//  SignUpInterface
//
//  Created by Kanghos on 2023/12/12.
//

import Foundation
import SignUpInterface

import Core

import RxCocoa
import RxSwift
import Domain

final class NicknameInputViewModel: BasePenddingViewModel, ViewModelType {
  @Injected private var analytics: ProductAnalytics

  struct Input {
    let nickname: Driver<String>
    let nextBtn: Driver<Void>
  }

  struct Output {
    let initialValue: Driver<String?>
    let validate: Driver<Bool>
    let errorField: Driver<String>
  }

  func transform(input: Input) -> Output {
    let text = input.nickname
      .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    let errorTracker = PublishSubject<Error>()
    let isAvailableRelay = BehaviorRelay<Bool>(value: false)

    let initialNickname = Driver.just(pendingUser.name)
    let isFormatValid = text.map(validateNickname)

    let isDuplicate = text
      .debounce(.milliseconds(500))
      .distinctUntilChanged()
      .filter { [weak self] text in
        self?.validateNickname(text) ?? false
      }
      .flatMapLatest(with: self) { owner, text in
        owner.useCase.checkNickname(nickname: text)
          .asDriver(onErrorRecover: { error in
            errorTracker.onNext(error)
            return .empty()
          })
      }

    let isAvailableNickname = Driver
      .combineLatest(isFormatValid, isAvailableRelay.asDriver()) { isValid, isAvailable in
        isValid && isAvailable
      }

    isDuplicate
      .map { $0 == false }
      .drive(isAvailableRelay)
      .disposed(by: disposeBag)

    text
      .map(validateNickname)
      .filter { !$0 }
      .drive(with: self) { _, _ in
        isAvailableRelay.accept(false)
      }
      .disposed(by: disposeBag)

    text
      .debounce(.milliseconds(300))
      .distinctUntilChanged()
      .filter { !$0.isEmpty }
      .filter { [weak self] text in
        self?.validateNickname(text) == false
      }
      .drive(with: self) { owner, text in
        owner.analytics.track(.signupStepError(step: "nickname", reason: owner.nicknameValidationReason(text)))
        errorTracker.onNext(SignUpError.invalidNickname)
      }
      .disposed(by: disposeBag)

    isDuplicate
      .filter { $0 }
      .map { _ in SignUpError.duplicateNickname }
      .drive(errorTracker)
      .disposed(by: disposeBag)

    input.nextBtn
      .throttle(.milliseconds(500), latest: false)
      .withLatestFrom(Driver.combineLatest(text, isFormatValid, isAvailableNickname))
      .filter { [weak self] nickname, isFormatValid, isAvailable in
        guard let self else { return false }
        guard isFormatValid else {
          self.analytics.track(.signupStepError(step: "nickname", reason: self.nicknameValidationReason(nickname)))
          errorTracker.onNext(SignUpError.invalidNickname)
          return false
        }
        guard isAvailable else { return false }
        return true
      }
      .map { nickname, _, _ in nickname }
      .drive(with: self) { owner, text in
        owner.pendingUser.name = text
        _ = owner.useCase.savePendingUser(owner.pendingUser)
        owner.delegate?.invoke(.nextAtNickname, owner.pendingUser)
      }
      .disposed(by: disposeBag)
    
    let errorField = errorTracker
      .compactMap { error in
        switch error {
        case SignUpError.invalidNickname:
          return "닉네임은 2자 이상 12자 이하로 입력해주세요."
        case SignUpError.duplicateNickname:
          return "이미 사용중인 닉네임입니다."
        default:
          return "닉네임을 확인하지 못했어요. 잠시 후 다시 시도해주세요."
        }
      }.asDriverOnErrorJustEmpty()

    return Output(
      initialValue: initialNickname,
      validate: isAvailableNickname,
      errorField: errorField
    )
  }

  func validateNickname(_ text: String) -> Bool {
    !text.isEmpty && text.count < 13 && text.count > 1
  }

  private func nicknameValidationReason(_ text: String) -> String {
    if text.isEmpty { return "empty" }
    if text.count < 2 { return "too_short" }
    if text.count > 12 { return "too_long" }
    return "invalid_format"
  }
}
