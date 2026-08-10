//
//  SignUpViewModel.swift
//  Falling
//
//  Created by Hoo's MacBookPro on 2023/07/22.
//

import Foundation

import RxSwift
import RxCocoa
import AuthInterface

import Core
import Domain

public protocol AuthRootOutput: AnyObject {

  var onPhoneNumberAuthFlow: (() -> Void)? { get set }
  var onSignUpFlow: ((PendingUser, String?) -> Void)? { get set }
  var onMainFlow: (() -> Void)? { get set }
  var onInquiryFlow: (() -> Void)? { get set }
  var onError: (() -> Void)? { get set }

  func onPhoneNumberVerified(_ verifiedPhone: VerifiedPhoneNumber)
}

final class AuthRootViewModel: ViewModelType, AuthRootOutput {
  private let useCase: AuthUseCaseInterface

  public var onPhoneNumberAuthFlow: (() -> Void)?
  public var onSignUpFlow: ((PendingUser, String?) -> Void)?
  public var onMainFlow: (() -> Void)?
  public var onInquiryFlow: (() -> Void)?
  public var onError: (() -> Void)?

  struct Input {
    let buttonTap: Driver<SNSType>
    let inquiryTap: Signal<Void>
  }

  struct Output {
    let toast: Signal<String>
    let isAuthenticating: Driver<Bool>
  }

  var disposeBag: DisposeBag = DisposeBag()

  init(useCase: AuthUseCaseInterface) {
    self.useCase = useCase
  }

  let phoneNumberSubject = PublishSubject<VerifiedPhoneNumber>()

  func transform(input: Input) -> Output {
    let toastPublisher = PublishRelay<String>()
    let buttonTap = input.buttonTap
    let navigation = PublishSubject<AuthNavigation>()
    let errorSubject = PublishSubject<Error>()
    let isAuthenticating = BehaviorRelay<Bool>(value: false)

    let btnTap = buttonTap
      .throttle(.milliseconds(500), latest: false)

    btnTap
      .filter { $0 == .normal }
      .drive(with: self, onNext: { owner, type in
        owner.onPhoneNumberAuthFlow?()
      })
      .disposed(by: disposeBag)

    btnTap
      .filter { $0 != .normal }
      .compactMap { AuthType($0) }
      .withLatestFrom(isAuthenticating.asDriver()) { (type: $0, isAuthenticating: $1) }
      .filter { $0.isAuthenticating == false }
      .map(\.type)
      .asObservable()
      .withUnretained(self)
      .flatMapLatest { owner, type -> Observable<AuthNavigation> in
        isAuthenticating.accept(true)
        return owner.useCase.authenticate(type)
          .asObservable()
          .do(onDispose: {
            isAuthenticating.accept(false)
          })
          .catch { error in
            errorSubject.onNext(error)
            return Observable.empty()
          }
      }
      .bind(to: navigation)
      .disposed(by: disposeBag)

    phoneNumberSubject
      .map(AuthType.verifiedPhone)
      .withLatestFrom(isAuthenticating.asObservable()) { (type: $0, isAuthenticating: $1) }
      .filter { $0.isAuthenticating == false }
      .map(\.type)
      .withUnretained(self)
      .flatMapLatest { owner, type -> Observable<AuthNavigation> in
        isAuthenticating.accept(true)
        return owner.useCase.authenticate(type)
          .asObservable()
          .do(onDispose: {
            isAuthenticating.accept(false)
          })
          .catch {
            errorSubject.onNext($0)
            return .empty()
          }
      }
      .bind(to: navigation)
      .disposed(by: disposeBag)

    navigation
      .asDriver { error in
        errorSubject.onNext(error)
        return .empty()
      }
      .drive(with: self) { owner, navigation in
        switch navigation {
        case .main:
          owner.onMainFlow?()
        case let .signUp(userInfo):
          owner.onSignUpFlow?(userInfo, nil)
        case let .verifiedPhoneSignUp(userInfo, verificationToken):
          owner.onSignUpFlow?(userInfo, verificationToken)
        }
      }
      .disposed(by: disposeBag)

    input.inquiryTap
      .emit(with: self) { owner, _ in
        owner.onInquiryFlow?()
      }
      .disposed(by: disposeBag)

    errorSubject
      .subscribe(onNext: { _ in
          toastPublisher.accept("인증을 완료하지 못했어요. 잠시 후 다시 시도해주세요.")
      })
      .disposed(by: disposeBag)

    return Output(
      toast: toastPublisher.asSignal(onErrorSignalWith: .empty()),
      isAuthenticating: isAuthenticating.asDriver()
    )
  }

  func onPhoneNumberVerified(_ verifiedPhone: VerifiedPhoneNumber) {
    phoneNumberSubject.onNext(verifiedPhone)
  }
}
