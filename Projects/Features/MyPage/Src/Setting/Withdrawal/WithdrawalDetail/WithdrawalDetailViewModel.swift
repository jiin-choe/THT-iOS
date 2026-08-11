//
//  WithdrawalDetailViewModel.swift
//  MyPageInterface
//
//  Created by Kanghos on 7/4/24.
//

import Foundation

import Core

import RxSwift
import RxCocoa
import DSKit
import Domain

public final class WithdrawalDetailViewModel: ViewModelType {
  @Injected private var analytics: ProductAnalytics

  let withdrawalReason: WithdrawalReason
  let withdrawalDetail: WithdrawalReasonDetail
  private let useCase: MyPageUseCaseInterface
  private var disposeBag = DisposeBag()

  var onWithdrawComplete: (() -> Void)?
  var showWithdrawalConfirmation: ((AlertHandler) -> Void)?

  init(
    withdrawalReason: WithdrawalReason,
    withdrawalDetail: WithdrawalReasonDetail,
    useCase: MyPageUseCaseInterface
  ) {
    self.withdrawalReason = withdrawalReason
    self.withdrawalDetail = withdrawalDetail
    self.useCase = useCase
  }

  public struct Input {
    let load: Driver<Void>
    let selectedIndexPath: Signal<IndexPath>
    let withdrawalTap: Signal<Void>
    let otherText: Driver<String>
  }

  public struct Output {
    let models: Driver<[ReasonModel]>
    let toast: Driver<String>
    let isWithdrawalInFlight: Driver<Bool>
  }

  public func transform(input: Input) -> Output {
    let reasonArray = PublishSubject<[ReasonModel]>()
    let toast = PublishRelay<String>()
    let isWithdrawalInFlight = BehaviorRelay<Bool>(value: false)
    let confirmedWithdrawal = PublishRelay<AccountWithdrawalSubmission>()
    let model = Driver.just(self.withdrawalDetail)

    input.load
      .do(onNext: { [weak self] _ in
        self?.analytics.track(.accountDeletionViewed(step: "detail_confirm"))
      })
      .withLatestFrom(model)
      .map(\.reasonArray)
      .map { array in
        array
          .map { ReasonModel($0.rawValue, isSelected: false) }
      }
      .drive(reasonArray)
      .disposed(by: disposeBag)

    // TODO: 로직 개선 어떻게 할 수 있을까?
    let selectedSignal = input.selectedIndexPath.map(\.item)
    let otherText = input.otherText.startWith("")
    let selectedItem = reasonArray.asDriverOnErrorJustEmpty()
      .map { $0.first(where: \.isSelected) }

    let currentState = Driver.combineLatest(otherText, selectedItem)

    let withdrawalTap = input.withdrawalTap
      .throttle(.milliseconds(300), latest: false)

    let availableWithdrawalTap = withdrawalTap
      .withLatestFrom(isWithdrawalInFlight.asSignal(onErrorJustReturn: false)) { _, isInFlight in
        isInFlight
      }
      .filter { $0 == false }
      .map { _ in }

    let requestedSubmission = availableWithdrawalTap
      .withLatestFrom(currentState.asSignal(onErrorSignalWith: .empty()))
      .map { text, item in
        AccountWithdrawalSubmissionPolicy.make(
          selectedReason: item?.isSelected == true ? item?.description : nil,
          feedback: text
        )
      }

    requestedSubmission
      .compactMap { result -> AccountWithdrawalValidationError? in
        guard case let .failure(error) = result else { return nil }
        return error
      }
      .emit(with: self) { owner, error in
        owner.analytics.track(.accountDeletionValidationFailed(reason: String(describing: error)))
        toast.accept(error.message)
      }
      .disposed(by: disposeBag)

    requestedSubmission
      .compactMap { result -> AccountWithdrawalSubmission? in
        guard case let .success(submission) = result else { return nil }
        return submission
      }
      .emit(with: self) { owner, submission in
        let confirmation = AccountWithdrawalConfirmationGate.makeConfirmation(
          submission: submission,
          onConfirmed: { [weak owner] confirmed in
            confirmedWithdrawal.accept(confirmed)
            owner?.analytics.track(.accountDeletionViewed(step: "final_confirmed"))
          }
        )
        owner.showWithdrawalConfirmation?(confirmation)
      }
      .disposed(by: disposeBag)

    confirmedWithdrawal
      .asDriver(onErrorDriveWith: .empty())
      .flatMapLatest(with: self) { owner, item -> Driver<Void> in
        let deletionReason = owner.withdrawalReason.analyticsValue
        owner.analytics.track(
          .accountDeletionSubmitted(
            reason: deletionReason,
            detailReason: item.reason.analyticsReasonDetail,
            feedbackLength: item.feedback.count
          )
        )
        return owner.useCase.withdrawal(reason: item.reason, feedback: item.feedback)
          .do(
            onSuccess: { [weak owner] _ in
              owner?.analytics.track(.accountDeletionCompleted(reason: deletionReason))
            },
            onSubscribe: {
              isWithdrawalInFlight.accept(true)
            },
            onDispose: {
              isWithdrawalInFlight.accept(false)
            }
          )
          .asDriver { [weak owner] error in
            owner?.analytics.track(
              .accountDeletionFailed(
                reason: deletionReason,
                errorReason: String(describing: type(of: error))
              )
            )
            toast.accept("탈퇴 요청을 보내지 못했어요. 잠시 후 다시 시도해주세요.")
            return .empty()
          }
      }
      .drive(with: self) { owner, _ in
        owner.onWithdrawComplete?()
      }.disposed(by: disposeBag)

    selectedSignal
      .asObservable()
      .withLatestFrom(reasonArray) { selected, array -> [ReasonModel] in
        guard array.indices.contains(selected) else {
          return array
        }
        let result = array.enumerated().map { index, item in
          let value = selected == index
          return ReasonModel(item.description, isSelected: value)
        }
        return result
      }
      .subscribe(with: self, onNext: { owner, array in
        reasonArray.onNext(array)
      })
      .disposed(by: disposeBag)

    return Output(
      models: reasonArray.asDriverOnErrorJustEmpty(),
      toast: toast.asDriverOnErrorJustEmpty(),
      isWithdrawalInFlight: isWithdrawalInFlight.asDriver()
    )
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

private extension String {
  var analyticsReasonDetail: String {
    if isEmpty {
      return "none"
    }

    switch self {
    case WithdrawalReasonDetail.Reason.tooOftenCrash.rawValue:
      return "too_often_crash"
    case WithdrawalReasonDetail.Reason.hardToUse.rawValue:
      return "hard_to_use"
    case WithdrawalReasonDetail.Reason.hardToMatch.rawValue:
      return "hard_to_match"
    case WithdrawalReasonDetail.Reason.lookSamePerson.rawValue:
      return "look_same_person"
    case WithdrawalReasonDetail.Reason.disappearMatchedPerson.rawValue:
      return "disappear_matched_person"
    case WithdrawalReasonDetail.Reason.failToSyncProfile.rawValue:
      return "fail_to_sync_profile"
    case WithdrawalReasonDetail.Reason.rematch.rawValue:
      return "rematch"
    case WithdrawalReasonDetail.Reason.noPersonToTalk.rawValue:
      return "no_person_to_talk"
    case WithdrawalReasonDetail.Reason.payToWin.rawValue:
      return "pay_to_win"
    case "기타":
      return "other"
    default:
      return "custom_feedback"
    }
  }
}

struct ReasonAndFeedbackModel {
  let reason: String
  let feedback: String
}
