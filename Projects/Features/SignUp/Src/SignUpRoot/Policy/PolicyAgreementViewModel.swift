//
//  PolicyAgreementViewModel.swift
//  DSKit
//
//  Created by Hoo's MacBookPro on 2023/10/02.
//

import Foundation
import SignUpInterface
import DSKit
import Core
import Domain

open class BasePenddingViewModel {
  var disposeBag = DisposeBag()

  weak var delegate: SignUpCoordinatingActionDelegate?
  var pendingUser: PendingUser
  let useCase: SignUpUseCaseInterface

  init(useCase: SignUpUseCaseInterface, pendingUser: PendingUser) {
    self.useCase = useCase
    self.pendingUser = pendingUser
    TFLogger.cycle(name: self)
  }

  deinit {
    TFLogger.cycle(name: self)
  }
}

final class PolicyAgreementViewModel: BasePenddingViewModel, ViewModelType {
  enum CellAction {
    case Agree
    case WebView
  }

  struct Input {
    let viewWillAppear: Driver<Void>
    let agreeAllBtn: Driver<Void>
    let cellTap: Driver<(IndexPath, CellAction)>
    let nextBtn: Driver<Void>
  }

  struct Output {
    let agreeAllBtnStatus: Driver<Bool>
    let cellViewModels: Driver<[ServiceAgreementRowViewModel]>
    let nextBtnStatus: Driver<Bool>
    let toast: Signal<String>
  }

  func transform(input: Input) -> Output {
    let agreeStates = BehaviorRelay<[ServiceAgreementRowViewModel]>(value: [])
    let webViewTrigger = PublishRelay<(title: String, url: URL)>()
    let toast = PublishRelay<String>()
    let agreeStateShare = agreeStates.asDriver()

    useCase.fetchPolicy()
      .do(onError: { _ in
        toast.accept("약관 정보를 불러오지 못했어요. 다시 확인해 주세요.")
      })
      .asDriver(onErrorJustReturn: [])
      .drive(agreeStates)
      .disposed(by: disposeBag)

    input.cellTap
      .withLatestFrom(agreeStateShare) { cellAction, rows in
        let (indexPath, action) = cellAction
        var rows = rows
        guard rows.indices.contains(indexPath.row) else { return }
        var row = rows[indexPath.row]

        switch action {
        case .Agree:
          row.isSelected.toggle()
          rows[indexPath.row] = row
          agreeStates.accept(rows)
          break
        case .WebView:
          if let url = PolicyAgreementSelectionPolicy.trustedDetailURL(for: row) {
            webViewTrigger.accept((title: row.model.subject, url: url))
          } else {
            toast.accept("현재 약관 문서를 확인할 수 없어요.")
          }
          break
        }
      }.drive()
      .disposed(by: disposeBag)

    webViewTrigger.asDriverOnErrorJustEmpty()
      .drive(with: self) { owner, document in
        owner.delegate?.invoke(
          .agreementWebView(title: document.title, url: document.url),
          owner.pendingUser
        )
      }.disposed(by: disposeBag)

    let isAllSatisfy = agreeStateShare
      .map(PolicyAgreementSelectionPolicy.areRequiredAgreementsSelected)

    input.agreeAllBtn
      .withLatestFrom(agreeStateShare)
      .map(PolicyAgreementSelectionPolicy.togglingRequiredAgreements)
      .drive(agreeStates)
      .disposed(by: disposeBag)

    let nextBtnStatus = agreeStateShare
      .map(PolicyAgreementSelectionPolicy.areRequiredAgreementsSelected)

    input.nextBtn
      .throttle(.milliseconds(500), latest: false)
      .withLatestFrom(nextBtnStatus)
      .filter { $0 }
      .withLatestFrom(agreeStateShare)
      .drive(with: self, onNext: { owner, rows in
        let agreements = rows.reduce(into: [String: Bool]()) {
          $0[$1.model.name] = $1.isSelected
        }
        owner.pendingUser.userAgreements = agreements
        owner.pendingUser.agreementEvidence = SignUpAgreementEvidence.make(from: rows)
        _ = owner.useCase.savePendingUser(owner.pendingUser)
        let isAgree = owner.pendingUser.userAgreements["marketingAgree", default: false]
        owner.useCase.updateMarketingAgreement(isAgree: isAgree)
        owner.delegate?.invoke(.nextAtPolicy, owner.pendingUser)
      })
      .disposed(by: disposeBag)

    return Output(
      agreeAllBtnStatus: isAllSatisfy,
      cellViewModels: agreeStateShare,
      nextBtnStatus: nextBtnStatus,
      toast: toast.asSignal()
    )
  }
}
