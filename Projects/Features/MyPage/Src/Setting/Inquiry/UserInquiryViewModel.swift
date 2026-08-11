//
//  InquiryViewModel.swift
//  MyPage
//
//  Created by kangho lee on 7/27/25.
//

import Foundation

import Domain
import Core

import RxCocoa
import RxSwift

public protocol DefaultOutput {
  var onBackButtonTap: (() -> Void)? { get set }
}

public final class UserInquiryViewModel: ViewModelType, DefaultOutput {
  private var disposeBag = DisposeBag()

  public var onBackButtonTap: (() -> Void)?
  private let useCase: MyPageUseCaseInterface
  @Injected private var analytics: ProductAnalytics
  
  init(useCase: MyPageUseCaseInterface) {
    self.useCase = useCase
  }

  public struct Input {
    let viewDidLoad: Signal<Void>
    let email: Driver<String>
    let content: Driver<String>
    let btnTap: Signal<Void>
    let policyTap: Signal<Void>
    let cardBtnTap: Signal<Void>
  }

  public struct Output {
    let showCard: Signal<Bool>
    let isBtnEnabled: Driver<Bool>
    let isSubmitting: Driver<Bool>
    let isEmailReplyEnabled: Driver<Bool>
    let emailValidateMessage: Driver<String?>
    let contentCount: Driver<Int>
    let toast: Driver<String>
  }

  public func transform(input: Input) -> Output {
    let email = input.email
      .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    let content = input.content
      .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    let toast = PublishRelay<String>()
    let isSubmitting = BehaviorRelay<Bool>(value: false)
    let source = "settings"

    input.viewDidLoad
      .emit(with: self) { owner, _ in
        owner.analytics.track(.supportInquiryViewed(source: source))
      }
      .disposed(by: disposeBag)

    let isEmailReplyEnabled = input.policyTap.scan(false, accumulator: { last, _ in !last })
      .asDriver(onErrorJustReturn: false)
      .startWith(false)

    let submission = Driver
      .combineLatest(isEmailReplyEnabled, email, content) { emailReplyEnabled, email, content in
        UserInquirySubmissionPolicy.make(
          emailReplyEnabled: emailReplyEnabled,
          email: email,
          content: content
        )
      }

    let formEnabled = submission.map { result in
      if case .success = result { return true }
      return false
    }
    let isBtnEnabled = Driver
      .combineLatest(formEnabled, isSubmitting.asDriver()) { isFormEnabled, isSubmitting in
        isFormEnabled && isSubmitting == false
      }

    let showCard = input.btnTap
      .withLatestFrom(isBtnEnabled)
      .filter { $0 }
      .throttle(.milliseconds(300), latest: false)
      .withLatestFrom(submission)
      .compactMap { result -> UserInquirySubmission? in
        guard case let .success(submission) = result else { return nil }
        return submission
      }
      .asObservable()
      .flatMapLatest { [weak self] submission -> RxSwift.Observable<Bool> in
        guard let self else { return .empty() }
        self.analytics.track(
          .supportInquirySubmitted(source: source, contentLength: submission.content.count)
        )
        return self.useCase.inquiry(
          email: submission.email,
          content: submission.content,
          isEmailAgree: submission.isEmailReplyEnabled
        )
          .asObservable()
          .map { _ in submission.isEmailReplyEnabled }
          .do(
            onNext: { [weak self] _ in
              self?.analytics.track(.supportInquiryCompleted(source: source))
            },
            onSubscribe: {
              isSubmitting.accept(true)
            },
            onDispose: {
              isSubmitting.accept(false)
            }
          )
          .catch { [weak self] error in
            self?.analytics.track(
              .supportInquiryFailed(
                source: source,
                reason: String(describing: type(of: error))
              )
            )
            toast.accept("문의 전송에 실패했습니다. 잠시 후 다시 시도해주세요.")
            return .empty()
          }
      }
      .asSignal(onErrorSignalWith: .empty())

    let emailValidateMessage = Driver
      .combineLatest(isEmailReplyEnabled, email) { emailReplyEnabled, email -> String? in
        guard emailReplyEnabled, email.isEmpty == false else { return nil }
        let result = UserInquirySubmissionPolicy.make(
          emailReplyEnabled: true,
          email: email,
          content: "문의"
        )
        guard case let .failure(error) = result else { return nil }
        switch error {
        case .invalidEmail, .emailTooLong:
          return error.message
        case .emptyContent, .contentTooLong:
          return nil
        }
      }

    input.cardBtnTap
      .emit(with: self) { owner, _ in
        owner.onBackButtonTap?()
      }.disposed(by: disposeBag)

    return Output(
      showCard: showCard,
      isBtnEnabled: isBtnEnabled,
      isSubmitting: isSubmitting.asDriver(),
      isEmailReplyEnabled: isEmailReplyEnabled,
      emailValidateMessage: emailValidateMessage,
      contentCount: content.map(\.count),
      toast: toast.asDriverOnErrorJustEmpty())
  }
}
