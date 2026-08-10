//
//  PhoneNumberAuthVM.swift
//  Auth
//
//  Created by Kanghos on 12/16/24.
//

import Foundation

import DSKit
import AuthInterface
import Domain

enum PhoneAuthPreviewMode: Equatable {
  case disabled
  case synthetic

  static func resolve(arguments: [String]) -> PhoneAuthPreviewMode {
#if DEBUG
    return arguments.contains("--qa-phone-auth") ? .synthetic : .disabled
#else
    return .disabled
#endif
  }
}

public final class PhoneNumberAuthVM: PhoneNumberAuthViewModelType {
  public var onSuccess: ((VerifiedPhoneNumber) -> Void)?

  private let phoneNumber: String
  private let useCase: AuthUseCaseInterface
  private let previewMode: PhoneAuthPreviewMode
  private var disposeBag = DisposeBag()

  public struct Input {
    public let trigger: Signal<Void>
    public let codeInput: Driver<String>
    public let finishAnimationTrigger: Signal<Void>
  }

  public struct Output {
    public let description: Observable<String>
    public let toast: Observable<String>
    public let isCertificated: Observable<Bool>
    public let timestamp: Observable<String>
    public let resendEnabled: Observable<Bool>
  }

  public init(phoneNumber: String, useCase: AuthUseCaseInterface) {
    self.phoneNumber = phoneNumber
    self.useCase = useCase
    self.previewMode = .resolve(arguments: ProcessInfo.processInfo.arguments)
  }

  init(
    phoneNumber: String,
    useCase: AuthUseCaseInterface,
    previewMode: PhoneAuthPreviewMode
  ) {
    self.phoneNumber = phoneNumber
    self.useCase = useCase
    self.previewMode = previewMode
  }

  deinit {
    TFLogger.cycle(name: self)
    releaseTimer()
  }

  var timerDisposable: Disposable?

  let tickTrigger = PublishSubject<Void>()

  public func transform(input: Input) -> Output {
    let errorTracker = PublishSubject<Error>()
    let verifiedPhone = BehaviorRelay<VerifiedPhoneNumber?>(value: nil)

    let trigger = input.trigger
      .throttle(.milliseconds(1000), latest: false)
      .asObservable()
      .withUnretained(self)
      .flatMapLatest { owner, _ in
        owner.createChallenge()
          .asObservable()
          .catch {
            errorTracker.onNext($0)
            owner.releaseTimer()
            return .empty()
          }
      }
      .do(onNext: { [weak self] challenge in
        verifiedPhone.accept(nil)
        self?.releaseTimer()
        self?.startTimer(duration: max(1, challenge.expiresInSeconds))
      })
      .share(replay: 1, scope: .whileConnected)

    let timeStamp = trigger
      .map { TimeStamp(timeDuration: max(1, $0.expiresInSeconds)) }
      .share(replay: 1, scope: .whileConnected)

    let inputCode = input.codeInput
      .debounce(.milliseconds(300))
      .distinctUntilChanged()
      .filter { $0.count == 6 }
      .asObservable()

    let verification = inputCode
      .withLatestFrom(Observable.combineLatest(trigger, timeStamp)) { code, state in
        (code: code, challenge: state.0, time: state.1)
      }
      .withUnretained(self)
      .flatMapLatest { owner, state -> Observable<PhoneAuthVerificationResult> in
        guard state.time.isAvailable else {
          return .just(PhoneAuthVerificationResult(verified: false, verificationToken: nil))
        }
        return owner.verifyChallenge(
          challengeId: state.challenge.challengeId,
          code: state.code
        )
        .asObservable()
        .catch {
          errorTracker.onNext($0)
          return .empty()
        }
      }
      .map { [phoneNumber] result -> VerifiedPhoneNumber? in
        guard result.verified, let token = result.verificationToken else { return nil }
        return VerifiedPhoneNumber(phoneNumber: phoneNumber, verificationToken: token)
      }
      .do(onNext: verifiedPhone.accept)
      .share(replay: 1, scope: .whileConnected)

    input.finishAnimationTrigger
      .do(onNext: { [weak self] _ in
        self?.releaseTimer()
      })
      .withLatestFrom(verifiedPhone.compactMap { $0 }.asSignal(onErrorSignalWith: .empty()))
      .emit(with: self, onNext: { owner, verifiedPhone in
        owner.onSuccess?(verifiedPhone)
      })
      .disposed(by: disposeBag)

    let resendEnabled = trigger
      .flatMapLatest { challenge in
        Observable.just(true)
          .delay(
            .seconds(max(0, challenge.resendAfterSeconds)),
            scheduler: MainScheduler.instance
          )
          .startWith(false)
      }
      .startWith(false)

    return Output(
      description: .just(maskedPhoneNumber + "으로\n전송된 코드를 입력해 주세요."),
      toast: errorTracker.map { _ in "인증을 확인하지 못했어요. 잠시 후 다시 시도해 주세요." },
      isCertificated: verification.map { $0 != nil },
      timestamp: tickTrigger
        .withLatestFrom(timeStamp).map(\.timeString),
      resendEnabled: resendEnabled
    )
  }
}

extension PhoneNumberAuthVM {
  private func createChallenge() -> Single<PhoneAuthChallenge> {
    switch previewMode {
    case .disabled:
      return useCase.createPhoneChallenge(phoneNumber: phoneNumber)
    case .synthetic:
      return .just(PhoneAuthChallenge(
        challengeId: "synthetic-preview-challenge",
        expiresInSeconds: 180,
        resendAfterSeconds: 30
      ))
    }
  }

  private func verifyChallenge(
    challengeId: String,
    code: String
  ) -> Single<PhoneAuthVerificationResult> {
    switch previewMode {
    case .disabled:
      return useCase.verifyPhoneChallenge(challengeId: challengeId, code: code)
    case .synthetic:
      let isVerified = challengeId == "synthetic-preview-challenge" && code == "123456"
      return .just(PhoneAuthVerificationResult(
        verified: isVerified,
        verificationToken: isVerified ? "synthetic-preview-proof" : nil
      ))
    }
  }

  private var maskedPhoneNumber: String {
    let digits = phoneNumber.filter(\.isNumber)
    guard digits.count == 11 else { return "입력한 번호" }
    return "\(digits.prefix(3))-****-\(digits.suffix(4))"
  }

  private func startTimer(duration: Int) {
    self.timerDisposable = Observable<Int>
      .timer(.seconds(0), period: .seconds(1), scheduler: MainScheduler.instance)
      .take(duration + 1)
      .mapToVoid()
      .bind(to: tickTrigger)
  }

  private func releaseTimer() {
    self.timerDisposable?.dispose()
    self.timerDisposable = nil
  }
}
