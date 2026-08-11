//
//  IntroduceVM.swift
//  MyPage
//
//  Created by Kanghos on 7/22/24.
//

import Foundation

import Core

import Domain

import RxSwift
import RxCocoa

public final class IntroduceEditVM: ViewModelType {
  private let useCase: MyPageUseCaseInterface
  private var disposeBag = DisposeBag()
  private let initialValue: String
  private let userStore: UserStore

  public init(
    useCase: MyPageUseCaseInterface,
    introduce: String,
    userStore: UserStore
  ) {
    self.useCase = useCase
    self.initialValue = introduce
    self.userStore = userStore
  }
  var onComplete: (() -> Void)?

  var isRemoveAvailable: Bool {
    initialValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
  }

  func removeValue() -> Completable {
    useCase.updateIntroduce("").asCompletable()
  }

  func didRemoveValue() {
    userStore.send(action: .introduce(""))
  }

  public struct Input {
    let text: Driver<String>
    let nextBtnTap: Signal<Void>
  }

  public struct Output {
    let isBtnEnabled: Driver<Bool>
    let errorMessage: Driver<String>
    let initialText: Driver<String>
  }

  public func transform(input: Input) -> Output {
    let initialText = Driver.just(self.initialValue)

    let errorMessage = RxSwift.PublishSubject<String>()
    let isSaving = BehaviorRelay<Bool>(value: false)
    let text = input.text.debounce(.milliseconds(300))
    let textValidate = Driver.combineLatest(initialText, text.skip(1)) {
      return $0 != $1
    }

    input.nextBtnTap
      .withLatestFrom(textValidate).filter { $0 }
      .throttle(.milliseconds(500), latest: false)
      .asDriver(onErrorDriveWith: .empty())
      .withLatestFrom(isSaving.asDriver()) { _, isSaving in isSaving }
      .filter { $0 == false }
      .withLatestFrom(text)
      .flatMapLatest(with: self) { owner, text in
        owner.useCase.updateIntroduce(text)
          .do(
            onSubscribe: { isSaving.accept(true) },
            onDispose: { isSaving.accept(false) }
          )
          .map { text }
          .asDriver { _ in
            errorMessage.onNext("소개를 저장하지 못했어요. 잠시 후 다시 시도해주세요.")
            return .empty()
          }
      }
      .drive(with: self) { owner, text in
        owner.onComplete?()
        owner.userStore.send(action: .introduce(text))
      }.disposed(by: disposeBag)

    return Output(isBtnEnabled: textValidate, 
                  errorMessage: errorMessage.asDriverOnErrorJustEmpty(),
                  initialText: initialText
    )
  }
}
