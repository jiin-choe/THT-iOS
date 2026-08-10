//
//  PolicyAgreementViewController.swift
//  Falling
//
//  Created by Hoo's MacBookPro on 2023/10/02.
//

import UIKit

import DSKit

final class PolicyAgreementViewController: BaseSignUpVC<PolicyAgreementViewModel>, StageProgressable {
  var stage: Float = 2
  private let progress: CGFloat?

  private lazy var customView = PolicyAgreementView()

  init(
    viewModel: PolicyAgreementViewModel,
    progress: CGFloat? = SignUpProgressStep.policy
  ) {
    self.progress = progress
    super.init(viewModel: viewModel)
  }

  override func loadView() {
    customView.setProgress(progress)
    self.view = customView
  }

  override func bindViewModel() {
    let cellAction = PublishRelay<(IndexPath, PolicyAgreementViewModel.CellAction)>()

    customView.tableView.rx.itemSelected.asDriver()
      .drive(onNext: { indexPath in
        cellAction.accept((indexPath, .Agree))
      }).disposed(by: disposeBag)

    let input = PolicyAgreementViewModel.Input(
      viewWillAppear: rx.viewWillAppear.asDriver().map { _ in },
      agreeAllBtn: customView.selectAllBtn.rx.tap.asDriver(),
      cellTap: cellAction.asDriverOnErrorJustEmpty(),
      nextBtn: customView.nextBtn.rx.tap.asDriver()
    )

    let output = viewModel.transform(input: input)

    output.cellViewModels
      .drive(customView.tableView.rx.items(cellType: ServiceAgreementRowView.self)) { index, viewModel, cell in
        cell.bind(viewModel)
        cell.agreeBtnOnCliek = {
          cellAction.accept((IndexPath(row: index, section: 0), .Agree))
        }
        cell.goWebviewBtnOnClick = {
          cellAction.accept((IndexPath(row: index, section: 0), .WebView))
        }
      }
      .disposed(by: disposeBag)

    output.agreeAllBtnStatus
      .drive(customView.selectAllBtn.rx.buttonStatus)
      .disposed(by: disposeBag)

    output.nextBtnStatus
      .drive(customView.nextBtn.rx.buttonStatus)
      .disposed(by: disposeBag)

    output.toast
      .asObservable()
      .bind(to: TFToast.shared.rx.makeToast)
      .disposed(by: disposeBag)
  }
}
